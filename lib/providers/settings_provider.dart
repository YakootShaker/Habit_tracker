import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Simple settings persisted with SharedPreferences.
class SettingsProvider extends ChangeNotifier {
  static const _kDark = 'dark_mode';
  static const _kReminder = 'daily_reminder';
  static const _kQuote = 'show_quote';
  static const _kName = 'display_name';

  SharedPreferences? _prefs;
  bool _darkMode = false;
  bool _dailyReminder = true;
  bool _showQuote = true;
  String _displayName = '';

  bool get darkMode => _darkMode;
  bool get dailyReminder => _dailyReminder;
  bool get showQuote => _showQuote;
  String get displayName => _displayName;

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    _prefs = p;
    _darkMode = p.getBool(_kDark) ?? false;
    _dailyReminder = p.getBool(_kReminder) ?? true;
    _showQuote = p.getBool(_kQuote) ?? true;
    _displayName = p.getString(_kName) ?? '';
    notifyListeners();
  }

  Future<void> setDarkMode(bool v) async {
    _darkMode = v;
    notifyListeners();
    await _prefs?.setBool(_kDark, v);
  }

  Future<void> setDailyReminder(bool v) async {
    _dailyReminder = v;
    notifyListeners();
    await _prefs?.setBool(_kReminder, v);
  }

  Future<void> setShowQuote(bool v) async {
    _showQuote = v;
    notifyListeners();
    await _prefs?.setBool(_kQuote, v);
  }

  Future<void> setDisplayName(String v) async {
    _displayName = v.trim();
    notifyListeners();
    await _prefs?.setString(_kName, _displayName);
  }
}
