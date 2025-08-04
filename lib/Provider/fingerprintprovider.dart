import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FingerprintProvider with ChangeNotifier {
  final LocalAuthentication auth = LocalAuthentication();
  bool _isAuthenticated = false;
  bool _isFingerprintSupported = false;
  bool _isFingerprintEnabled = false;

  bool get isAuthenticated => _isAuthenticated;
  bool get isFingerprintSupported => _isFingerprintSupported;
  bool get isFingerprintEnabled => _isFingerprintEnabled;

  FingerprintProvider() {
    _checkBiometrics();
  }

  Future<void> _checkBiometrics() async {
    try {
      final availableBiometrics = await auth.getAvailableBiometrics();
      print('Available biometrics: $availableBiometrics');

      _isFingerprintSupported =
          availableBiometrics.contains(BiometricType.fingerprint) ||
              availableBiometrics.contains(BiometricType.weak) ||
              availableBiometrics.contains(BiometricType.strong);

      final prefs = await SharedPreferences.getInstance();
      _isFingerprintEnabled = prefs.getBool('fingerprintEnabled') ?? false;

      print('Fingerprint supported: $_isFingerprintSupported');
      notifyListeners();
    } catch (e) {
      print('Error checking biometrics: $e');
    }
  }

  Future<void> authenticate() async {
    try {
      print('Attempting to authenticate...');
      _isAuthenticated = await auth.authenticate(
        localizedReason: 'Scan your fingerprint to authenticate',
        options: const AuthenticationOptions(
          biometricOnly: true,
          useErrorDialogs: true,
          stickyAuth: true,
        ),
      );
      print('Authentication success: $_isAuthenticated');
      notifyListeners();
    } catch (e) {
      print('Authentication error: $e');
    }
  }

  void resetAuthentication() {
    try {
      _isAuthenticated = false;
      notifyListeners();
      print('Authentication reset successfully');
    } catch (e) {
      print('Error resetting authentication: $e');
    }
  }

  Future<void> setFingerprintEnabled(bool value) async {
    if (value) {
      if (isFingerprintSupported) {
        print('Attempting to authenticate...');
        await authenticate();
      } else {
        print('Fingerprint not supported');
      }
    } else {
      print('Disabling fingerprint authentication');
      resetAuthentication();
    }
    _isFingerprintEnabled = value;
    print('Fingerprint enabled state updated: $_isFingerprintEnabled');
    notifyListeners();
  }
}
