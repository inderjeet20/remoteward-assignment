import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:remoteward_feedback/data/models/device_metadata.dart';

/// Automatically captures hardware and OS metadata for the `User Device` column.
class DeviceInfoService {
  final DeviceInfoPlugin _deviceInfo;

  DeviceInfoService({DeviceInfoPlugin? deviceInfo})
      : _deviceInfo = deviceInfo ?? DeviceInfoPlugin();

  Future<DeviceMetadata> getDeviceMetadata() async {
    final packageInfo = await PackageInfo.fromPlatform();
    final appVersion = '${packageInfo.version}+${packageInfo.buildNumber}';

    if (Platform.isAndroid) {
      final android = await _deviceInfo.androidInfo;
      return DeviceMetadata(
        manufacturer: _capitalize(android.manufacturer),
        model: android.model,
        osVersion: 'Android ${android.version.release} (API ${android.version.sdkInt})',
        appVersion: appVersion,
      );
    }

    if (Platform.isIOS) {
      final ios = await _deviceInfo.iosInfo;
      return DeviceMetadata(
        manufacturer: 'Apple',
        model: ios.utsname.machine,
        osVersion: 'iOS ${ios.systemVersion}',
        appVersion: appVersion,
      );
    }

    return DeviceMetadata(
      manufacturer: Platform.operatingSystem,
      model: 'Desktop/Emulator',
      osVersion: Platform.operatingSystemVersion,
      appVersion: appVersion,
    );
  }

  String _capitalize(String value) {
    if (value.isEmpty) return value;
    return value[0].toUpperCase() + value.substring(1);
  }
}
