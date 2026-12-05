/// Dart model for the JSON returned by https://zenquotes.io/api/today
/// Example: [{"q": "Quote text", "a": "Author", "h": "<blockquote>...</blockquote>"}]
class Quote {
  final String text;
  final String author;

  const Quote({required this.text, required this.author});

  factory Quote.fromJson(Map<String, dynamic> json) => Quote(
        text: (json['q'] as String?)?.trim() ?? '',
        author: (json['a'] as String?)?.trim() ?? 'Unknown',
      );

  Map<String, dynamic> toJson() => {'q': text, 'a': author};
}
