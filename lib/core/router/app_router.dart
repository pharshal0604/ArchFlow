import 'package:archflow/core/router/routes.dart';
import 'package:archflow/features/architecture/screens/architecture_selection_screen.dart';
import 'package:archflow/features/auth/presentation/providers/auth_provider.dart';
import 'package:archflow/features/auth/presentation/screens/login/login_screen.dart';
import 'package:archflow/features/auth/presentation/screens/login/reset_password_screen.dart';
import 'package:archflow/features/auth/presentation/screens/register/check_email_screen.dart';
import 'package:archflow/features/auth/presentation/screens/register/otp_verification_screen.dart';
import 'package:archflow/features/auth/presentation/screens/register/register_screen.dart';
import 'package:archflow/features/chat/presentation/screens/ai_chat_screen.dart';
import 'package:archflow/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:archflow/features/dashboard/presentation/screens/home.dart';
import 'package:archflow/features/integrations/presentation/screens/github_integration_screen.dart';
import 'package:archflow/features/legal/terms_and_conditions_screen.dart';
import 'package:archflow/features/profile/presentation/screens/onboarding_flow.dart';
import 'package:archflow/features/project/presentation/screens/project_onboarding_flow_screen.dart';
import 'package:archflow/features/team/presentation/screens/team_management_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

// ---------------------------------------------------------------------------
// Router notifier – bridges Riverpod authProvider → GoRouter redirect
// ---------------------------------------------------------------------------

class _RouterNotifier extends ChangeNotifier {
  _RouterNotifier(this._ref) {
    _ref.listen<AuthState>(authProvider, (_, _) => notifyListeners());
  }
  final Ref _ref;
}

// ---------------------------------------------------------------------------
// Router provider
// ---------------------------------------------------------------------------

final routerProvider = Provider<GoRouter>((ref) {
  final notifier = _RouterNotifier(ref);
  ref.onDispose(notifier.dispose);

  return GoRouter(
    initialLocation: AppRoutes.home,
    debugLogDiagnostics: true,
    refreshListenable: notifier,

    // ── Global redirect guard ──────────────────────────────────────────────
    redirect: (context, state) {
      final authState = ref.read(authProvider);
      if (authState.isLoading) return null;

      final isAuthenticated = authState.isAuthenticated;
      final location = state.matchedLocation;

      final isAuthRoute = AppRoutes.authRoutes.any(
        (r) => location.startsWith(r),
      );
      final isProtected = AppRoutes.protectedRoutes.any(
        (r) => location.startsWith(r),
      );
      final isVerificationRoute = AppRoutes.verificationRoutes.any(
        (r) => location.startsWith(r),
      );

      // ✅ Always allow verification routes — never redirect them
      if (isVerificationRoute) return null;

      // ✅ Unauthenticated user trying to access protected route
      if (!isAuthenticated && isProtected) return AppRoutes.login;

      // ✅ Authenticated user trying to access login/register
      if (isAuthenticated && isAuthRoute) return AppRoutes.dashboard;

      // ✅ Authenticated user on home → go to dashboard
      if (isAuthenticated && location == AppRoutes.home) {
        return AppRoutes.dashboard;
      }

      return null;
    },

    // ── Route table ───────────────────────────────────────────────────────
    routes: [
      // ── Landing / Home ──────────────────────────────────────────────────
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomeScreen(),
      ),

      // ── Auth ────────────────────────────────────────────────────────────
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.resetPassword,
        builder: (context, state) => const ResetPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.otpVerification,
        builder: (context, state) {
          final email = state.uri.queryParameters['email']!;
          return OtpVerificationScreen(email: email);
        },
      ),
      GoRoute(
        path: AppRoutes.checkEmail,
        redirect: (context, state) {
          final email = state.uri.queryParameters['email'];
          if (email == null || email.isEmpty) return AppRoutes.login;
          return null;
        },
        builder: (context, state) {
          final email = state.uri.queryParameters['email']!;
          return CheckEmailScreen(email: email);
        },
      ),

      // ── Dashboard (protected) ───────────────────────────────────────────
      GoRoute(
        path: AppRoutes.dashboard,
        builder: (context, state) => const DashboardScreen(),
      ),

      // ── AI Chat (protected) ─────────────────────────────────────────────
      GoRoute(
        path: AppRoutes.chat,
        builder: (context, state) => const AIChatScreen(),
      ),

      // ── User Profile Onboarding (protected) ─────────────────────────────
      GoRoute(
        path: AppRoutes.profile,
        builder: (context, state) => const OnboardingFlow(),
      ),

      // ── Project Creation Flow (protected) ───────────────────────────────
      GoRoute(
        path: AppRoutes.project,
        builder: (context, state) => const ProjectOnboardingFlow(),
      ),

      // ── Team Management (protected) ─────────────────────────────────────
      GoRoute(
        path: AppRoutes.team,
        builder: (context, state) => const TeamManagementScreen(),
      ),

      // ── Architecture Tools (protected) ──────────────────────────────────
      GoRoute(
        path: AppRoutes.architecture,
        builder: (context, state) => const ArchitectureSelectionScreen(),
      ),

      // ── Integrations / GitHub (protected) ───────────────────────────────
      GoRoute(
        path: AppRoutes.integrations,
        builder: (context, state) => const GitHubIntegrationScreen(),
      ),

      // ── Legal (always accessible) ────────────────────────────────────────
      GoRoute(
        path: AppRoutes.legal,
        builder: (context, state) => const TermsAndConditionsScreen(),
      ),
    ],

    // ── Error page ────────────────────────────────────────────────────────
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text(
          'Page not found: ${state.uri}',
          style: const TextStyle(fontSize: 16),
        ),
      ),
    ),
  );
});
