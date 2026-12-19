import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remoteward_feedback/data/models/device_metadata.dart';
import 'package:remoteward_feedback/data/models/feedback_entry.dart';
import 'package:remoteward_feedback/data/models/media_attachment.dart';
import 'package:remoteward_feedback/data/services/database_service.dart';
import 'package:remoteward_feedback/data/services/device_info_service.dart';
import 'package:remoteward_feedback/data/services/media_store_service.dart';
import 'package:remoteward_feedback/presentation/blocs/feedback_form/feedback_form_event.dart';
import 'package:remoteward_feedback/presentation/blocs/feedback_form/feedback_form_state.dart';
import 'package:uuid/uuid.dart';

class FeedbackFormBloc extends Bloc<FeedbackFormEvent, FeedbackFormState> {
  final DatabaseService _databaseService;
  final DeviceInfoService _deviceInfoService;
  final MediaStoreService _mediaStoreService;
  final Uuid _uuid = const Uuid();

  FeedbackFormBloc({
    required DatabaseService databaseService,
    required DeviceInfoService deviceInfoService,
    required MediaStoreService mediaStoreService,
  })  : _databaseService = databaseService,
        _deviceInfoService = deviceInfoService,
        _mediaStoreService = mediaStoreService,
        super(const FeedbackFormState()) {
    on<FeedbackFormInitialized>(_onInitialized);
    on<UserDetailsUpdated>(_onUserDetailsUpdated);
    on<BugDetailsUpdated>(_onBugDetailsUpdated);
    on<MediaAttachmentAdded>(_onMediaAttachmentAdded);
    on<MediaAttachmentRemoved>(_onMediaAttachmentRemoved);
    on<FeedbackSubmitted>(_onSubmitted);
    on<FeedbackFormReset>(_onReset);
  }

  Future<void> _onInitialized(
    FeedbackFormInitialized event,
    Emitter<FeedbackFormState> emit,
  ) async {
    try {
      final metadata = await _deviceInfoService.getDeviceMetadata();
      emit(state.copyWith(deviceMetadata: metadata));
    } catch (_) {
      emit(
        state.copyWith(
          deviceMetadata: const DeviceMetadata(
            manufacturer: 'Unknown',
            model: 'Device',
            osVersion: 'Unknown OS',
            appVersion: '1.0.0',
          ),
        ),
      );
    }
  }

  void _onUserDetailsUpdated(
    UserDetailsUpdated event,
    Emitter<FeedbackFormState> emit,
  ) {
    emit(state.copyWith(
      reporterName: event.name.trim(),
      reporterEmail: event.email.trim(),
      reporterContact: event.contact.trim(),
      clearError: true,
    ));
  }

  void _onBugDetailsUpdated(
    BugDetailsUpdated event,
    Emitter<FeedbackFormState> emit,
  ) {
    emit(state.copyWith(
      bugTitle: event.title.trim(),
      bugCategory: event.category,
      bugSeverity: event.severity,
      bugDescription: event.description.trim(),
      clearError: true,
    ));
  }

  void _onMediaAttachmentAdded(
    MediaAttachmentAdded event,
    Emitter<FeedbackFormState> emit,
  ) {
    final attachment = MediaAttachment(
      id: _uuid.v4(),
      feedbackId: '',
      fileName: event.fileName,
      mediaType: event.mediaType,
      localPath: event.sourcePath,
      sizeBytes: event.sizeBytes,
      createdAt: DateTime.now(),
    );
    emit(state.copyWith(
      attachments: [...state.attachments, attachment],
      clearError: true,
    ));
  }

  void _onMediaAttachmentRemoved(
    MediaAttachmentRemoved event,
    Emitter<FeedbackFormState> emit,
  ) {
    emit(state.copyWith(
      attachments: state.attachments.where((a) => a.id != event.id).toList(),
      clearError: true,
    ));
  }

  Future<void> _onSubmitted(
    FeedbackSubmitted event,
    Emitter<FeedbackFormState> emit,
  ) async {
    emit(state.copyWith(status: FeedbackFormStatus.submitting, clearError: true));
    try {
      final feedbackId = _uuid.v4();
      final device = state.deviceMetadata ??
          await _deviceInfoService.getDeviceMetadata();

      final persistedMedia = <MediaAttachment>[];
      for (final item in state.attachments) {
        final mimeType = item.mediaType == MediaType.video
            ? 'video/mp4'
            : 'image/jpeg';
        final uniqueName = '${feedbackId.substring(0, 8)}_${item.fileName}';
        final saved = await _mediaStoreService.saveFileToDownloads(
          sourcePath: item.localPath,
          fileName: uniqueName,
          mimeType: mimeType,
          subFolder: 'Media',
        );
        persistedMedia.add(
          item.copyWith(
            feedbackId: feedbackId,
            localPath: saved.displayPath,
            mediaStoreUri: saved.uri,
          ),
        );
      }

      final entry = FeedbackEntry(
        id: feedbackId,
        deviceOwnerUid: event.owner.uid,
        deviceOwnerName: event.owner.displayName,
        deviceOwnerEmail: event.owner.email,
        reporterName: state.reporterName,
        reporterEmail: state.reporterEmail,
        reporterContact: state.reporterContact,
        bugTitle: state.bugTitle,
        bugCategory: state.bugCategory,
        bugSeverity: state.bugSeverity,
        bugDescription: state.bugDescription,
        deviceManufacturer: device.manufacturer,
        deviceModel: device.model,
        osVersion: device.osVersion,
        appVersion: device.appVersion,
        createdAt: DateTime.now(),
        media: persistedMedia,
      );

      await _databaseService.insertFeedback(entry);

      emit(state.copyWith(
        status: FeedbackFormStatus.submitted,
        submittedEntry: entry,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: FeedbackFormStatus.error,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      ));
    }
  }

  void _onReset(
    FeedbackFormReset event,
    Emitter<FeedbackFormState> emit,
  ) {
    emit(FeedbackFormState(
      deviceMetadata: state.deviceMetadata,
      status: FeedbackFormStatus.editing,
    ));
  }
}
