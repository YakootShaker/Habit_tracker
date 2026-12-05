import 'package:flutter/material.dart';

import '../theme.dart';

class EmptyState extends StatelessWidget {
  final VoidCallback onAdd;
  const EmptyState({super.key, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(color: AppTheme.primarySoft(context), shape: BoxShape.circle),
            alignment: Alignment.center,
            child: Container(
              width: 80,
              height: 80,
              decoration: const BoxDecoration(color: AppTheme.primary, shape: BoxShape.circle),
              child: const Icon(Icons.check_rounded, color: Colors.white, size: 44),
            ),
          ),
          const SizedBox(height: 20),
          const Text('No habits yet', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(
            'Start building a routine. Add your first habit and check it off every day.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, height: 1.5, color: AppTheme.subText(context)),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: onAdd,
            style: FilledButton.styleFrom(minimumSize: const Size(250, 52)),
            child: const Text('Add your first habit'),
          ),
        ],
      ),
    );
  }
}
