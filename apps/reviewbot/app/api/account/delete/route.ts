export async function POST(request: Request) {
  try {
    const { email } = await request.json();
    if (!email) return Response.json({ error: "Email required" }, { status: 400 });
    console.log("[delete-request]", email);
    return Response.json({ message: "Deletion request received. Data will be removed within 30 days." });
  } catch {
    return Response.json({ error: "Server error" }, { status: 500 });
  }
}
