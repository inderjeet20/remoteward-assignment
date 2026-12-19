import 'package:equatable/equatable.dart';

class DeviceOwner extends Equatable {
  final String uid;
  final String displayName;
  final String email;
  final String? photoUrl;

  const DeviceOwner({
    required this.uid,
    required this.displayName,
    required this.email,
    this.photoUrl,
  });

  String get formattedOwner => '$displayName <$email>';

  @override
  List<Object?> get props => [uid, displayName, email, photoUrl];
}
