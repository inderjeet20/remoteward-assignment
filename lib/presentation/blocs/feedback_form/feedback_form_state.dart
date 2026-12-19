import 'package:equatable/equatable.dart';
import 'package:remoteward_feedback/data/models/device_metadata.dart';
import 'package:remoteward_feedback/data/models/feedback_entry.dart';
import 'package:remoteward_feedback/data/models/media_attachment.dart';

enum FeedbackFormStatus { editing, submitting, submitted, error }

class FeedbackFormState extends Equatable {
  final String reporterName;
  final String reporterEmail;
  final String reporterContact;
  final String bugTitle;
  final String bugCategory;
  final String bugSeverity;
  final String bugDescription;
  final DeviceMetadata? deviceMetadata;
  final List<MediaAttachment> attachments;
  final FeedbackFormStatus status;
  final FeedbackEntry? submittedEntry;
  final String? errorMessage;

  const FeedbackFormState({
    this.reporterName = '',
    this.reporterEmail = '',
    this.reporterContact = '',
    this.bugTitle = '',
    this.bugCategory = 'UI/UX',
    this.bugSeverity = 'Medium',
    this.bugDescription = '',
    this.deviceMetadata,
    this.attachments = const [],
    this.status = FeedbackFormStatus.editing,
    this.submittedEntry,
    this.errorMessage,
  });

  FeedbackFormState copyWith({
    String? reporterName,
    String? reporterEmail,
    String? reporterContact,
    String? bugTitle,
    String? bugCategory,
    String? bugSeverity,
    String? bugDescription,
    DeviceMetadata? deviceMetadata,
    List<MediaAttachment>? attachments,
    FeedbackFormStatus? status,
    FeedbackEntry? submittedEntry,
    String? errorMessage,
    bool clearError = false,
  }) {
    return FeedbackFormState(
      reporterName: reporterName ?? this.reporterName,
      reporterEmail: reporterEmail ?? this.reporterEmail,
      reporterContact: reporterContact ?? this.reporterContact,
      bugTitle: bugTitle ?? this.bugTitle,
      bugCategory: bugCategory ?? this.bugCategory,
      bugSeverity: bugSeverity ?? this.bugSeverity,
      bugDescription: bugDescription ?? this.bugDescription,
      deviceMetadata: deviceMetadata ?? this.deviceMetadata,
      attachments: attachments ?? this.attachments,
      status: status ?? this.status,
      submittedEntry: submittedEntry ?? this.submittedEntry,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        reporterName,
        reporterEmail,
        reporterContact,
        bugTitle,
        bugCategory,
        bugSeverity,
        bugDescription,
        deviceMetadata,
        attachments,
        status,
        submittedEntry,
        errorMessage,
      ];
}
