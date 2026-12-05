import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/quote.dart';

/// REST API call: GET https://zenquotes.io/api/today
class QuoteService {
  static final Uri _url = Uri.parse('https://zenquotes.io/api/today');

  Future<Quote> fetchToday() async {
    final res = await http.get(_url).timeout(const Duration(seconds: 10));
    if (res.statusCode != 200) {
      throw Exception('Quote request failed (HTTP ${res.statusCode})');
    }
    final data = jsonDecode(res.body);
    if (data is! List || data.isEmpty) {
      throw Exception('Unexpected quote response');
    }
    final quote = Quote.fromJson(data.first as Map<String, dynamic>);
    // ZenQuotes answers rate-limit errors with HTTP 200 and author "zenquotes.io".
    if (quote.text.isEmpty || quote.author == 'zenquotes.io') {
      throw Exception('Quote API limit reached');
    }
    return quote;
  }
}
