import 'package:equatable/equatable.dart';
import 'package:remoteward_feedback/data/models/feedback_entry.dart';
import 'package:remoteward_feedback/data/services/csv_export_service.dart';

enum ExportStatus { idle, authenticating, exporting, success, error }

class ExportState extends Equatable {
  final int totalEntries;
  final List<FeedbackEntry> entries;
  final ExportStatus status;
  final CsvExportResult? lastResult;
  final String? errorMessage;

  const ExportState({
    this.totalEntries = 0,
    this.entries = const [],
    this.status = ExportStatus.idle,
    this.lastResult,
    this.errorMessage,
  });

  ExportState copyWith({
    int? totalEntries,
    List<FeedbackEntry>? entries,
    ExportStatus? status,
    CsvExportResult? lastResult,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ExportState(
      totalEntries: totalEntries ?? this.totalEntries,
      entries: entries ?? this.entries,
      status: status ?? this.status,
      lastResult: lastResult ?? this.lastResult,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        totalEntries,
        entries,
        status,
        lastResult,
        errorMessage,
      ];
}
