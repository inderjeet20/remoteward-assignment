import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remoteward_feedback/data/services/biometric_service.dart';
import 'package:remoteward_feedback/data/services/csv_export_service.dart';
import 'package:remoteward_feedback/data/services/database_service.dart';
import 'package:remoteward_feedback/presentation/blocs/export/export_event.dart';
import 'package:remoteward_feedback/presentation/blocs/export/export_state.dart';

class ExportBloc extends Bloc<ExportEvent, ExportState> {
  final BiometricService _biometricService;
  final CsvExportService _csvExportService;
  final DatabaseService _databaseService;

  ExportBloc({
    required BiometricService biometricService,
    required CsvExportService csvExportService,
    required DatabaseService databaseService,
  })  : _biometricService = biometricService,
        _csvExportService = csvExportService,
        _databaseService = databaseService,
        super(const ExportState()) {
    on<ExportSummaryRequested>(_onSummaryRequested);
    on<ExportCsvRequested>(_onExportCsvRequested);
  }

  Future<void> _onSummaryRequested(
    ExportSummaryRequested event,
    Emitter<ExportState> emit,
  ) async {
    try {
      final entries = await _databaseService.getAllFeedback(
        ownerUid: event.ownerUid,
      );
      emit(state.copyWith(
        totalEntries: entries.length,
        entries: entries,
        status: ExportStatus.idle,
        clearError: true,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: ExportStatus.error,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      ));
    }
  }

  Future<void> _onExportCsvRequested(
    ExportCsvRequested event,
    Emitter<ExportState> emit,
  ) async {
    emit(state.copyWith(status: ExportStatus.authenticating, clearError: true));
    try {
      final authenticated = await _biometricService.authenticateOwner();
      if (!authenticated) {
        emit(state.copyWith(
          status: ExportStatus.error,
          errorMessage: 'Biometric authentication cancelled or failed.',
        ));
        return;
      }

      emit(state.copyWith(status: ExportStatus.exporting));
      final result = await _csvExportService.exportAllFeedback(
        ownerUid: event.ownerUid,
      );

      emit(state.copyWith(
        status: ExportStatus.success,
        lastResult: result,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: ExportStatus.error,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      ));
    }
  }
}
