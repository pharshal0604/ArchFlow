/// Centralized route path constants for ArchFlow.
/// Always use these constants — never hard-code path strings.
class AppRoutes {
  AppRoutes._();

  // ─── Public / Auth ──────────────────────────────────────────────────────────
  static const String home = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String resetPassword = '/reset-password';
  static const String otpVerification = '/otp-verification';

  /// After registration: /check-email?email=user@example.com
  static const String checkEmail = '/check-email';

  // ─── Protected ──────────────────────────────────────────────────────────────
  static const String dashboard = '/dashboard';
  static const String chat = '/chat';
  static const String profile = '/profile';
  static const String project = '/project';
  static const String team = '/team';
  static const String architecture = '/architecture';
  static const String integrations = '/integrations';

  // ─── Misc / always accessible ───────────────────────────────────────────────
  static const String legal = '/legal';

  // ─── Helpers ────────────────────────────────────────────────────────────────

  /// Build the check-email URL with the email as a query parameter.
  static String checkEmailPath(String email) =>
      '$checkEmail?email=${Uri.encodeComponent(email)}';

  /// Auth routes (login/register only) — redirect to dashboard if authenticated.
  static const List<String> authRoutes = [login, register, resetPassword];

  /// Verification routes — accessible regardless of auth state.
  static const List<String> verificationRoutes = [checkEmail, otpVerification];

  /// All routes that require authentication.
  static const List<String> protectedRoutes = [
    dashboard,
    chat,
    profile,
    project,
    team,
    architecture,
    integrations,
  ];
}
