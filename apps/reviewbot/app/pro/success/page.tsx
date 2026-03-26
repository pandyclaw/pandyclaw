export default function SuccessPage() {
  return (
    <div className="min-h-screen bg-zinc-950 flex items-center justify-center">
      <div className="text-center">
        <div className="text-5xl mb-4">🎉</div>
        <h1 className="text-2xl font-bold text-white mb-2">Welcome to Pro!</h1>
        <p className="text-zinc-400 mb-6">Your subscription is now active. Enjoy all premium features.</p>
        <a href="/" className="inline-block px-6 py-3 bg-emerald-600 hover:bg-emerald-500 text-white rounded-xl font-medium transition">
          Go to App →
        </a>
      </div>
    </div>
  );
}
