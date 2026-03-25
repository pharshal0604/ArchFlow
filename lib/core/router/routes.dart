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
  static const String checkEmail = '/check-email';

  // ─── Protected ──────────────────────────────────────────────────────────────
  static const String dashboard = '/dashboard';
  static const String chat = '/chat';
  static const String profile = '/profile';
  static const String project = '/project';
  static const String team = '/team';
  static const String architecture = '/architecture';
  static const String integrations = '/integrations';
  static const String legal = '/legal';

  // ─── Architecture (parent + children) ───────────────────────────────────────
  static const String architectureBackend = '/architecture/backend';
  static const String architectureFrontend = '/architecture/frontend';
  static const String architectureDatabase = '/architecture/database';

  // ─── Helpers ────────────────────────────────────────────────────────────────

  static String checkEmailPath(String email) =>
      '$checkEmail?email=${Uri.encodeComponent(email)}';

  static const List<String> authRoutes = [login, register, resetPassword];

  static const List<String> verificationRoutes = [checkEmail, otpVerification];

  static const List<String> protectedRoutes = [
    dashboard,
    chat,
    profile,
    project,
    team,
    integrations,
    architecture,
    architectureBackend,
    architectureFrontend,
    architectureDatabase,
  ];
}
