#!/usr/bin/env node
import { Server } from "@modelcontextprotocol/sdk/server/index.js";
import { StdioServerTransport } from "@modelcontextprotocol/sdk/server/stdio.js";
import { CallToolRequestSchema, ListToolsRequestSchema } from "@modelcontextprotocol/sdk/types.js";
import { execSync } from "child_process";
import { readFileSync, writeFileSync, existsSync } from "fs";
import { join } from "path";

const WS = "/Users/pandy/.openclaw/workspace-cleo";
const server = new Server({ name: "pandyclaw-memory", version: "1.0.0" }, { capabilities: { tools: {} } });

server.setRequestHandler(ListToolsRequestSchema, async () => ({
  tools: [
    { name: "memory_read", description: "Read a workspace file (e.g. STATE.md, memory/KNOWLEDGE.md)",
      inputSchema: { type: "object", properties: { file: { type: "string" } }, required: ["file"] } },
    { name: "memory_write", description: "Write and commit a workspace file",
      inputSchema: { type: "object", properties: { file: { type: "string" }, content: { type: "string" } }, required: ["file", "content"] } },
    { name: "memory_search", description: "Search across workspace memory files",
      inputSchema: { type: "object", properties: { query: { type: "string" } }, required: ["query"] } },
    { name: "memory_list", description: "List memory files",
      inputSchema: { type: "object", properties: {} } }
  ]
}));

server.setRequestHandler(CallToolRequestSchema, async (request) => {
  const { name, arguments: args } = request.params;
  try {
    if (name === "memory_read") {
      const fp = join(WS, args.file);
      return { content: [{ type: "text", text: existsSync(fp) ? readFileSync(fp, "utf8") : `Not found: ${args.file}` }] };
    }
    if (name === "memory_write") {
      writeFileSync(join(WS, args.file), args.content, "utf8");
      execSync(`cd ${WS} && git add -A && git commit -m "memory: update ${args.file}" && git push`, { encoding: "utf8" });
      return { content: [{ type: "text", text: `Saved: ${args.file}` }] };
    }
    if (name === "memory_search") {
      const r = execSync(`grep -r "${args.query}" ${WS}/memory --include="*.md" -l 2>/dev/null | head -10`, { encoding: "utf8", shell: true });
      return { content: [{ type: "text", text: r || "No results" }] };
    }
    if (name === "memory_list") {
      const r = execSync(`find ${WS}/memory -name "*.md" | sed "s|${WS}/||"`, { encoding: "utf8" });
      return { content: [{ type: "text", text: r }] };
    }
  } catch (err) {
    return { content: [{ type: "text", text: `Error: ${err.message}` }], isError: true };
  }
});

await server.connect(new StdioServerTransport());
