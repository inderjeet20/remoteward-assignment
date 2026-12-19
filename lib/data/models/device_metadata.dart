import 'package:equatable/equatable.dart';

class DeviceMetadata extends Equatable {
  final String manufacturer;
  final String model;
  final String osVersion;
  final String appVersion;

  const DeviceMetadata({
    required this.manufacturer,
    required this.model,
    required this.osVersion,
    required this.appVersion,
  });

  String get formattedDevice =>
      '$manufacturer $model | $osVersion | App v$appVersion';

  @override
  List<Object?> get props => [manufacturer, model, osVersion, appVersion];
}
