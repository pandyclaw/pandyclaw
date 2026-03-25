"use client";

import { useState, useCallback } from "react";

const sampleRepos: Record<string, string> = {
  "React Todo App": `// src/App.tsx
import { useState } from 'react';
import { TodoList } from './components/TodoList';
import { AddTodo } from './components/AddTodo';
import { Todo } from './types';

export default function App() {
  const [todos, setTodos] = useState<Todo[]>([]);
  const addTodo = (text: string) => {
    setTodos(prev => [...prev, { id: Date.now(), text, done: false }]);
  };
  const toggle = (id: number) => {
    setTodos(prev => prev.map(t => t.id === id ? { ...t, done: !t.done } : t));
  };
  return (
    <div className="app">
      <h1>Todos</h1>
      <AddTodo onAdd={addTodo} />
      <TodoList todos={todos} onToggle={toggle} />
    </div>
  );
}

// src/types.ts
export interface Todo {
  id: number;
  text: string;
  done: boolean;
}

// src/components/TodoList.tsx
import { Todo } from '../types';
export function TodoList({ todos, onToggle }: { todos: Todo[]; onToggle: (id: number) => void }) {
  return (
    <ul>
      {todos.map(todo => (
        <li key={todo.id} onClick={() => onToggle(todo.id)}
            style={{ textDecoration: todo.done ? 'line-through' : 'none' }}>
          {todo.text}
        </li>
      ))}
    </ul>
  );
}

// src/components/AddTodo.tsx
import { useState } from 'react';
export function AddTodo({ onAdd }: { onAdd: (text: string) => void }) {
  const [text, setText] = useState('');
  return (
    <form onSubmit={e => { e.preventDefault(); onAdd(text); setText(''); }}>
      <input value={text} onChange={e => setText(e.target.value)} placeholder="Add todo..." />
      <button type="submit">Add</button>
    </form>
  );
}`,
  "Express API": `// src/index.ts
import express from 'express';
import { router as usersRouter } from './routes/users';
import { router as postsRouter } from './routes/posts';
import { errorHandler } from './middleware/error';
import { auth } from './middleware/auth';

const app = express();
app.use(express.json());
app.use('/api/users', usersRouter);
app.use('/api/posts', auth, postsRouter);
app.use(errorHandler);
app.listen(3000, () => console.log('Server running on 3000'));

// src/routes/users.ts
import { Router } from 'express';
import { db } from '../db';
export const router = Router();
router.get('/', async (req, res) => {
  const users = await db.query('SELECT id, name, email FROM users');
  res.json(users.rows);
});
router.post('/', async (req, res) => {
  const { name, email } = req.body;
  const result = await db.query('INSERT INTO users (name, email) VALUES ($1, $2) RETURNING *', [name, email]);
  res.status(201).json(result.rows[0]);
});

// src/middleware/auth.ts
import { Request, Response, NextFunction } from 'express';
export function auth(req: Request, res: Response, next: NextFunction) {
  const token = req.headers.authorization?.split(' ')[1];
  if (!token) return res.status(401).json({ error: 'Unauthorized' });
  // verify token...
  next();
}`,
  "Python FastAPI": `# main.py
from fastapi import FastAPI, HTTPException, Depends
from pydantic import BaseModel
from typing import List
from .database import get_db, Database
from .models import Item, ItemCreate

app = FastAPI(title="Item API")

@app.get("/items", response_model=List[Item])
async def list_items(db: Database = Depends(get_db)):
    return await db.fetch_all("SELECT * FROM items ORDER BY created_at DESC")

@app.post("/items", response_model=Item, status_code=201)
async def create_item(item: ItemCreate, db: Database = Depends(get_db)):
    result = await db.execute(
        "INSERT INTO items (name, description, price) VALUES (:name, :description, :price) RETURNING *",
        item.dict()
    )
    return result

@app.get("/items/{item_id}", response_model=Item)
async def get_item(item_id: int, db: Database = Depends(get_db)):
    item = await db.fetch_one("SELECT * FROM items WHERE id = :id", {"id": item_id})
    if not item:
        raise HTTPException(status_code=404, detail="Item not found")
    return item

# models.py
from pydantic import BaseModel
from datetime import datetime

class ItemCreate(BaseModel):
    name: str
    description: str = ""
    price: float

class Item(ItemCreate):
    id: int
    created_at: datetime`,
};

type Strategy = "full" | "summary" | "smart-pack";

function estimateTokens(text: string): number {
  return Math.ceil(text.length / 4);
}

function optimizeContext(
  code: string,
  maxTokens: number,
  strategy: Strategy,
  includePattern: string,
  excludePattern: string
): { output: string; tokens: number; tips: string[] } {
  const tips: string[] = [];
  let lines = code.split("\n");

  // Apply include/exclude patterns
  if (excludePattern.trim()) {
    const patterns = excludePattern
      .split(",")
      .map((p) => p.trim())
      .filter(Boolean);
    const before = lines.length;
    lines = lines.filter(
      (line) => !patterns.some((p) => line.toLowerCase().includes(p.toLowerCase()))
    );
    if (lines.length < before) {
      tips.push(
        `Excluded ${before - lines.length} lines matching pattern(s)`
      );
    }
  }

  if (includePattern.trim()) {
    const patterns = includePattern
      .split(",")
      .map((p) => p.trim())
      .filter(Boolean);
    lines = lines.filter(
      (line) =>
        line.trim() === "" ||
        patterns.some((p) => line.toLowerCase().includes(p.toLowerCase()))
    );
    tips.push(`Filtered to lines matching include pattern(s)`);
  }

  let output = lines.join("\n");

  if (strategy === "summary") {
    // Extract only function/class signatures and comments
    const sigLines = lines.filter(
      (l) =>
        /^\s*(export|function|class|interface|type|const|import|from|def |async def |@app\.)/.test(l) ||
        /^\s*\/\//.test(l) ||
        /^\s*#/.test(l) ||
        l.trim() === ""
    );
    output = sigLines.join("\n");
    tips.push("Summary mode: extracted signatures, imports, and comments only");
  } else if (strategy === "smart-pack") {
    // Remove consecutive blank lines, trim comments, prioritize exports
    output = output.replace(/\n{3,}/g, "\n\n");
    const currentTokens = estimateTokens(output);
    if (currentTokens > maxTokens) {
      // Remove inline comments to save space
      output = output
        .split("\n")
        .map((l) => l.replace(/\s*\/\/.*$/, "").replace(/\s*#(?!!).*$/, ""))
        .filter((l) => l.trim() !== "")
        .join("\n");
      tips.push("Smart-pack: stripped inline comments to fit budget");
    }
    tips.push("Smart-pack: compressed whitespace, prioritized structure");
  }

  const tokens = estimateTokens(output);

  if (tokens > maxTokens) {
    // Truncate to budget
    const chars = maxTokens * 4;
    output = output.slice(0, chars) + "\n\n// ... truncated to fit token budget";
    tips.push(`Truncated to fit ${maxTokens.toLocaleString()} token budget`);
  }

  if (tips.length === 0) {
    tips.push("Full context included — within token budget");
  }

  return { output, tokens: Math.min(tokens, maxTokens), tips };
}

export default function PlaygroundPage() {
  const [code, setCode] = useState(sampleRepos["React Todo App"]);
  const [maxTokens, setMaxTokens] = useState(32000);
  const [strategy, setStrategy] = useState<Strategy>("smart-pack");
  const [includePattern, setIncludePattern] = useState("");
  const [excludePattern, setExcludePattern] = useState("");
  const [copied, setCopied] = useState(false);

  const inputTokens = estimateTokens(code);
  const result = optimizeContext(
    code,
    maxTokens,
    strategy,
    includePattern,
    excludePattern
  );
  const savings = inputTokens > 0 ? Math.round((1 - result.tokens / inputTokens) * 100) : 0;
  const budgetUsed = Math.min((result.tokens / maxTokens) * 100, 100);

  const handleCopy = useCallback(() => {
    navigator.clipboard.writeText(result.output);
    setCopied(true);
    setTimeout(() => setCopied(false), 2000);
  }, [result.output]);

  return (
    <div className="max-w-7xl mx-auto px-6 py-10">
      <div className="mb-8">
        <h1 className="text-3xl font-bold mb-2">Playground</h1>
        <p className="text-zinc-400">
          Paste code or load a sample, then see how ContextKit optimizes it for
          AI assistants.
        </p>
      </div>

      {/* Controls */}
      <div className="grid sm:grid-cols-2 lg:grid-cols-4 gap-4 mb-6">
        <div>
          <label className="block text-xs text-zinc-500 mb-1">
            Sample Repos
          </label>
          <select
            className="w-full h-9 rounded-lg bg-zinc-900 border border-zinc-800 px-3 text-sm text-zinc-200"
            onChange={(e) => {
              if (e.target.value) setCode(sampleRepos[e.target.value]);
            }}
          >
            {Object.keys(sampleRepos).map((name) => (
              <option key={name} value={name}>
                {name}
              </option>
            ))}
          </select>
        </div>
        <div>
          <label className="block text-xs text-zinc-500 mb-1">
            Strategy
          </label>
          <select
            className="w-full h-9 rounded-lg bg-zinc-900 border border-zinc-800 px-3 text-sm text-zinc-200"
            value={strategy}
            onChange={(e) => setStrategy(e.target.value as Strategy)}
          >
            <option value="full">Full</option>
            <option value="summary">Summary</option>
            <option value="smart-pack">Smart Pack</option>
          </select>
        </div>
        <div>
          <label className="block text-xs text-zinc-500 mb-1">
            Include (comma-sep)
          </label>
          <input
            className="w-full h-9 rounded-lg bg-zinc-900 border border-zinc-800 px-3 text-sm text-zinc-200"
            placeholder="e.g. export, function"
            value={includePattern}
            onChange={(e) => setIncludePattern(e.target.value)}
          />
        </div>
        <div>
          <label className="block text-xs text-zinc-500 mb-1">
            Exclude (comma-sep)
          </label>
          <input
            className="w-full h-9 rounded-lg bg-zinc-900 border border-zinc-800 px-3 text-sm text-zinc-200"
            placeholder="e.g. test, spec"
            value={excludePattern}
            onChange={(e) => setExcludePattern(e.target.value)}
          />
        </div>
      </div>

      {/* Max tokens slider */}
      <div className="mb-6">
        <div className="flex items-center justify-between mb-2">
          <label className="text-xs text-zinc-500">
            Max Tokens: {maxTokens.toLocaleString()}
          </label>
          <span className="text-xs text-zinc-500">
            Budget used: {budgetUsed.toFixed(0)}%
          </span>
        </div>
        <div className="relative h-2 rounded-full bg-zinc-800 overflow-hidden mb-1">
          <div
            className={`absolute inset-y-0 left-0 rounded-full transition-all ${
              budgetUsed > 90
                ? "bg-red-500"
                : budgetUsed > 70
                  ? "bg-yellow-500"
                  : "bg-emerald-500"
            }`}
            style={{ width: `${budgetUsed}%` }}
          />
        </div>
        <input
          type="range"
          min={1000}
          max={200000}
          step={1000}
          value={maxTokens}
          onChange={(e) => setMaxTokens(Number(e.target.value))}
          className="w-full accent-emerald-500"
        />
      </div>

      {/* Stats bar */}
      <div className="flex flex-wrap gap-4 mb-6 text-sm">
        <div className="rounded-lg bg-zinc-900 border border-zinc-800 px-4 py-2">
          <span className="text-zinc-500">Input: </span>
          <span className="text-zinc-200 font-mono">
            {inputTokens.toLocaleString()} tokens
          </span>
        </div>
        <div className="rounded-lg bg-zinc-900 border border-zinc-800 px-4 py-2">
          <span className="text-zinc-500">Output: </span>
          <span className="text-emerald-400 font-mono">
            {result.tokens.toLocaleString()} tokens
          </span>
        </div>
        {savings > 0 && (
          <div className="rounded-lg bg-emerald-950/30 border border-emerald-800/40 px-4 py-2">
            <span className="text-emerald-400 font-mono">
              {savings}% saved
            </span>
          </div>
        )}
      </div>

      {/* Editor panels */}
      <div className="grid lg:grid-cols-2 gap-6 mb-6">
        <div>
          <div className="flex items-center justify-between mb-2">
            <span className="text-sm font-medium text-zinc-400">
              Input Code
            </span>
            <span className="text-xs text-zinc-600">
              {code.split("\n").length} lines
            </span>
          </div>
          <textarea
            className="w-full h-[500px] rounded-xl bg-zinc-950 border border-zinc-800 p-4 font-mono text-sm text-zinc-300 resize-none focus:outline-none focus:border-emerald-600"
            value={code}
            onChange={(e) => setCode(e.target.value)}
            spellCheck={false}
          />
        </div>
        <div>
          <div className="flex items-center justify-between mb-2">
            <span className="text-sm font-medium text-emerald-400">
              Optimized Context
            </span>
            <button
              onClick={handleCopy}
              className="text-xs px-3 py-1 rounded-md bg-zinc-800 hover:bg-zinc-700 text-zinc-300 transition-colors"
            >
              {copied ? "Copied!" : "Copy"}
            </button>
          </div>
          <div className="w-full h-[500px] rounded-xl bg-zinc-950 border border-zinc-800 p-4 font-mono text-sm text-zinc-300 overflow-auto whitespace-pre-wrap">
            {result.output}
          </div>
        </div>
      </div>

      {/* Tips */}
      {result.tips.length > 0 && (
        <div className="rounded-xl border border-zinc-800 bg-zinc-900/50 p-4">
          <div className="text-sm font-medium text-zinc-300 mb-2">
            Optimization Tips
          </div>
          <ul className="space-y-1">
            {result.tips.map((tip, i) => (
              <li key={i} className="text-sm text-zinc-400 flex items-start gap-2">
                <span className="text-emerald-400 mt-0.5">&#8250;</span>
                {tip}
              </li>
            ))}
          </ul>
        </div>
      )}
    </div>
  );
}
