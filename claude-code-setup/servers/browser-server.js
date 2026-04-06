#!/usr/bin/env node
import { Server } from "@modelcontextprotocol/sdk/server/index.js";
import { StdioServerTransport } from "@modelcontextprotocol/sdk/server/stdio.js";
import { CallToolRequestSchema, ListToolsRequestSchema } from "@modelcontextprotocol/sdk/types.js";
import { execSync } from "child_process";

const server = new Server(
  { name: "openclaw-browser", version: "1.0.0" },
  { capabilities: { tools: {} } }
);

const PROFILES = ["personal", "research", "ai-research", "markets"];

server.setRequestHandler(ListToolsRequestSchema, async () => ({
  tools: [
    { name: "browser_screenshot", description: "Screenshot of current tab in a Chrome profile",
      inputSchema: { type: "object", properties: { profile: { type: "string", enum: PROFILES } }, required: ["profile"] } },
    { name: "browser_snapshot", description: "Get page content/DOM from current tab",
      inputSchema: { type: "object", properties: { profile: { type: "string", enum: PROFILES } }, required: ["profile"] } },
    { name: "browser_navigate", description: "Navigate to URL in browser profile",
      inputSchema: { type: "object", properties: { profile: { type: "string", enum: PROFILES }, url: { type: "string" } }, required: ["profile", "url"] } },
    { name: "browser_tabs", description: "List open tabs in profile",
      inputSchema: { type: "object", properties: { profile: { type: "string", enum: PROFILES } }, required: ["profile"] } }
  ]
}));

server.setRequestHandler(CallToolRequestSchema, async (request) => {
  const { name, arguments: args } = request.params;
  try {
    const cmds = {
      browser_screenshot: `openclaw browser --browser-profile ${args.profile} screenshot`,
      browser_snapshot: `openclaw browser --browser-profile ${args.profile} snapshot`,
      browser_navigate: `openclaw browser --browser-profile ${args.profile} navigate "${args.url}"`,
      browser_tabs: `openclaw browser --browser-profile ${args.profile} tabs`
    };
    const result = execSync(cmds[name] || "echo unknown", { encoding: "utf8", timeout: 30000 });
    return { content: [{ type: "text", text: result }] };
  } catch (err) {
    return { content: [{ type: "text", text: `Error: ${err.message}` }], isError: true };
  }
});

await server.connect(new StdioServerTransport());
