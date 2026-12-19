import 'package:local_auth/local_auth.dart';

/// Guards sensitive operations (like CSV export) with device biometrics
/// or device credential fallback (PIN / pattern / password).
class BiometricService {
  final LocalAuthentication _localAuth;

  BiometricService({LocalAuthentication? localAuth})
      : _localAuth = localAuth ?? LocalAuthentication();

  Future<bool> authenticateOwner({
    String reason = 'Authenticate to export collected user feedback CSV',
  }) async {
    final isSupported = await _localAuth.isDeviceSupported();
    final canCheckBiometrics = await _localAuth.canCheckBiometrics;

    if (!isSupported && !canCheckBiometrics) {
      throw Exception(
        'No biometric or device lock security is configured on this device.',
      );
    }

    return _localAuth.authenticate(
      localizedReason: reason,
      options: const AuthenticationOptions(
        biometricOnly: false,
        stickyAuth: true,
        useErrorDialogs: true,
      ),
    );
  }
}
