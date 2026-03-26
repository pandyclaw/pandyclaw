import os
from datetime import date

today = date.today().strftime("%B %d, %Y")
BUSINESS = "Axis Technologies LLC"
ADDRESS = "339 Market St, Saddle Brook, NJ 07663"
EMAIL = "axistechsupport@gmail.com"
STATE = "New Jersey"
COUNTY = "Bergen County"

apps = {
    "reviewbot": {"name": "ReviewBot", "desc": "an AI-powered platform for analyzing customer reviews and generating intelligent responses", "ai": True, "fin": False, "url": "https://reviewbot.vercel.app"},
    "contextkit": {"name": "ContextKit", "desc": "an AI-powered context and knowledge management platform", "ai": True, "fin": False, "url": "https://contextkit.vercel.app"},
    "pulse-news": {"name": "Pulse News", "desc": "an AI-curated news aggregation and summarization platform", "ai": True, "fin": False, "url": "https://pulsenews.vercel.app"},
    "mcpguard": {"name": "MCPGuard", "desc": "an MCP server security monitoring and protection platform", "ai": False, "fin": False, "url": "https://mcpguard.vercel.app"},
    "marketbrief": {"name": "MarketBrief", "desc": "an AI-powered financial market analysis and briefing platform", "ai": True, "fin": True, "url": "https://marketbrief.vercel.app"},
    "signalbridge": {"name": "SignalBridge", "desc": "an AI-powered financial signal detection and analysis platform", "ai": True, "fin": True, "url": "https://signalbridge.vercel.app"},
}

def html_wrap(title, app_name, body):
    return f"""<!DOCTYPE html>
<html lang="en"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
<title>{title} - {app_name}</title>
<style>body{{font-family:-apple-system,BlinkMacSystemFont,'Segoe UI',Roboto,sans-serif;max-width:800px;margin:0 auto;padding:40px 20px;color:#333;line-height:1.6}}h1{{font-size:28px;border-bottom:2px solid #333;padding-bottom:10px}}h2{{font-size:20px;margin-top:30px;color:#1a1a1a}}h3{{font-size:16px;margin-top:20px}}p,li{{font-size:15px}}a{{color:#0066cc}}.last-updated{{color:#666;font-style:italic;margin-bottom:30px}}ul{{padding-left:20px}}</style>
</head><body><h1>{title}</h1><p class="last-updated">Last updated: {today}</p>{body}</body></html>"""
