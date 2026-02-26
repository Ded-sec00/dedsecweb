import 'package:flutter/services.dart';

class TermuxBridge {
  static const MethodChannel _channel = MethodChannel('dedsecweb/termux');

  static Future<bool> runCommand(String command) async {
    try {
      final bool result = await _channel.invokeMethod('runCommand', command);
      return result;
    } on PlatformException catch (e) {
      print("Failed to run command: '\${e.message}'.");
      return false;
    }
  }

  static Future<String> readLog() async {
    try {
      final String log = await _channel.invokeMethod('readLog');
      return log;
    } on PlatformException catch (e) {
      return "Error reading log: \${e.message}\nEnsure Termux properties allow external apps.";
    } catch (e) {
      return "Error: \$e";
    }
  }

  static Future<bool> clearLog() async {
    try {
      final bool result = await _channel.invokeMethod('clearLog');
      return result;
    } on PlatformException catch (e) {
      print("Failed to clear log: '\${e.message}'.");
      return false;
    }
  }
}
