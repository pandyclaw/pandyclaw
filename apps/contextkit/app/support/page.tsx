export default function SupportPage() {
  return (
    <div className="min-h-screen bg-zinc-950 text-white">
      <div className="max-w-2xl mx-auto px-6 py-16">
        <h1 className="text-3xl font-bold mb-8">Support</h1>
        <div className="space-y-6 text-zinc-300">
          <section>
            <h2 className="text-xl font-semibold text-white mb-3">FAQ</h2>
            <div className="space-y-4">
              <div><h3 className="font-medium text-white">How do I cancel?</h3><p className="text-sm text-zinc-400">Email axistechsupport@gmail.com or use the account settings page.</p></div>
              <div><h3 className="font-medium text-white">How do I delete my data?</h3><p className="text-sm text-zinc-400">Visit /account/delete or email axistechsupport@gmail.com.</p></div>
              <div><h3 className="font-medium text-white">How do I report a bug?</h3><p className="text-sm text-zinc-400">Email axistechsupport@gmail.com with details.</p></div>
            </div>
          </section>
          <section>
            <h2 className="text-xl font-semibold text-white mb-3">Contact</h2>
            <p>Email: <a href="mailto:axistechsupport@gmail.com" className="text-amber-400">axistechsupport@gmail.com</a></p>
            <p className="text-sm text-zinc-500 mt-2">Axis Technologies LLC | 339 Market St, Saddle Brook, NJ 07663</p>
          </section>
        </div>
      </div>
    </div>
  );
}
