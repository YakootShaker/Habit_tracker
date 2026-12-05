import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/quote_provider.dart';
import '../theme.dart';

class QuoteCard extends StatelessWidget {
  const QuoteCard({super.key});

  @override
  Widget build(BuildContext context) {
    final q = context.watch<QuoteProvider>();
    final soft = Colors.white.withAlpha(204);

    Widget content;
    switch (q.status) {
      case QuoteStatus.loading:
        content = Row(
          children: [
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Text("Loading today's quote…", style: TextStyle(color: soft, fontSize: 14)),
          ],
        );
        break;
      case QuoteStatus.error:
        content = Row(
          children: [
            Expanded(
              child: Text("Couldn't load today's quote.",
                  style: TextStyle(color: soft, fontSize: 14)),
            ),
            TextButton(
              onPressed: () => context.read<QuoteProvider>().load(force: true),
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              child: const Text('Retry'),
            ),
          ],
        );
        break;
      case QuoteStatus.loaded:
        content = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              q.quote?.text ?? '',
              style: const TextStyle(
                  color: Colors.white, fontSize: 15, fontWeight: FontWeight.w500, height: 1.45),
            ),
            const SizedBox(height: 8),
            Text('— ${q.quote?.author ?? ''}', style: TextStyle(color: soft, fontSize: 12)),
          ],
        );
        break;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.primary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.format_quote_rounded, size: 18, color: soft),
              const SizedBox(width: 6),
              Text('QUOTE OF THE DAY',
                  style: TextStyle(
                      color: soft, fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.8)),
            ],
          ),
          const SizedBox(height: 10),
          content,
        ],
      ),
    );
  }
}
