import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remoteward_feedback/core/utils/csv_sanitizer.dart';
import 'package:remoteward_feedback/data/models/feedback_entry.dart';
import 'package:remoteward_feedback/data/models/media_attachment.dart';
import 'package:remoteward_feedback/data/services/biometric_service.dart';
import 'package:remoteward_feedback/data/services/csv_export_service.dart';
import 'package:remoteward_feedback/data/services/database_service.dart';
import 'package:remoteward_feedback/data/services/media_store_service.dart';
import 'package:remoteward_feedback/presentation/blocs/export/export_bloc.dart';
import 'package:remoteward_feedback/presentation/blocs/export/export_event.dart';
import 'package:remoteward_feedback/presentation/blocs/export/export_state.dart';

class MockDatabaseService extends Mock implements DatabaseService {}
class MockMediaStoreService extends Mock implements MediaStoreService {}
class MockBiometricService extends Mock implements BiometricService {}
class MockCsvExportService extends Mock implements CsvExportService {}

void main() {
  group('CsvSanitizer', () {
    test('prefixes formula-injection characters with single quote', () {
      expect(CsvSanitizer.sanitize('=CMD()'), "'=CMD()");
      expect(CsvSanitizer.sanitize('+123'), "'+123");
      expect(CsvSanitizer.sanitize('-123'), "'-123");
      expect(CsvSanitizer.sanitize('@SUM(A1)'), "'@SUM(A1)");
      expect(CsvSanitizer.sanitize('Normal text'), 'Normal text');
    });
  });

  group('CsvExportService.buildCsvContent', () {
    test('produces exact 5-column header and formatted rows', () {
      final db = MockDatabaseService();
      final ms = MockMediaStoreService();
      final service = CsvExportService(databaseService: db, mediaStoreService: ms);

      final entry = FeedbackEntry(
        id: 'fb-1',
        deviceOwnerUid: 'uid-1',
        deviceOwnerName: 'Inderjeet Singh',
        deviceOwnerEmail: 'inderj.singh05@gmail.com',
        reporterName: 'Aarav',
        reporterEmail: 'aarav@example.com',
        reporterContact: '+91 9876543210',
        bugTitle: 'Login crash',
        bugCategory: 'Crash',
        bugSeverity: 'High',
        bugDescription: '=HYPERLINK("bad")',
        deviceManufacturer: 'Google',
        deviceModel: 'Pixel 8',
        osVersion: 'Android 14 (API 34)',
        appVersion: '1.0.0+1',
        createdAt: DateTime(2026, 12, 15, 10, 0),
        media: [
          MediaAttachment(
            id: 'm-1',
            feedbackId: 'fb-1',
            fileName: 'shot.png',
            mediaType: MediaType.image,
            localPath: 'Downloads/RemoteWardFeedback/Media/shot.png',
            mediaStoreUri: 'content://media/external/downloads/101',
            sizeBytes: 2048,
            createdAt: DateTime(2026, 12, 15, 10, 0),
          ),
        ],
      );

      final csv = service.buildCsvContent([entry]);
      final lines = csv.split('\r\n');
      expect(
        lines.first,
        'Device Owner,User Details,Bug/Issue,User Device,Description and Media Links',
      );
      expect(lines[1], contains('Inderjeet Singh <inderj.singh05@gmail.com>'));
      expect(lines[1], contains('Aarav | aarav@example.com | +91 9876543210'));
      expect(lines[1], contains('[High] [Crash] Login crash'));
      expect(lines[1], contains('Google Pixel 8 | Android 14 (API 34) | App v1.0.0+1'));
      expect(lines[1], contains("'=HYPERLINK"));
      expect(lines[1], contains('content://media/external/downloads/101'));
    });
  });

  group('ExportBloc', () {
    late MockBiometricService biometricService;
    late MockCsvExportService csvExportService;
    late MockDatabaseService databaseService;

    setUp(() {
      biometricService = MockBiometricService();
      csvExportService = MockCsvExportService();
      databaseService = MockDatabaseService();
    });

    blocTest<ExportBloc, ExportState>(
      'blocks CSV export when biometric authentication fails',
      build: () {
        when(() => biometricService.authenticateOwner())
            .thenAnswer((_) async => false);
        return ExportBloc(
          biometricService: biometricService,
          csvExportService: csvExportService,
          databaseService: databaseService,
        );
      },
      act: (bloc) => bloc.add(const ExportCsvRequested('uid-1')),
      expect: () => [
        const ExportState(status: ExportStatus.authenticating),
        const ExportState(
          status: ExportStatus.error,
          errorMessage: 'Biometric authentication cancelled or failed.',
        ),
      ],
      verify: (_) {
        verifyNever(() => csvExportService.exportAllFeedback(ownerUid: any(named: 'ownerUid')));
      },
    );
  });
}
