import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remoteward_feedback/core/theme/app_theme.dart';
import 'package:remoteward_feedback/core/utils/page_transitions.dart';
import 'package:remoteward_feedback/presentation/blocs/auth/auth_bloc.dart';
import 'package:remoteward_feedback/presentation/blocs/auth/auth_event.dart';
import 'package:remoteward_feedback/presentation/blocs/auth/auth_state.dart';
import 'package:remoteward_feedback/presentation/screens/user_details_screen.dart';
import 'package:remoteward_feedback/presentation/widgets/animated_press_button.dart';

/// Screen 1: Google Login Screen for the Device Owner.
class GoogleLoginScreen extends StatefulWidget {
  const GoogleLoginScreen({super.key});

  @override
  State<GoogleLoginScreen> createState() => _GoogleLoginScreenState();
}

class _GoogleLoginScreenState extends State<GoogleLoginScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeIn;
  late final Animation<Offset> _slideUp;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    )..forward();
    _fadeIn = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _slideUp = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthAuthenticated) {
            Navigator.of(context).pushReplacement(
              SmoothPageRoute(page: const UserDetailsScreen()),
            );
          } else if (state is AuthError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                behavior: SnackBarBehavior.floating,
                backgroundColor: AppTheme.danger,
                content: Text(state.message),
              ),
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is AuthLoading;

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: FadeTransition(
                opacity: _fadeIn,
                child: SlideTransition(
                  position: _slideUp,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Spacer(),
                      Container(
                        width: 68,
                        height: 68,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppTheme.primary, Color(0xFF7C3AED)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.primary.withValues(alpha: 0.28),
                              blurRadius: 24,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.bug_report_rounded,
                          color: Colors.white,
                          size: 34,
                        ),
                      ),
                      const SizedBox(height: 28),
                      const Text(
                        'RemoteWard\nFeedback Studio',
                        style: TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                          height: 1.15,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Collect structured bug reports, screenshots, and videos offline—with biometric-protected CSV export.',
                        style: TextStyle(
                          fontSize: 15.5,
                          color: AppTheme.textSecondary,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 28),
                      _SecurityFeatureRow(
                        icon: Icons.verified_user_outlined,
                        title: 'Device Owner Verified',
                        subtitle: 'Firebase Google Sign-In locks access to your session.',
                      ),
                      const SizedBox(height: 14),
                      _SecurityFeatureRow(
                        icon: Icons.storage_rounded,
                        title: 'Local SQL + Scoped Storage',
                        subtitle: 'SQLite persistence & Android MediaStore Downloads.',
                      ),
                      const SizedBox(height: 14),
                      _SecurityFeatureRow(
                        icon: Icons.fingerprint_rounded,
                        title: 'Biometric CSV Export',
                        subtitle: 'Fingerprint or device PIN required before exporting.',
                      ),
                      const Spacer(flex: 2),
                      AnimatedPressButton(
                        label: 'Continue with Google',
                        icon: Icons.login_rounded,
                        isLoading: isLoading,
                        onPressed: () {
                          context
                              .read<AuthBloc>()
                              .add(const AuthGoogleSignInRequested());
                        },
                      ),
                      const SizedBox(height: 12),
                      const Center(
                        child: Text(
                          'Only the authenticated device owner can collect & export data.',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SecurityFeatureRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _SecurityFeatureRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: AppTheme.primarySoft,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: AppTheme.primary, size: 21),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
