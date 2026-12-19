import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remoteward_feedback/core/theme/app_theme.dart';
import 'package:remoteward_feedback/core/utils/page_transitions.dart';
import 'package:remoteward_feedback/presentation/blocs/feedback_form/feedback_form_bloc.dart';
import 'package:remoteward_feedback/presentation/blocs/feedback_form/feedback_form_event.dart';
import 'package:remoteward_feedback/presentation/screens/user_details_screen.dart';
import 'package:remoteward_feedback/presentation/widgets/animated_press_button.dart';

/// Screen 5: Thank You Screen with animated confirmation and automatic
/// redirect back to User Details Screen to accept another entry.
class ThankYouScreen extends StatefulWidget {
  const ThankYouScreen({super.key});

  @override
  State<ThankYouScreen> createState() => _ThankYouScreenState();
}

class _ThankYouScreenState extends State<ThankYouScreen>
    with SingleTickerProviderStateMixin {
  static const int _redirectSeconds = 4;

  late final AnimationController _controller;
  Timer? _timer;
  int _secondsRemaining = _redirectSeconds;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_secondsRemaining <= 1) {
        timer.cancel();
        _redirectToUserDetails();
      } else {
        setState(() => _secondsRemaining--);
      }
    });
  }

  void _redirectToUserDetails() {
    _timer?.cancel();
    context.read<FeedbackFormBloc>().add(const FeedbackFormReset());
    Navigator.of(context).pushAndRemoveUntil(
      SmoothPageRoute(page: const UserDetailsScreen()),
      (_) => false,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final entry = context.read<FeedbackFormBloc>().state.submittedEntry;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              ScaleTransition(
                scale: CurvedAnimation(
                  parent: _controller,
                  curve: Curves.elasticOut,
                ),
                child: Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    color: AppTheme.accentSoft,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppTheme.accent.withValues(alpha: 0.35),
                      width: 3,
                    ),
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    color: AppTheme.accent,
                    size: 52,
                  ),
                ),
              ),
              const SizedBox(height: 28),
              const Text(
                'Thank You!',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Your feedback and media have been securely saved to local SQLite and Scoped Storage.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  color: AppTheme.textSecondary,
                  height: 1.5,
                ),
              ),
              if (entry != null) ...[
                const SizedBox(height: 24),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.bugTitle,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Reporter: ${entry.reporterName} • ${entry.media.length} attachment(s)',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const Spacer(),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 1.0, end: 0.0),
                  duration: const Duration(seconds: _redirectSeconds),
                  builder: (context, value, _) {
                    return LinearProgressIndicator(
                      value: value,
                      minHeight: 6,
                      backgroundColor: AppTheme.border,
                      color: AppTheme.primary,
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Redirecting to User Details in ${_secondsRemaining}s...',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 18),
              AnimatedPressButton(
                label: 'Submit Another Feedback Now',
                icon: Icons.add_circle_outline_rounded,
                onPressed: _redirectToUserDetails,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
