import 'package:archflow/features/architecture_selection/presentation/screens/architecture_selection_screen.dart';
import 'package:archflow/features/auth/presentation/screens/check_email_screen.dart';
import 'package:archflow/features/auth/presentation/screens/login_screen.dart';
import 'package:archflow/features/auth/presentation/screens/otp_verification_screen.dart';
import 'package:archflow/features/auth/presentation/screens/register_screen.dart';
import 'package:archflow/features/auth/presentation/screens/reset_password_screen.dart';
import 'package:archflow/features/auth/presentation/providers/auth_provider.dart';
import 'package:archflow/features/backend_architecture/presentation/screens/backend_architecture_screen.dart';
import 'package:archflow/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:archflow/features/dashboard/presentation/screens/home_screen.dart';
import 'package:archflow/features/chat/presentation/screens/ai_chat_screen.dart';
import 'package:archflow/features/database_architecture/presentation/screens/database_architecture_screen.dart';
import 'package:archflow/features/frontend_architecture/presentation/screens/frontend_architecture_screen.dart';
import 'package:archflow/features/legal/presentation/screens/terms_and_conditions_screen.dart';
import 'package:archflow/features/profile/presentation/screens/onboarding_flow.dart';
import 'package:archflow/features/team/presentation/screens/team_management_screen.dart';
import 'package:archflow/features/project/presentation/screens/project_onboarding_flow_screen.dart';
import 'package:archflow/features/integrations/presentation/screens/github_integration_screen.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:archflow/core/router/routes.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class _RouterNotifier extends ChangeNotifier {
  _RouterNotifier(this._ref) {
    _ref.listen<AuthState>(authProvider, (_, _) => notifyListeners());
  }
  final Ref _ref;
}

final routerProvider = Provider<GoRouter>((ref) {
  final notifier = _RouterNotifier(ref);
  ref.onDispose(notifier.dispose);

  return GoRouter(
    initialLocation: AppRoutes.home,
    debugLogDiagnostics: true,
    refreshListenable: notifier,

    redirect: (context, state) {
      final authState = ref.read(authProvider);

      if (authState.isLoading) return null;

      final isAuthenticated = authState.isAuthenticated;
      final isProfileComplete = authState.isProfileComplete;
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
      final isProfileRoute = location.startsWith(AppRoutes.profile);
      final isIntegrationsRoute = location.startsWith(AppRoutes.integrations);

      // 1. Always allow verification routes
      if (isVerificationRoute) return null;

      // 2. Unauthenticated → login
      if (!isAuthenticated && isProtected) return AppRoutes.login;

      // 3. Authenticated but profile incomplete → force to /profile
      //    Allow /profile, /integrations, /legal through so they can finish
      if (isAuthenticated && !isProfileComplete) {
        if (isProfileRoute ||
            isIntegrationsRoute ||
            location == AppRoutes.legal) {
          return null;
        }
        return AppRoutes.profile;
      }

      // 4. Authenticated + complete on login/register → dashboard
      if (isAuthenticated && isProfileComplete && isAuthRoute) {
        return AppRoutes.dashboard;
      }

      // 5. Authenticated + complete on home → dashboard
      if (isAuthenticated && isProfileComplete && location == AppRoutes.home) {
        return AppRoutes.dashboard;
      }

      return null;
    },

    routes: [
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomeScreen(),
      ),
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
      GoRoute(
        path: AppRoutes.dashboard,
        builder: (context, state) => const DashboardScreen(),
      ),
      GoRoute(
        path: AppRoutes.chat,
        builder: (context, state) => const AIChatScreen(),
      ),
      GoRoute(
        path: AppRoutes.profile,
        builder: (context, state) => const OnboardingFlow(),
      ),
      GoRoute(
        path: AppRoutes.project,
        builder: (context, state) => const ProjectOnboardingFlow(),
      ),
      GoRoute(
        path: AppRoutes.team,
        builder: (context, state) => const TeamManagementScreen(),
      ),
      GoRoute(
        path: AppRoutes.architecture,

        builder: (context, state) => const ArchitectureSelectionScreen(),
        routes: [
          GoRoute(
            path: 'backend',
            builder: (context, state) => const BackendArchitectureScreen(),
          ),
          GoRoute(
            path: 'frontend',
            builder: (context, state) => const FrontendArchitectureScreen(),
          ),
          GoRoute(
            path: 'database',
            builder: (context, state) => const DatabaseArchitectureScreen(),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.integrations,
        builder: (context, state) => const GitHubIntegrationScreen(),
      ),
      GoRoute(
        path: AppRoutes.legal,
        builder: (context, state) => const TermsAndConditionsScreen(),
      ),
    ],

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
