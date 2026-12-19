import 'package:equatable/equatable.dart';

enum MediaType { image, video }

class MediaAttachment extends Equatable {
  final String id;
  final String feedbackId;
  final String fileName;
  final MediaType mediaType;
  final String localPath;
  final String? mediaStoreUri;
  final int sizeBytes;
  final DateTime createdAt;

  const MediaAttachment({
    required this.id,
    required this.feedbackId,
    required this.fileName,
    required this.mediaType,
    required this.localPath,
    this.mediaStoreUri,
    required this.sizeBytes,
    required this.createdAt,
  });

  MediaAttachment copyWith({
    String? feedbackId,
    String? localPath,
    String? mediaStoreUri,
  }) {
    return MediaAttachment(
      id: id,
      feedbackId: feedbackId ?? this.feedbackId,
      fileName: fileName,
      mediaType: mediaType,
      localPath: localPath ?? this.localPath,
      mediaStoreUri: mediaStoreUri ?? this.mediaStoreUri,
      sizeBytes: sizeBytes,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'feedback_id': feedbackId,
      'file_name': fileName,
      'media_type': mediaType.name,
      'local_path': localPath,
      'mediastore_uri': mediaStoreUri,
      'size_bytes': sizeBytes,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory MediaAttachment.fromMap(Map<String, dynamic> map) {
    return MediaAttachment(
      id: map['id'] as String,
      feedbackId: map['feedback_id'] as String,
      fileName: map['file_name'] as String,
      mediaType: (map['media_type'] as String) == 'video'
          ? MediaType.video
          : MediaType.image,
      localPath: map['local_path'] as String,
      mediaStoreUri: map['mediastore_uri'] as String?,
      sizeBytes: map['size_bytes'] as int,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  String get formattedSize {
    if (sizeBytes < 1024) return '$sizeBytes B';
    if (sizeBytes < 1024 * 1024) {
      return '${(sizeBytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(sizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  @override
  List<Object?> get props => [
        id,
        feedbackId,
        fileName,
        mediaType,
        localPath,
        mediaStoreUri,
        sizeBytes,
        createdAt,
      ];
}
