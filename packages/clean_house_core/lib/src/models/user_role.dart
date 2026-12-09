/// Server-verified application roles.
///
/// Never trust a client-side UI selection as authorization; roles must come
/// from Supabase Auth / backend `user_roles` checks.
enum AppRole {
  guest,
  client,
  worker,
  admin;

  static AppRole fromServerClaim(String? raw) {
    return switch (raw?.toLowerCase().trim()) {
      'client' => AppRole.client,
      'worker' => AppRole.worker,
      'admin' => AppRole.admin,
      _ => AppRole.guest,
    };
  }
}
