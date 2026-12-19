import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remoteward_feedback/core/theme/app_theme.dart';
import 'package:remoteward_feedback/core/utils/page_transitions.dart';
import 'package:remoteward_feedback/presentation/blocs/feedback_form/feedback_form_bloc.dart';
import 'package:remoteward_feedback/presentation/blocs/feedback_form/feedback_form_event.dart';
import 'package:remoteward_feedback/presentation/blocs/feedback_form/feedback_form_state.dart';
import 'package:remoteward_feedback/presentation/screens/media_collection_screen.dart';
import 'package:remoteward_feedback/presentation/widgets/animated_press_button.dart';
import 'package:remoteward_feedback/presentation/widgets/step_progress_header.dart';

/// Screen 3: Bug Description Screen with Severity, Category & Auto Device Info.
class BugDescriptionScreen extends StatefulWidget {
  const BugDescriptionScreen({super.key});

  @override
  State<BugDescriptionScreen> createState() => _BugDescriptionScreenState();
}

class _BugDescriptionScreenState extends State<BugDescriptionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();

  late String _selectedCategory;
  late String _selectedSeverity;

  static const _categories = ['UI/UX', 'Crash', 'Performance', 'Network', 'Other'];
  static const _severities = ['Low', 'Medium', 'High', 'Critical'];

  @override
  void initState() {
    super.initState();
    final state = context.read<FeedbackFormBloc>().state;
    _titleController.text = state.bugTitle;
    _descController.text = state.bugDescription;
    _selectedCategory = state.bugCategory;
    _selectedSeverity = state.bugSeverity;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _onContinue() {
    if (!_formKey.currentState!.validate()) return;
    context.read<FeedbackFormBloc>().add(
          BugDetailsUpdated(
            title: _titleController.text,
            category: _selectedCategory,
            severity: _selectedSeverity,
            description: _descController.text,
          ),
        );
    Navigator.of(context).push(
      SmoothPageRoute(page: const MediaCollectionScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Report Issue'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const StepProgressHeader(
                        currentStep: 2,
                        title: 'Bug Description',
                        subtitle:
                            'Describe what went wrong and how it impacted the experience.',
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'Severity',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _severities.map((sev) {
                          final selected = _selectedSeverity == sev;
                          return ChoiceChip(
                            label: Text(sev),
                            selected: selected,
                            selectedColor: AppTheme.primarySoft,
                            labelStyle: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: selected
                                  ? AppTheme.primary
                                  : AppTheme.textSecondary,
                            ),
                            side: BorderSide(
                              color: selected
                                  ? AppTheme.primary
                                  : AppTheme.border,
                            ),
                            onSelected: (_) =>
                                setState(() => _selectedSeverity = sev),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'Category',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _categories.map((cat) {
                          final selected = _selectedCategory == cat;
                          return ChoiceChip(
                            label: Text(cat),
                            selected: selected,
                            selectedColor: AppTheme.accentSoft,
                            labelStyle: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: selected
                                  ? AppTheme.accent
                                  : AppTheme.textSecondary,
                            ),
                            side: BorderSide(
                              color: selected
                                  ? AppTheme.accent
                                  : AppTheme.border,
                            ),
                            onSelected: (_) =>
                                setState(() => _selectedCategory = cat),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Issue Title',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _titleController,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          hintText: 'e.g. Checkout button freezes on tap',
                          prefixIcon: Icon(Icons.title_rounded),
                        ),
                        validator: (v) {
                          if (v == null || v.trim().length < 3) {
                            return 'Please enter a short issue title';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'Detailed Description',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _descController,
                        maxLines: 5,
                        decoration: const InputDecoration(
                          hintText:
                              'Steps to reproduce, expected behavior, and actual behavior...',
                          alignLabelWithHint: true,
                        ),
                        validator: (v) {
                          if (v == null || v.trim().length < 10) {
                            return 'Please provide at least 10 characters of detail';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 18),
                      BlocBuilder<FeedbackFormBloc, FeedbackFormState>(
                        builder: (context, state) {
                          final device = state.deviceMetadata;
                          if (device == null) return const SizedBox.shrink();
                          return Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppTheme.surface,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppTheme.border),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: AppTheme.primarySoft,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(
                                    Icons.smartphone_rounded,
                                    color: AppTheme.primary,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Auto-Captured Device Info',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppTheme.textSecondary,
                                        ),
                                      ),
                                      Text(
                                        device.formattedDevice,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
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
                label: 'Continue to Media Attachments',
                icon: Icons.arrow_forward_rounded,
                onPressed: _onContinue,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
