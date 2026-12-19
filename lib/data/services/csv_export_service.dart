import 'dart:io';

import 'package:csv/csv.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:remoteward_feedback/core/utils/csv_sanitizer.dart';
import 'package:remoteward_feedback/data/models/feedback_entry.dart';
import 'package:remoteward_feedback/data/services/database_service.dart';
import 'package:remoteward_feedback/data/services/media_store_service.dart';

class CsvExportResult {
  final int recordCount;
  final String fileName;
  final String displayPath;
  final String uri;

  const CsvExportResult({
    required this.recordCount,
    required this.fileName,
    required this.displayPath,
    required this.uri,
  });
}

/// Generates an RFC 4180 CSV with formula-injection sanitization and saves it
/// into Android Scoped Storage (`Downloads/RemoteWardFeedback/Exports/`).
class CsvExportService {
  final DatabaseService _databaseService;
  final MediaStoreService _mediaStoreService;

  CsvExportService({
    required DatabaseService databaseService,
    required MediaStoreService mediaStoreService,
  })  : _databaseService = databaseService,
        _mediaStoreService = mediaStoreService;

  Future<CsvExportResult> exportAllFeedback({required String ownerUid}) async {
    final entries = await _databaseService.getAllFeedback(ownerUid: ownerUid);
    if (entries.isEmpty) {
      throw Exception('No feedback entries found to export.');
    }

    final csvString = buildCsvContent(entries);
    final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final fileName = 'remoteward_feedback_$timestamp.csv';

    final tempDir = await getTemporaryDirectory();
    final tempFile = File(p.join(tempDir.path, fileName));
    await tempFile.writeAsString(csvString);

    final saved = await _mediaStoreService.saveFileToDownloads(
      sourcePath: tempFile.path,
      fileName: fileName,
      mimeType: 'text/csv',
      subFolder: 'Exports',
    );

    if (await tempFile.exists()) {
      await tempFile.delete();
    }

    return CsvExportResult(
      recordCount: entries.length,
      fileName: fileName,
      displayPath: saved.displayPath,
      uri: saved.uri,
    );
  }

  /// Exposed for unit testing CSV formatting and formula-injection sanitization.
  String buildCsvContent(List<FeedbackEntry> entries) {
    final rows = <List<String>>[
      [
        'Device Owner',
        'User Details',
        'Bug/Issue',
        'User Device',
        'Description and Media Links',
      ],
      ...entries.map((e) => [
            CsvSanitizer.sanitize(e.formattedOwner),
            CsvSanitizer.sanitize(e.formattedUserDetails),
            CsvSanitizer.sanitize(e.formattedBugIssue),
            CsvSanitizer.sanitize(e.formattedUserDevice),
            CsvSanitizer.sanitize(e.formattedDescriptionAndMedia),
          ]),
    ];

    return const ListToCsvConverter().convert(rows);
  }
}
