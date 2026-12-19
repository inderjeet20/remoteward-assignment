import 'package:equatable/equatable.dart';
import 'package:remoteward_feedback/data/models/device_owner.dart';
import 'package:remoteward_feedback/data/models/media_attachment.dart';

abstract class FeedbackFormEvent extends Equatable {
  const FeedbackFormEvent();

  @override
  List<Object?> get props => [];
}

class FeedbackFormInitialized extends FeedbackFormEvent {
  const FeedbackFormInitialized();
}

class UserDetailsUpdated extends FeedbackFormEvent {
  final String name;
  final String email;
  final String contact;

  const UserDetailsUpdated({
    required this.name,
    required this.email,
    required this.contact,
  });

  @override
  List<Object?> get props => [name, email, contact];
}

class BugDetailsUpdated extends FeedbackFormEvent {
  final String title;
  final String category;
  final String severity;
  final String description;

  const BugDetailsUpdated({
    required this.title,
    required this.category,
    required this.severity,
    required this.description,
  });

  @override
  List<Object?> get props => [title, category, severity, description];
}

class MediaAttachmentAdded extends FeedbackFormEvent {
  final String sourcePath;
  final String fileName;
  final MediaType mediaType;
  final int sizeBytes;

  const MediaAttachmentAdded({
    required this.sourcePath,
    required this.fileName,
    required this.mediaType,
    required this.sizeBytes,
  });

  @override
  List<Object?> get props => [sourcePath, fileName, mediaType, sizeBytes];
}

class MediaAttachmentRemoved extends FeedbackFormEvent {
  final String id;

  const MediaAttachmentRemoved(this.id);

  @override
  List<Object?> get props => [id];
}

class FeedbackSubmitted extends FeedbackFormEvent {
  final DeviceOwner owner;

  const FeedbackSubmitted(this.owner);

  @override
  List<Object?> get props => [owner];
}

class FeedbackFormReset extends FeedbackFormEvent {
  const FeedbackFormReset();
}
