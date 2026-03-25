import { readFile, writeFile, mkdir } from "fs/promises";
import path from "path";

const FILE = path.join(process.cwd(), "data", "waitlist.json");
const RE = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

async function load(): Promise<{email:string;at:string}[]> {
  try { return JSON.parse(await readFile(FILE, "utf-8")); } catch { return []; }
}

export async function POST(request: Request) {
  try {
    const { email } = await request.json();
    const e = (email || "").trim().toLowerCase();
    if (!e || !RE.test(e)) return Response.json({ error: "Invalid email" }, { status: 400 });
    await mkdir(path.dirname(FILE), { recursive: true }).catch(() => {});
    const list = await load();
    if (list.some(s => s.email === e)) return Response.json({ error: "Already on waitlist" }, { status: 409 });
    list.push({ email: e, at: new Date().toISOString() });
    await writeFile(FILE, JSON.stringify(list, null, 2));
    return Response.json({ message: "You're on the ContextKit waitlist!" });
  } catch { return Response.json({ error: "Server error" }, { status: 500 }); }
}
