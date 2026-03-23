// ignore_for_file: avoid_print
import 'package:archflow/core/router/routes.dart';
import 'package:archflow/core/theme/app_color.dart';
import 'package:archflow/core/utils/app_snackbar.dart';
import 'package:archflow/features/auth/presentation/providers/auth_provider.dart';
import 'package:archflow/features/auth/presentation/widgets/remember_me_row.dart';
import 'package:archflow/shared/widgets/app_input_decoration.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  String _email = '';
  String _password = '';
  bool _obscurePassword = true;
  bool _rememberMe = false;

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      if (kDebugMode) print('❌ Form validation failed');
      return;
    }
    _formKey.currentState!.save();

    if (kDebugMode) {
      print('🎯 Starting login...');
      print('   Email: $_email');
      print('   Remember Me: $_rememberMe');
    }

    final success = await ref
        .read(authProvider.notifier)
        .login(email: _email, password: _password, rememberMe: _rememberMe);

    if (kDebugMode) print('✅ Login result: $success');
    if (!mounted) return;

    if (success) {
      AppSnackBar.show(
        context,
        icon: Icons.check_circle_outline,
        iconColor: AppColors.brandGreen,
        message: 'Login successful!',
      );
      // ✅ GoRouter: replace the entire back-stack with dashboard
      context.go(AppRoutes.dashboard);
    } else {
      final error = ref.read(authProvider).error;
      if (kDebugMode) print('❌ Login error: $error');

      AppSnackBar.show(
        context,
        icon: Icons.error_outline,
        iconColor: AppColors.error,
        message: error ?? 'Login failed. Please try again.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(authProvider.select((s) => s.isLoading));

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: SafeArea(
        child: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.only(
              top: 80,
              bottom: 80,
              left: 40,
              right: 40,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome Back',
                  style: GoogleFonts.lato(
                    fontSize: 38,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onBackground,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Please enter your email & password',
                  style: GoogleFonts.lato(
                    fontSize: 16,
                    color: Theme.of(context).textTheme.bodyMedium?.color,
                  ),
                ),
                const SizedBox(height: 30),

                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      // Email
                      TextFormField(
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [
                          AutofillHints.email,
                          AutofillHints.username,
                        ],
                        decoration: appInputDecoration(
                          context: context,
                          label: 'Email',
                          hint: 'test@gmail.com',
                          icon: Icons.email,
                        ),
                        onChanged: (v) => _email = v,
                        validator: (v) =>
                            v == null || !RegExp(r'^\S+@\S+\.\S+$').hasMatch(v)
                            ? 'Enter a valid email'
                            : null,
                      ),
                      const SizedBox(height: 16),

                      // Password
                      TextFormField(
                        obscureText: _obscurePassword,
                        decoration:
                            appInputDecoration(
                              context: context,
                              label: 'Password',
                              hint: '••••••••',
                              icon: Icons.lock,
                            ).copyWith(
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                ),
                                onPressed: () => setState(
                                  () => _obscurePassword = !_obscurePassword,
                                ),
                              ),
                            ),
                        onChanged: (v) => _password = v,
                        validator: (v) => v == null || v.isEmpty
                            ? 'Password is required'
                            : null,
                      ),
                      const SizedBox(height: 12),

                      // Remember me + forgot password
                      RememberMeRow(
                        value: _rememberMe,
                        onChanged: (v) =>
                            setState(() => _rememberMe = v ?? false),
                        onForgotPassword: () =>
                            // ✅ GoRouter: push onto the stack
                            context.push(AppRoutes.resetPassword),
                      ),
                      const SizedBox(height: 24),

                      // Submit button
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: isLoading ? null : _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.brandGreen,
                          ),
                          child: isLoading
                              ? const CircularProgressIndicator(
                                  color: Colors.white,
                                )
                              : Text(
                                  'Log In',
                                  style: GoogleFonts.lato(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Register link
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Don't have an account?",
                            style: GoogleFonts.lato(),
                          ),
                          TextButton(
                            onPressed: () =>
                                // ✅ GoRouter: go (replace) to register
                                context.go(AppRoutes.register),
                            child: Text(
                              'Sign Up',
                              style: GoogleFonts.lato(
                                color: AppColors.brandGreen,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
