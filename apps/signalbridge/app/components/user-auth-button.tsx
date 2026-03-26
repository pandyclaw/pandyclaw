"use client";

import { useAuth } from "@/lib/auth";

export function UserAuthButton() {
  const { user, loading, signInWithApple, signOut } = useAuth();

  if (loading) {
    return (
      <div className="h-9 w-24 rounded-lg bg-zinc-800 animate-pulse" />
    );
  }

  if (user) {
    const initial = (
      user.user_metadata?.full_name?.[0] ||
      user.email?.[0] ||
      "U"
    ).toUpperCase();

    return (
      <div className="flex items-center gap-3">
        <div className="h-8 w-8 rounded-full bg-emerald-500/20 border border-emerald-500/30 flex items-center justify-center text-sm font-medium text-emerald-400">
          {initial}
        </div>
        <button
          onClick={signOut}
          className="text-sm text-zinc-400 hover:text-white transition"
        >
          Sign Out
        </button>
      </div>
    );
  }

  return (
    <button
      onClick={signInWithApple}
      className="flex items-center gap-2 px-4 py-2 rounded-lg bg-white text-black text-sm font-medium hover:bg-zinc-200 transition"
    >
      <svg className="h-4 w-4" viewBox="0 0 17 20" fill="currentColor">
        <path d="M13.545 10.239c-.022-2.234 1.823-3.306 1.906-3.358-.037-.054-1.04-1.594-2.647-1.923-.736-.152-1.478-.033-2.142.245-.45.188-.843.188-1.27.006-.635-.271-1.349-.404-2.083-.26-1.519.29-2.669 1.335-3.264 3.143-1.271 3.62.353 8.926 2.424 11.34.794 1.114 1.681 2.347 2.84 2.314.556-.014.958-.357 1.782-.357.825 0 1.19.357 1.8.343 1.2-.02 1.972-1.12 2.757-2.24.547-.79.946-1.639 1.157-2.525-2.525-.97-2.26-4.728.54-5.728z" />
        <path d="M11.15 3.292C11.85 2.441 12.28 1.295 12.15.1c-1.04.044-2.25.715-2.97 1.566-.644.756-1.215 1.97-1.065 3.125 1.16.088 2.35-.6 3.035-1.5z" />
      </svg>
      Sign in with Apple
    </button>
  );
}
