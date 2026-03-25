import { readFile, writeFile } from "fs/promises";
import path from "path";

const SUBSCRIBERS_FILE = path.join(process.cwd(), "data", "subscribers.json");

interface Subscriber {
  email: string;
  subscribedAt: string;
}

async function getSubscribers(): Promise<Subscriber[]> {
  try {
    const raw = await readFile(SUBSCRIBERS_FILE, "utf-8");
    return JSON.parse(raw);
  } catch {
    return [];
  }
}

async function saveSubscribers(subscribers: Subscriber[]) {
  await writeFile(SUBSCRIBERS_FILE, JSON.stringify(subscribers, null, 2));
}

const EMAIL_RE = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

export async function POST(request: Request) {
  try {
    const body = await request.json();
    const email = (body.email || "").trim().toLowerCase();

    if (!email || !EMAIL_RE.test(email)) {
      return Response.json({ error: "Invalid email address." }, { status: 400 });
    }

    const subscribers = await getSubscribers();

    if (subscribers.some((s) => s.email === email)) {
      return Response.json({ error: "Already subscribed!" }, { status: 409 });
    }

    subscribers.push({ email, subscribedAt: new Date().toISOString() });
    await saveSubscribers(subscribers);

    return Response.json({ message: "You're in! First brief arrives tomorrow morning." });
  } catch {
    return Response.json({ error: "Server error. Try again." }, { status: 500 });
  }
}
