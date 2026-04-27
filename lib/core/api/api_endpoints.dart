import 'dart:io';
import 'package:flutter/foundation.dart';

class ApiEndpoints {
  ApiEndpoints._();

  // Your PC's local network IP address
  static const String _physicalDeviceIp =
      '192.168.1.100'; // CHANGE THIS TO YOUR IP
  static const int _port = 8000;

  /// Resolves base URL for current device
  static Future<String> resolveBaseUrl() async {
    final host = await _resolveHost();
    return 'http://$host:$_port/api/v1';
  }

  static Future<String> resolveServerUrl() async {
    final host = await _resolveHost();
    return 'http://$host:$_port';
  }

  static String serverUrl = 'http://localhost:$_port';

  static Future<String> _resolveHost() async {
    if (kIsWeb || Platform.isIOS) return 'localhost';
    if (Platform.isAndroid) {
      try {
        final socket = await Socket.connect(
          '10.0.2.2',
          _port,
          timeout: const Duration(seconds: 2),
        );
        socket.destroy();
        return '10.0.2.2'; // Emulator
      } catch (e) {
        return _physicalDeviceIp; // Physical device
      }
    }
    return 'localhost';
  }

  // Timeouts
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);

  // ====== Auth Endpoints ======
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String health = '/health';

  // ====== Exercise Endpoints ======
  static const String predict = '/predict';
}
