import 'package:equatable/equatable.dart';
import 'package:remoteward_feedback/data/models/media_attachment.dart';

class FeedbackEntry extends Equatable {
  final String id;
  final String deviceOwnerUid;
  final String deviceOwnerName;
  final String deviceOwnerEmail;
  final String reporterName;
  final String reporterEmail;
  final String reporterContact;
  final String bugTitle;
  final String bugCategory;
  final String bugSeverity;
  final String bugDescription;
  final String deviceManufacturer;
  final String deviceModel;
  final String osVersion;
  final String appVersion;
  final DateTime createdAt;
  final List<MediaAttachment> media;

  const FeedbackEntry({
    required this.id,
    required this.deviceOwnerUid,
    required this.deviceOwnerName,
    required this.deviceOwnerEmail,
    required this.reporterName,
    required this.reporterEmail,
    required this.reporterContact,
    required this.bugTitle,
    required this.bugCategory,
    required this.bugSeverity,
    required this.bugDescription,
    required this.deviceManufacturer,
    required this.deviceModel,
    required this.osVersion,
    required this.appVersion,
    required this.createdAt,
    this.media = const [],
  });

  String get formattedOwner => '$deviceOwnerName <$deviceOwnerEmail>';
  String get formattedUserDetails =>
      '$reporterName | $reporterEmail | $reporterContact';
  String get formattedBugIssue => '[$bugSeverity] [$bugCategory] $bugTitle';
  String get formattedUserDevice =>
      '$deviceManufacturer $deviceModel | $osVersion | App v$appVersion';

  String get formattedDescriptionAndMedia {
    if (media.isEmpty) return bugDescription;
    final links = media
        .map((m) => m.mediaStoreUri?.isNotEmpty == true
            ? '${m.fileName} (${m.mediaStoreUri})'
            : '${m.fileName} (${m.localPath})')
        .join('; ');
    return '$bugDescription | Media: $links';
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'device_owner_uid': deviceOwnerUid,
      'device_owner_name': deviceOwnerName,
      'device_owner_email': deviceOwnerEmail,
      'reporter_name': reporterName,
      'reporter_email': reporterEmail,
      'reporter_contact': reporterContact,
      'bug_title': bugTitle,
      'bug_category': bugCategory,
      'bug_severity': bugSeverity,
      'bug_description': bugDescription,
      'device_manufacturer': deviceManufacturer,
      'device_model': deviceModel,
      'os_version': osVersion,
      'app_version': appVersion,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory FeedbackEntry.fromMap(
    Map<String, dynamic> map, {
    List<MediaAttachment> media = const [],
  }) {
    return FeedbackEntry(
      id: map['id'] as String,
      deviceOwnerUid: map['device_owner_uid'] as String,
      deviceOwnerName: map['device_owner_name'] as String,
      deviceOwnerEmail: map['device_owner_email'] as String,
      reporterName: map['reporter_name'] as String,
      reporterEmail: map['reporter_email'] as String,
      reporterContact: map['reporter_contact'] as String,
      bugTitle: map['bug_title'] as String,
      bugCategory: map['bug_category'] as String,
      bugSeverity: map['bug_severity'] as String,
      bugDescription: map['bug_description'] as String,
      deviceManufacturer: map['device_manufacturer'] as String,
      deviceModel: map['device_model'] as String,
      osVersion: map['os_version'] as String,
      appVersion: map['app_version'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      media: media,
    );
  }

  @override
  List<Object?> get props => [
        id,
        deviceOwnerUid,
        deviceOwnerName,
        deviceOwnerEmail,
        reporterName,
        reporterEmail,
        reporterContact,
        bugTitle,
        bugCategory,
        bugSeverity,
        bugDescription,
        deviceManufacturer,
        deviceModel,
        osVersion,
        appVersion,
        createdAt,
        media,
      ];
}
