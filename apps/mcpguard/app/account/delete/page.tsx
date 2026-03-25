"use client";
import { useState } from "react";
export default function DeletePage() {
  const [email, setEmail] = useState("");
  const [status, setStatus] = useState("");
  const go = async () => {
    const r = await fetch("/api/account/delete", { method: "POST", headers: {"Content-Type":"application/json"}, body: JSON.stringify({ email }) });
    const d = await r.json();
    setStatus(d.message || d.error);
  };
  return (
    <div className="min-h-screen bg-zinc-950 text-white flex items-center justify-center">
      <div className="max-w-md w-full px-6">
        <h1 className="text-2xl font-bold mb-4">Delete Your Account</h1>
        <p className="text-zinc-400 mb-6 text-sm">Enter your email to request data deletion.</p>
        <input type="email" value={email} onChange={e => setEmail(e.target.value)} placeholder="your@email.com" className="w-full rounded-lg bg-zinc-800 border border-zinc-700 px-4 py-2.5 text-sm text-white mb-4" />
        <button onClick={go} className="w-full rounded-lg bg-red-600 py-2.5 text-sm font-semibold hover:bg-red-500 transition">Request Deletion</button>
        {status && <p className="mt-4 text-sm text-zinc-400">{status}</p>}
      </div>
    </div>
  );
}
