import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

/// Uses Android's system biometric/device-credential prompt.
/// Biometric templates never leave Android and are never sent to the API.
class NexusBiometricService {
  NexusBiometricService({LocalAuthentication? auth, FlutterSecureStorage? storage})
      : _auth = auth ?? LocalAuthentication(),
        _storage = storage ?? const FlutterSecureStorage();

  final LocalAuthentication _auth;
  final FlutterSecureStorage _storage;
  static const _enabledKey = 'nexus_biometric_unlock_enabled';

  Future<bool> get isEnabled async =>
      (await _storage.read(key: _enabledKey)) == 'true';

  Future<bool> get isDeviceSupported async {
    try {
      return await _auth.isDeviceSupported();
    } on PlatformException {
      return false;
    }
  }

  Future<bool> authenticate() async {
    try {
      final supported = await _auth.isDeviceSupported();
      if (!supported) return false;
      return await _auth.authenticate(
        localizedReason: 'Unlock your AI NEXUS 10K account',
        options: const AuthenticationOptions(
          biometricOnly: false,
          stickyAuth: true,
        ),
      );
    } on PlatformException {
      return false;
    }
  }

  Future<bool> enable() async {
    if (!await isDeviceSupported) return false;
    final passed = await authenticate();
    if (passed) await _storage.write(key: _enabledKey, value: 'true');
    return passed;
  }

  Future<bool> disable() async {
    final passed = await authenticate();
    if (passed) await _storage.delete(key: _enabledKey);
    return passed;
  }
}
