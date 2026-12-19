import 'dart:io';

import 'package:integration_test/integration_test_driver_extended.dart';

Future<void> main() async {
  await integrationDriver(
    onScreenshot: (String screenshotName, List<int> screenshotBytes, [Map<String, Object?>? args]) async {
      final dir = Directory('docs/screenshots');
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }
      final file = File('docs/screenshots/$screenshotName.png');
      await file.writeAsBytes(screenshotBytes);
      return true;
    },
  );
}
