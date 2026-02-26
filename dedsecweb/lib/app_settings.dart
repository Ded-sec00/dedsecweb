import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettings extends ChangeNotifier {
  static const String KEY_DOC_ROOT = 'doc_root';
  static const String KEY_PORT = 'port';
  static const String KEY_THEME = 'theme';
  static const String KEY_AUTO_OPEN = 'auto_open';
  static const String KEY_PMA_FOLDER = 'pma_folder';

  String _docRoot = '/data/data/com.termux/files/home/htdocs';
  int _port = 8001;
  String _themeMode = 'system'; // 'system', 'light', 'dark'
  String _autoOpen = 'phpmyadmin'; // 'none', 'site', 'phpmyadmin'
  String _pmaFolder = 'phpmyadmin';
  final String dbSocket = '/data/data/com.termux/files/usr/var/run/mysqld.sock';

  String get docRoot => _docRoot;
  int get port => _port;
  String get themeMode => _themeMode;
  String get autoOpen => _autoOpen;
  String get pmaFolder => _pmaFolder;

  ThemeMode get themeModeEnum {
    switch (_themeMode) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _docRoot = prefs.getString(KEY_DOC_ROOT) ?? _docRoot;
    _port = prefs.getInt(KEY_PORT) ?? _port;
    _themeMode = prefs.getString(KEY_THEME) ?? _themeMode;
    _autoOpen = prefs.getString(KEY_AUTO_OPEN) ?? _autoOpen;
    _pmaFolder = prefs.getString(KEY_PMA_FOLDER) ?? _pmaFolder;
    notifyListeners();
  }

  Future<void> setDocRoot(String path) async {
    _docRoot = path;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(KEY_DOC_ROOT, path);
    notifyListeners();
  }

  Future<void> setPort(int port) async {
    _port = port;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(KEY_PORT, port);
    notifyListeners();
  }

  Future<void> setTheme(String theme) async {
    _themeMode = theme;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(KEY_THEME, theme);
    notifyListeners();
  }

  Future<void> setAutoOpen(String mode) async {
    _autoOpen = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(KEY_AUTO_OPEN, mode);
    notifyListeners();
  }

  Future<void> setPmaFolder(String folder) async {
    _pmaFolder = folder;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(KEY_PMA_FOLDER, folder);
    notifyListeners();
  }

  Future<void> resetToDefaults() async {
    _docRoot = '/data/data/com.termux/files/home/htdocs';
    _port = 8001;
    _themeMode = 'system';
    _autoOpen = 'phpmyadmin';
    _pmaFolder = 'phpmyadmin';
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    notifyListeners();
  }
}
