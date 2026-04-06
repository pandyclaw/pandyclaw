#!/usr/bin/env node
import { Server } from "@modelcontextprotocol/sdk/server/index.js";
import { StdioServerTransport } from "@modelcontextprotocol/sdk/server/stdio.js";
import { CallToolRequestSchema, ListToolsRequestSchema } from "@modelcontextprotocol/sdk/types.js";
import { execSync } from "child_process";

const CHANNELS = {
  "daily-intel": "1479748527893778563",
  "pandy-center": "1480295472701640714",
  "operations": "1479748527893778563",
};
const server = new Server({ name: "pandyclaw-discord", version: "1.0.0" }, { capabilities: { tools: {} } });

server.setRequestHandler(ListToolsRequestSchema, async () => ({
  tools: [
    { name: "discord_send", description: "Send message to a Discord channel",
      inputSchema: { type: "object", properties: {
        channel: { type: "string", enum: Object.keys(CHANNELS) },
        message: { type: "string" }
      }, required: ["channel", "message"] } }
  ]
}));

server.setRequestHandler(CallToolRequestSchema, async (request) => {
  const { name, arguments: args } = request.params;
  try {
    const channelId = CHANNELS[args.channel] || args.channel;
    const safe = args.message.replace(/"/g, '\\"');
    const cmd = `openclaw message send --channel discord --target "channel:${channelId}" --message "${safe}"`;
    const result = execSync(cmd, { encoding: "utf8", timeout: 15000 });
    return { content: [{ type: "text", text: `Sent! ${result}` }] };
  } catch (err) {
    return { content: [{ type: "text", text: `Error: ${err.message}` }], isError: true };
  }
});

await server.connect(new StdioServerTransport());
