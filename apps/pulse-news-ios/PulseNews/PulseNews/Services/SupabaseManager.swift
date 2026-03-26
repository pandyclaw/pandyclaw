import Foundation
import Supabase

final class SupabaseManager {
    static let shared = SupabaseManager()

    let client: SupabaseClient

    private init() {
        client = SupabaseClient(
            supabaseURL: URL(string: "https://odfuuzhinutjnprfavdq.supabase.co")!,
            supabaseKey: "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9kZnV1emhpbnV0am5wcmZhdmRxIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzQ1MDIxNjEsImV4cCI6MjA5MDA3ODE2MX0.n3gqpOaLgyAl637jcmpAoycmY5THW8GUERBLHMy4RSo"
        )
    }
}
