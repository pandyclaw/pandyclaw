export default function SupportPage() {
  return (
    <div className="min-h-screen bg-zinc-950 text-white">
      <div className="max-w-2xl mx-auto px-6 py-16">
        <h1 className="text-3xl font-bold mb-8">Support</h1>
        <div className="space-y-6 text-zinc-300">
          <section>
            <h2 className="text-xl font-semibold text-white mb-3">FAQ</h2>
            <div className="space-y-4">
              <div><h3 className="font-medium text-white">How do I cancel?</h3><p className="text-sm text-zinc-400">Email pandyclaw16@gmail.com or use the account settings page.</p></div>
              <div><h3 className="font-medium text-white">How do I delete my data?</h3><p className="text-sm text-zinc-400">Visit /account/delete or email pandyclaw16@gmail.com.</p></div>
              <div><h3 className="font-medium text-white">How do I report a bug?</h3><p className="text-sm text-zinc-400">Email pandyclaw16@gmail.com with details.</p></div>
            </div>
          </section>
          <section>
            <h2 className="text-xl font-semibold text-white mb-3">Contact</h2>
            <p>Email: <a href="mailto:pandyclaw16@gmail.com" className="text-amber-400">pandyclaw16@gmail.com</a></p>
            <p className="text-sm text-zinc-500 mt-2">PandyClaw | California, USA</p>
          </section>
        </div>
      </div>
    </div>
  );
}
