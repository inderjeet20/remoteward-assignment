import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:remoteward_feedback/core/theme/app_theme.dart';
import 'package:remoteward_feedback/core/utils/page_transitions.dart';
import 'package:remoteward_feedback/data/models/media_attachment.dart';
import 'package:remoteward_feedback/presentation/blocs/auth/auth_bloc.dart';
import 'package:remoteward_feedback/presentation/blocs/auth/auth_state.dart';
import 'package:remoteward_feedback/presentation/blocs/export/export_bloc.dart';
import 'package:remoteward_feedback/presentation/blocs/export/export_event.dart';
import 'package:remoteward_feedback/presentation/blocs/feedback_form/feedback_form_bloc.dart';
import 'package:remoteward_feedback/presentation/blocs/feedback_form/feedback_form_event.dart';
import 'package:remoteward_feedback/presentation/blocs/feedback_form/feedback_form_state.dart';
import 'package:remoteward_feedback/presentation/screens/thank_you_screen.dart';
import 'package:remoteward_feedback/presentation/widgets/animated_press_button.dart';
import 'package:remoteward_feedback/presentation/widgets/step_progress_header.dart';

/// Screen 4: Media Collection Screen (images, screenshots & videos -> Scoped Storage).
class MediaCollectionScreen extends StatefulWidget {
  const MediaCollectionScreen({super.key});

  @override
  State<MediaCollectionScreen> createState() => _MediaCollectionScreenState();
}

class _MediaCollectionScreenState extends State<MediaCollectionScreen> {
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage(ImageSource source) async {
    final file = await _picker.pickImage(source: source, imageQuality: 88);
    if (file == null || !mounted) return;
    final size = await File(file.path).length();
    if (!mounted) return;
    context.read<FeedbackFormBloc>().add(
          MediaAttachmentAdded(
            sourcePath: file.path,
            fileName: p.basename(file.path),
            mediaType: MediaType.image,
            sizeBytes: size,
          ),
        );
  }

  Future<void> _pickVideo(ImageSource source) async {
    final file = await _picker.pickVideo(
      source: source,
      maxDuration: const Duration(minutes: 2),
    );
    if (file == null || !mounted) return;
    final size = await File(file.path).length();
    if (!mounted) return;
    context.read<FeedbackFormBloc>().add(
          MediaAttachmentAdded(
            sourcePath: file.path,
            fileName: p.basename(file.path),
            mediaType: MediaType.video,
            sizeBytes: size,
          ),
        );
  }

  void _onSubmit() {
    final authState = context.read<AuthBloc>().state;
    if (authState is! AuthAuthenticated) return;
    context.read<FeedbackFormBloc>().add(FeedbackSubmitted(authState.owner));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Attach Evidence'),
      ),
      body: SafeArea(
        child: BlocConsumer<FeedbackFormBloc, FeedbackFormState>(
          listener: (context, state) {
            if (state.status == FeedbackFormStatus.submitted) {
              final authState = context.read<AuthBloc>().state;
              if (authState is AuthAuthenticated) {
                context
                    .read<ExportBloc>()
                    .add(ExportSummaryRequested(authState.owner.uid));
              }
              Navigator.of(context).pushAndRemoveUntil(
                SmoothPageRoute(page: const ThankYouScreen()),
                (_) => false,
              );
            } else if (state.status == FeedbackFormStatus.error &&
                state.errorMessage != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  behavior: SnackBarBehavior.floating,
                  backgroundColor: AppTheme.danger,
                  content: Text(state.errorMessage!),
                ),
              );
            }
          },
          builder: (context, state) {
            final isSubmitting = state.status == FeedbackFormStatus.submitting;

            return Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const StepProgressHeader(
                          currentStep: 3,
                          title: 'Media Collection',
                          subtitle:
                              'Attach screenshots, photos, or screen recordings. Files are saved to Downloads via MediaStore.',
                        ),
                        const SizedBox(height: 24),
                        GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 1.55,
                          children: [
                            _MediaActionCard(
                              icon: Icons.photo_library_outlined,
                              label: 'Pick Image',
                              color: AppTheme.primary,
                              onTap: () => _pickImage(ImageSource.gallery),
                            ),
                            _MediaActionCard(
                              icon: Icons.camera_alt_outlined,
                              label: 'Take Photo',
                              color: const Color(0xFF7C3AED),
                              onTap: () => _pickImage(ImageSource.camera),
                            ),
                            _MediaActionCard(
                              icon: Icons.video_library_outlined,
                              label: 'Pick Video',
                              color: AppTheme.accent,
                              onTap: () => _pickVideo(ImageSource.gallery),
                            ),
                            _MediaActionCard(
                              icon: Icons.videocam_outlined,
                              label: 'Record Video',
                              color: AppTheme.warning,
                              onTap: () => _pickVideo(ImageSource.camera),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Attached Media (${state.attachments.length})',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (state.attachments.isEmpty)
                              const Text(
                                'Optional',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (state.attachments.isEmpty)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 28),
                            decoration: BoxDecoration(
                              color: AppTheme.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppTheme.border),
                            ),
                            child: Column(
                              children: const [
                                Icon(
                                  Icons.perm_media_outlined,
                                  size: 36,
                                  color: AppTheme.textSecondary,
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'No screenshots or videos added yet',
                                  style: TextStyle(
                                    color: AppTheme.textSecondary,
                                    fontSize: 13.5,
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: state.attachments.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final item = state.attachments[index];
                              return AnimatedSwitcher(
                                duration: const Duration(milliseconds: 250),
                                child: Container(
                                  key: ValueKey(item.id),
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: AppTheme.surface,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: AppTheme.border),
                                  ),
                                  child: Row(
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(10),
                                        child: item.mediaType == MediaType.image
                                            ? Image.file(
                                                File(item.localPath),
                                                width: 52,
                                                height: 52,
                                                fit: BoxFit.cover,
                                              )
                                            : Container(
                                                width: 52,
                                                height: 52,
                                                color: AppTheme.primarySoft,
                                                child: const Icon(
                                                  Icons.play_circle_fill_rounded,
                                                  color: AppTheme.primary,
                                                  size: 28,
                                                ),
                                              ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              item.fileName,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w600,
                                                fontSize: 13.5,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              '${item.mediaType.name.toUpperCase()} • ${item.formattedSize}',
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: AppTheme.textSecondary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        onPressed: () {
                                          context.read<FeedbackFormBloc>().add(
                                                MediaAttachmentRemoved(item.id),
                                              );
                                        },
                                        icon: const Icon(
                                          Icons.delete_outline_rounded,
                                          color: AppTheme.danger,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
                  child: AnimatedPressButton(
                    label: 'Submit Feedback',
                    icon: Icons.check_circle_outline_rounded,
                    isLoading: isSubmitting,
                    onPressed: _onSubmit,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _MediaActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _MediaActionCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Ink(
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.border),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
