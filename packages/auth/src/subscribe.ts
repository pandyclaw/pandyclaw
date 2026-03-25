import { readFile, writeFile, mkdir } from "fs/promises";
import path from "path";

const EMAIL_RE = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

interface Subscriber {
  email: string;
  subscribedAt: string;
  source?: string;
}

export function isValidEmail(email: string): boolean {
  return EMAIL_RE.test(email) && email.length <= 254;
}

export async function loadSubscribers(filePath: string): Promise<Subscriber[]> {
  try {
    return JSON.parse(await readFile(filePath, "utf-8"));
  } catch {
    return [];
  }
}

export async function addSubscriber(
  filePath: string,
  email: string,
  source?: string,
): Promise<{ ok: boolean; message: string; status: number }> {
  const normalized = email.trim().toLowerCase();

  if (!isValidEmail(normalized)) {
    return { ok: false, message: "Invalid email address.", status: 400 };
  }

  await mkdir(path.dirname(filePath), { recursive: true }).catch(() => {});
  const subscribers = await loadSubscribers(filePath);

  if (subscribers.some((s) => s.email === normalized)) {
    return { ok: false, message: "Already subscribed!", status: 409 };
  }

  if (subscribers.length >= 50_000) {
    return { ok: false, message: "Waitlist is full.", status: 503 };
  }

  subscribers.push({
    email: normalized,
    subscribedAt: new Date().toISOString(),
    source,
  });

  await writeFile(filePath, JSON.stringify(subscribers, null, 2));
  return { ok: true, message: "You're in!", status: 200 };
}
