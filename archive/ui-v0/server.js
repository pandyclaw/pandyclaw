const express = require('express');
const fs = require('fs');
const path = require('path');

const app = express();
const MC = path.join(process.env.HOME, 'mission-control');
const PORT = 7700;

app.use(express.json());
app.use(express.static(path.join(__dirname, 'public')));

function readJSON(p) {
  try { return JSON.parse(fs.readFileSync(p)); } catch { return null; }
}

function log(event, data) {
  const entry = JSON.stringify({ ts: new Date().toISOString(), event, ...data }) + '\n';
  fs.appendFileSync(path.join(MC, 'logs', 'activity.jsonl'), entry);
}

function updateState() {
  const active   = fs.readdirSync(path.join(MC, 'missions/active')).filter(f=>f.endsWith('.json')).length;
  const pending  = fs.readdirSync(path.join(MC, 'missions/pending')).filter(f=>f.endsWith('.json')).length;
  const complete = fs.readdirSync(path.join(MC, 'missions/complete')).filter(f=>f.endsWith('.json')).length;
  const state = readJSON(path.join(MC, 'state.json')) || {};
  state.active_missions = active;
  state.pending_missions = pending;
  state.complete_missions = complete;
  state.last_updated = new Date().toISOString();
  fs.writeFileSync(path.join(MC, 'state.json'), JSON.stringify(state, null, 2));
}

// Move pending missions to pending folder on startup
function migratePipeline() {
  const pipeline = readJSON(path.join(MC, 'pipeline/opportunities.json')) || [];
  pipeline.forEach(m => {
    const dest = path.join(MC, 'missions/pending', `${m.id}.json`);
    if (!fs.existsSync(dest)) {
      fs.writeFileSync(dest, JSON.stringify(m, null, 2));
    }
  });
}
migratePipeline();
updateState();

// --- API ---

app.get('/api/state', (req, res) => res.json(readJSON(path.join(MC, 'state.json')) || {}));

app.get('/api/pipeline', (req, res) => res.json(readJSON(path.join(MC, 'pipeline/opportunities.json')) || []));

app.get('/api/agents', (req, res) => {
  const dir = path.join(MC, 'agents');
  const agents = fs.readdirSync(dir).filter(f=>f.endsWith('.json'))
    .map(f => readJSON(path.join(dir, f))).filter(Boolean);
  res.json(agents);
});

app.get('/api/missions/:status', (req, res) => {
  const dir = path.join(MC, 'missions', req.params.status);
  if (!fs.existsSync(dir)) return res.json([]);
  const missions = fs.readdirSync(dir).filter(f=>f.endsWith('.json'))
    .map(f => readJSON(path.join(dir, f))).filter(Boolean);
  res.json(missions);
});

app.get('/api/missions', (req, res) => {
  const statuses = ['active', 'pending', 'complete', 'archived', 'blocked'];
  const all = [];
  statuses.forEach(s => {
    const dir = path.join(MC, 'missions', s);
    if (!fs.existsSync(dir)) return;
    fs.readdirSync(dir).filter(f=>f.endsWith('.json')).forEach(f => {
      const m = readJSON(path.join(dir, f));
      if (m) all.push({ ...m, status: m.status || s });
    });
  });
  res.json(all);
});

// Activate a mission
app.post('/api/missions/:id/activate', (req, res) => {
  const id = req.params.id;
  const src = path.join(MC, 'missions/pending', `${id}.json`);
  const dst = path.join(MC, 'missions/active', `${id}.json`);
  if (!fs.existsSync(src)) return res.status(404).json({ error: 'Not found in pending' });
  const mission = readJSON(src);
  mission.status = 'active';
  mission.activated_at = new Date().toISOString();
  fs.writeFileSync(dst, JSON.stringify(mission, null, 2));
  fs.unlinkSync(src);
  updateState();
  log('mission_activated', { id, name: mission.name });
  res.json({ ok: true, mission });
});

// Complete a mission
app.post('/api/missions/:id/complete', (req, res) => {
  const id = req.params.id;
  const src = path.join(MC, 'missions/active', `${id}.json`);
  const dst = path.join(MC, 'missions/complete', `${id}.json`);
  if (!fs.existsSync(src)) return res.status(404).json({ error: 'Not found in active' });
  const mission = readJSON(src);
  mission.status = 'complete';
  mission.completed_at = new Date().toISOString();
  if (req.body.outputs) mission.outputs = req.body.outputs;
  fs.writeFileSync(dst, JSON.stringify(mission, null, 2));
  fs.unlinkSync(src);
  updateState();
  log('mission_complete', { id, name: mission.name });
  res.json({ ok: true, mission });
});

// Archive a mission
app.post('/api/missions/:id/archive', (req, res) => {
  const id = req.params.id;
  let src = path.join(MC, 'missions/pending', `${id}.json`);
  if (!fs.existsSync(src)) src = path.join(MC, 'missions/active', `${id}.json`);
  const dst = path.join(MC, 'missions/archived', `${id}.json`);
  if (!fs.existsSync(src)) return res.status(404).json({ error: 'Not found' });
  const mission = readJSON(src);
  mission.status = 'archived';
  fs.writeFileSync(dst, JSON.stringify(mission, null, 2));
  fs.unlinkSync(src);
  updateState();
  log('mission_archived', { id });
  res.json({ ok: true });
});

// Create new mission
app.post('/api/missions', (req, res) => {
  const { name, objective, agents, priority } = req.body;
  const existing = fs.readdirSync(path.join(MC, 'missions/pending'));
  const ids = existing.map(f => parseInt(f.replace(/\D/g,''))).filter(Boolean);
  const nextNum = ids.length ? Math.max(...ids) + 1 : 8;
  const id = `M${String(nextNum).padStart(3,'0')}`;
  const mission = { id, name, objective, agents: agents||[], priority: priority||3, status:'pending', created: new Date().toISOString().split('T')[0] };
  fs.writeFileSync(path.join(MC, 'missions/pending', `${id}.json`), JSON.stringify(mission, null, 2));
  // Add to pipeline
  const pipeline = readJSON(path.join(MC, 'pipeline/opportunities.json')) || [];
  pipeline.push(mission);
  fs.writeFileSync(path.join(MC, 'pipeline/opportunities.json'), JSON.stringify(pipeline, null, 2));
  updateState();
  log('mission_created', { id, name });
  res.json({ ok: true, mission });
});

// Activity log
app.get('/api/logs', (req, res) => {
  const logFile = path.join(MC, 'logs', 'activity.jsonl');
  if (!fs.existsSync(logFile)) return res.json([]);
  const lines = fs.readFileSync(logFile, 'utf8').trim().split('\n').filter(Boolean);
  const entries = lines.map(l => { try { return JSON.parse(l); } catch { return null; } }).filter(Boolean);
  res.json(entries.reverse().slice(0, 50));
});

app.get('/api/brief/latest', (req, res) => {
  const dir = path.join(MC, 'briefings/daily');
  const files = fs.readdirSync(dir).filter(f=>f.endsWith('.json')).sort().reverse();
  if (!files.length) return res.json({});
  res.json(readJSON(path.join(dir, files[0])) || {});
});

app.listen(PORT, () => console.log(`Mission Control UI → http://localhost:${PORT}`));
