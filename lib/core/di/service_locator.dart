import 'package:get_it/get_it.dart';
import 'package:remoteward_feedback/data/services/auth_service.dart';
import 'package:remoteward_feedback/data/services/biometric_service.dart';
import 'package:remoteward_feedback/data/services/csv_export_service.dart';
import 'package:remoteward_feedback/data/services/database_service.dart';
import 'package:remoteward_feedback/data/services/device_info_service.dart';
import 'package:remoteward_feedback/data/services/media_store_service.dart';
import 'package:remoteward_feedback/presentation/blocs/auth/auth_bloc.dart';
import 'package:remoteward_feedback/presentation/blocs/export/export_bloc.dart';
import 'package:remoteward_feedback/presentation/blocs/feedback_form/feedback_form_bloc.dart';

final GetIt getIt = GetIt.instance;

/// Configures Dependency Injection for all services and BLoCs.
Future<void> setupServiceLocator() async {
  if (!getIt.isRegistered<DatabaseService>()) {
    getIt.registerLazySingleton<DatabaseService>(() => DatabaseService());
  }
  if (!getIt.isRegistered<AuthService>()) {
    getIt.registerLazySingleton<AuthService>(() => AuthService());
  }
  if (!getIt.isRegistered<BiometricService>()) {
    getIt.registerLazySingleton<BiometricService>(() => BiometricService());
  }
  if (!getIt.isRegistered<DeviceInfoService>()) {
    getIt.registerLazySingleton<DeviceInfoService>(() => DeviceInfoService());
  }
  if (!getIt.isRegistered<MediaStoreService>()) {
    getIt.registerLazySingleton<MediaStoreService>(() => MediaStoreService());
  }
  if (!getIt.isRegistered<CsvExportService>()) {
    getIt.registerLazySingleton<CsvExportService>(
      () => CsvExportService(
        databaseService: getIt<DatabaseService>(),
        mediaStoreService: getIt<MediaStoreService>(),
      ),
    );
  }

  // BLoCs
  if (!getIt.isRegistered<AuthBloc>()) {
    getIt.registerFactory<AuthBloc>(
      () => AuthBloc(authService: getIt<AuthService>()),
    );
  }
  if (!getIt.isRegistered<FeedbackFormBloc>()) {
    getIt.registerFactory<FeedbackFormBloc>(
      () => FeedbackFormBloc(
        databaseService: getIt<DatabaseService>(),
        deviceInfoService: getIt<DeviceInfoService>(),
        mediaStoreService: getIt<MediaStoreService>(),
      ),
    );
  }
  if (!getIt.isRegistered<ExportBloc>()) {
    getIt.registerFactory<ExportBloc>(
      () => ExportBloc(
        biometricService: getIt<BiometricService>(),
        csvExportService: getIt<CsvExportService>(),
        databaseService: getIt<DatabaseService>(),
      ),
    );
  }
}
