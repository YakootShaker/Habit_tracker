import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/habit_provider.dart';
import '../providers/settings_provider.dart';
import '../theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _nameCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: context.read<SettingsProvider>().displayName);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Widget _sectionLabel(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(2, 0, 0, 8),
        child: Text(text,
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.6,
                color: AppTheme.subText(context))),
      );

  Widget _card(List<Widget> children) => Container(
        decoration: BoxDecoration(
          color: AppTheme.card(context),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.border(context)),
        ),
        child: Column(children: children),
      );

  Widget _divider() => Divider(height: 1, color: AppTheme.border(context));

  Widget _iconBox(IconData icon, {Color? color}) {
    final c = color ?? AppTheme.primary;
    return Container(
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(color: c.withAlpha(32), borderRadius: BorderRadius.circular(10)),
      child: Icon(icon, size: 18, color: c),
    );
  }

  Widget _switchRow(
      IconData icon, String title, String subtitle, bool value, ValueChanged<bool> onChanged) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
      child: Row(
        children: [
          _iconBox(icon),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                Text(subtitle,
                    style: TextStyle(fontSize: 12, color: AppTheme.subText(context))),
              ],
            ),
          ),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }

  Future<void> _resetProgress() async {
    final provider = context.read<HabitProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Reset today's progress?"),
        content: const Text('All habits will be marked as not done.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Reset', style: TextStyle(color: AppTheme.red)),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await provider.resetToday();
    messenger.showSnackBar(const SnackBar(content: Text("Today's progress was reset")));
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SettingsProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            const Text('Display name',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            TextField(
              controller: _nameCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(hintText: 'Your name'),
              onChanged: (v) => context.read<SettingsProvider>().setDisplayName(v),
            ),
            const SizedBox(height: 22),
            _sectionLabel('PREFERENCES'),
            _card([
              _switchRow(Icons.dark_mode_outlined, 'Dark mode', 'Use a dark theme', s.darkMode,
                  (v) => context.read<SettingsProvider>().setDarkMode(v)),
              _divider(),
              _switchRow(Icons.notifications_none_rounded, 'Daily reminder',
                  'Remind me to check in', s.dailyReminder,
                  (v) => context.read<SettingsProvider>().setDailyReminder(v)),
              _divider(),
              _switchRow(Icons.format_quote_rounded, 'Show daily quote',
                  'Fetched from the quote API', s.showQuote,
                  (v) => context.read<SettingsProvider>().setShowQuote(v)),
            ]),
            const SizedBox(height: 22),
            _sectionLabel('DATA'),
            _card([
              InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: _resetProgress,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      _iconBox(Icons.refresh_rounded, color: AppTheme.red),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("Reset today's progress",
                                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                            Text('Mark all habits as not done',
                                style: TextStyle(
                                    fontSize: 12, color: AppTheme.subText(context))),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ]),
            const SizedBox(height: 20),
            Center(
              child: Text('Settings are saved automatically on this device.',
                  style: TextStyle(fontSize: 12, color: AppTheme.subText(context))),
            ),
          ],
        ),
      ),
    );
  }
}
