import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remoteward_feedback/core/theme/app_theme.dart';
import 'package:remoteward_feedback/core/utils/page_transitions.dart';
import 'package:remoteward_feedback/data/models/device_owner.dart';
import 'package:remoteward_feedback/presentation/blocs/auth/auth_bloc.dart';
import 'package:remoteward_feedback/presentation/blocs/auth/auth_event.dart';
import 'package:remoteward_feedback/presentation/blocs/auth/auth_state.dart';
import 'package:remoteward_feedback/presentation/blocs/export/export_bloc.dart';
import 'package:remoteward_feedback/presentation/blocs/export/export_event.dart';
import 'package:remoteward_feedback/presentation/blocs/export/export_state.dart';
import 'package:remoteward_feedback/presentation/blocs/feedback_form/feedback_form_bloc.dart';
import 'package:remoteward_feedback/presentation/blocs/feedback_form/feedback_form_event.dart';
import 'package:remoteward_feedback/presentation/screens/bug_description_screen.dart';
import 'package:remoteward_feedback/presentation/screens/google_login_screen.dart';
import 'package:remoteward_feedback/presentation/widgets/animated_press_button.dart';
import 'package:remoteward_feedback/presentation/widgets/feedback_history_sheet.dart';
import 'package:remoteward_feedback/presentation/widgets/step_progress_header.dart';

/// Screen 2: User Details Screen (with Device Owner bar & Biometric Export access).
class UserDetailsScreen extends StatefulWidget {
  const UserDetailsScreen({super.key});

  @override
  State<UserDetailsScreen> createState() => _UserDetailsScreenState();
}

class _UserDetailsScreenState extends State<UserDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _contactController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final formBloc = context.read<FeedbackFormBloc>();
    formBloc.add(const FeedbackFormInitialized());
    _nameController.text = formBloc.state.reporterName;
    _emailController.text = formBloc.state.reporterEmail;
    _contactController.text = formBloc.state.reporterContact;

    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      context.read<ExportBloc>().add(ExportSummaryRequested(authState.owner.uid));
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  void _openHistorySheet(DeviceOwner owner) {
    context.read<ExportBloc>().add(ExportSummaryRequested(owner.uid));
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BlocProvider.value(
        value: context.read<ExportBloc>(),
        child: FeedbackHistorySheet(ownerUid: owner.uid),
      ),
    );
  }

  void _onContinue() {
    if (!_formKey.currentState!.validate()) return;
    context.read<FeedbackFormBloc>().add(
          UserDetailsUpdated(
            name: _nameController.text,
            email: _emailController.text,
            contact: _contactController.text,
          ),
        );
    Navigator.of(context).push(
      SmoothPageRoute(page: const BugDescriptionScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthUnauthenticated) {
          Navigator.of(context).pushAndRemoveUntil(
            SmoothPageRoute(page: const GoogleLoginScreen()),
            (_) => false,
          );
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              _buildOwnerHeader(context),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const StepProgressHeader(
                          currentStep: 1,
                          title: 'User Details',
                          subtitle:
                              'Enter the contact information of the person reporting this feedback.',
                        ),
                        const SizedBox(height: 28),
                        const _FieldLabel('Full Name'),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _nameController,
                          textInputAction: TextInputAction.next,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                            hintText: 'e.g. Aarav Sharma',
                            prefixIcon: Icon(Icons.person_outline_rounded),
                          ),
                          validator: (v) {
                            if (v == null || v.trim().length < 2) {
                              return 'Please enter a valid name';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 18),
                        const _FieldLabel('Email Address'),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            hintText: 'e.g. aarav@example.com',
                            prefixIcon: Icon(Icons.mail_outline_rounded),
                          ),
                          validator: (v) {
                            final email = v?.trim() ?? '';
                            final regex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
                            if (!regex.hasMatch(email)) {
                              return 'Please enter a valid email address';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 18),
                        const _FieldLabel('Contact Number'),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _contactController,
                          keyboardType: TextInputType.phone,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => _onContinue(),
                          decoration: const InputDecoration(
                            hintText: 'e.g. +91 98765 43210',
                            prefixIcon: Icon(Icons.phone_outlined),
                          ),
                          validator: (v) {
                            final digits = (v ?? '').replaceAll(RegExp(r'\D'), '');
                            if (digits.length < 7) {
                              return 'Please enter a valid contact number';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
                child: AnimatedPressButton(
                  label: 'Continue to Bug Description',
                  icon: Icons.arrow_forward_rounded,
                  onPressed: _onContinue,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOwnerHeader(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, authState) {
        if (authState is! AuthAuthenticated) return const SizedBox.shrink();
        final owner = authState.owner;

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: const BoxDecoration(
            color: AppTheme.surface,
            border: Border(bottom: BorderSide(color: AppTheme.border)),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: AppTheme.primarySoft,
                backgroundImage: owner.photoUrl != null
                    ? NetworkImage(owner.photoUrl!)
                    : null,
                child: owner.photoUrl == null
                    ? Text(
                        owner.displayName.isNotEmpty
                            ? owner.displayName[0].toUpperCase()
                            : 'O',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primary,
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      owner.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13.5,
                      ),
                    ),
                    Text(
                      owner.email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              BlocBuilder<ExportBloc, ExportState>(
                builder: (context, exportState) {
                  return TextButton.icon(
                    onPressed: () => _openHistorySheet(owner),
                    style: TextButton.styleFrom(
                      backgroundColor: AppTheme.primarySoft,
                      foregroundColor: AppTheme.primary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.download_rounded, size: 17),
                    label: Text(
                      'Export (${exportState.totalEntries})',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12.5,
                      ),
                    ),
                  );
                },
              ),
              IconButton(
                tooltip: 'Sign Out',
                onPressed: () {
                  context.read<AuthBloc>().add(const AuthSignOutRequested());
                },
                icon: const Icon(Icons.logout_rounded, size: 20),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w700,
        color: AppTheme.textPrimary,
      ),
    );
  }
}
