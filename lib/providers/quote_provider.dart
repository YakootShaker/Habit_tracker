import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/habit.dart';
import '../models/quote.dart';
import '../services/quote_service.dart';

enum QuoteStatus { loading, loaded, error }

/// Loads the daily quote from the REST API and caches it for the day,
/// so the API is called at most once per day (and works offline afterwards).
class QuoteProvider extends ChangeNotifier {
  static const _kJson = 'quote_json';
  static const _kDate = 'quote_date';

  final QuoteService _service = QuoteService();

  Quote? _quote;
  QuoteStatus _status = QuoteStatus.loading;

  Quote? get quote => _quote;
  QuoteStatus get status => _status;

  Future<void> load({bool force = false}) async {
    final prefs = await SharedPreferences.getInstance();
    final cachedJson = prefs.getString(_kJson);
    final cachedDate = prefs.getString(_kDate);
    Quote? cached;
    if (cachedJson != null) {
      try {
        cached = Quote.fromJson(jsonDecode(cachedJson) as Map<String, dynamic>);
      } catch (_) {
        cached = null;
      }
    }

    if (!force && cached != null && cachedDate == todayKey()) {
      _quote = cached;
      _status = QuoteStatus.loaded;
      notifyListeners();
      return;
    }

    _status = QuoteStatus.loading;
    notifyListeners();
    try {
      final q = await _service.fetchToday();
      _quote = q;
      _status = QuoteStatus.loaded;
      await prefs.setString(_kJson, jsonEncode(q.toJson()));
      await prefs.setString(_kDate, todayKey());
    } catch (_) {
      if (cached != null) {
        _quote = cached; // fall back to the last quote we have
        _status = QuoteStatus.loaded;
      } else {
        _status = QuoteStatus.error;
      }
    }
    notifyListeners();
  }
}
