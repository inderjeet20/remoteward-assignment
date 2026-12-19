import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:remoteward_feedback/core/di/service_locator.dart';
import 'package:remoteward_feedback/data/models/device_owner.dart';
import 'package:remoteward_feedback/data/models/media_attachment.dart';
import 'package:remoteward_feedback/data/services/auth_service.dart';
import 'package:remoteward_feedback/data/services/biometric_service.dart';
import 'package:remoteward_feedback/firebase_options.dart';
import 'package:remoteward_feedback/main.dart';
import 'package:remoteward_feedback/presentation/blocs/feedback_form/feedback_form_bloc.dart';
import 'package:remoteward_feedback/presentation/blocs/feedback_form/feedback_form_event.dart';

class _DemoAuthService extends AuthService {
  DeviceOwner? _owner;

  @override
  DeviceOwner? get currentOwner => _owner;

  @override
  Future<DeviceOwner> signInWithGoogle() async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    _owner = const DeviceOwner(
      uid: 'demo-owner-uid',
      displayName: 'Inderjeet Singh',
      email: 'inderjeet20057@gmail.com',
    );
    return _owner!;
  }

  @override
  Future<void> signOut() async {
    _owner = null;
  }
}

class _DemoBiometricService extends BiometricService {
  @override
  Future<bool> authenticateOwner({
    String reason = 'Authenticate to export collected user feedback CSV',
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    return true;
  }
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Full 5-screen walkthrough and CSV export demo', (tester) async {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    getIt.allowReassignment = true;
    await setupServiceLocator();
    getIt.registerLazySingleton<AuthService>(() => _DemoAuthService());
    getIt.registerLazySingleton<BiometricService>(() => _DemoBiometricService());

    await tester.pumpWidget(const RemoteWardFeedbackApp());
    await tester.pumpAndSettle(const Duration(milliseconds: 800));
    await binding.convertFlutterSurfaceToImage();
    await tester.pumpAndSettle();

    // Screen 1: Google Login
    await binding.takeScreenshot('01_google_login');
    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle(const Duration(seconds: 1));

    // Screen 2: User Details
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Aarav Sharma');
    await tester.enterText(fields.at(1), 'aarav.sharma@example.com');
    await tester.enterText(fields.at(2), '+91 98765 43210');
    await tester.pumpAndSettle(const Duration(milliseconds: 500));
    await binding.takeScreenshot('02_user_details');

    await tester.tap(find.text('Continue to Bug Description'));
    await tester.pumpAndSettle(const Duration(milliseconds: 600));

    // Screen 3: Bug Description
    await tester.tap(find.text('High'));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    await tester.tap(find.text('Crash'));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));

    final bugFields = find.byType(TextFormField);
    await tester.enterText(bugFields.at(0), 'Checkout button freezes on tap');
    await tester.enterText(
      bugFields.at(1),
      'Tapping Pay Now on Android 14 causes the payment sheet to hang for 10 seconds before crashing.',
    );
    await tester.pumpAndSettle(const Duration(milliseconds: 500));
    await binding.takeScreenshot('03_bug_description');

    await tester.tap(find.text('Continue to Media Attachments'));
    await tester.pumpAndSettle(const Duration(milliseconds: 600));

    // Screen 4: Media Collection — attach a sample PNG file to show preview + MediaStore save
    final tempFile = File('${Directory.systemTemp.path}/bug_screenshot.png');
    // Minimal 1x1 transparent PNG bytes
    await tempFile.writeAsBytes(const [
      0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D,
      0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
      0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00,
      0x0A, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
      0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49,
      0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
    ]);
    final context = tester.element(find.text('Media Collection'));
    context.read<FeedbackFormBloc>().add(
          MediaAttachmentAdded(
            sourcePath: tempFile.path,
            fileName: 'bug_screenshot.png',
            mediaType: MediaType.image,
            sizeBytes: await tempFile.length(),
          ),
        );
    await tester.pumpAndSettle(const Duration(milliseconds: 500));
    await binding.takeScreenshot('04_media_collection');

    await tester.tap(find.text('Submit Feedback'));
    await tester.pumpAndSettle(const Duration(seconds: 1));

    // Screen 5: Thank You Screen
    await binding.takeScreenshot('05_thank_you');
    await tester.tap(find.text('Submit Another Feedback Now'));
    await tester.pumpAndSettle(const Duration(milliseconds: 700));

    // Open History & Biometric Export sheet
    await tester.tap(find.textContaining('Export ('));
    await tester.pumpAndSettle(const Duration(milliseconds: 700));
    await binding.takeScreenshot('06_history_export');

    await tester.tap(find.text('Export CSV (Biometric Lock)'));
    await tester.pumpAndSettle(const Duration(seconds: 2));
  });
}
