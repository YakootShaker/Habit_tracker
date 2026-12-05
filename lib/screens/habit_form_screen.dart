import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/habit.dart';
import '../providers/habit_provider.dart';
import '../theme.dart';
import '../widgets/confirm_delete_dialog.dart';

/// Add / Edit form. Pass [habit] to edit, leave null to add.
class HabitFormScreen extends StatefulWidget {
  final Habit? habit;
  const HabitFormScreen({super.key, this.habit});

  @override
  State<HabitFormScreen> createState() => _HabitFormScreenState();
}

class _HabitFormScreenState extends State<HabitFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _descCtrl;
  final TextEditingController _timeCtrl = TextEditingController();

  TimeOfDay? _time;
  late String _frequency;
  late int _color;
  bool _timeInitialised = false;
  bool _saving = false;

  bool get _isEdit => widget.habit != null;

  @override
  void initState() {
    super.initState();
    final h = widget.habit;
    _nameCtrl = TextEditingController(text: h?.name ?? '');
    _descCtrl = TextEditingController(text: h?.description ?? '');
    _time = h == null ? const TimeOfDay(hour: 8, minute: 0) : h.timeOfDay;
    _frequency = h?.frequency ?? Habit.frequencies.first;
    _color = h?.color ?? 0;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // TimeOfDay.format needs a BuildContext, so the text is set here once.
    if (!_timeInitialised) {
      _timeInitialised = true;
      if (_time != null) _timeCtrl.text = _time!.format(context);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _timeCtrl.dispose();
    super.dispose();
  }

  String? _validateName(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Habit name is required';
    if (v.length < 2) return 'Use at least 2 characters';
    if (v.length > 40) return 'Keep it under 40 characters';
    if (context.read<HabitProvider>().nameExists(v, exceptId: widget.habit?.id)) {
      return 'You already have a habit with this name';
    }
    return null;
  }

  String? _validateDescription(String? value) {
    if ((value ?? '').trim().length > 120) return 'Keep it under 120 characters';
    return null;
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 8, minute: 0),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _time = picked;
      _timeCtrl.text = picked.format(context);
    });
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final provider = context.read<HabitProvider>();
    final habit = Habit(
      id: widget.habit?.id,
      name: _nameCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      time: _time == null ? '' : Habit.encodeTime(_time!),
      frequency: _frequency,
      color: _color,
      lastDoneDate: widget.habit?.lastDoneDate,
    );
    if (_isEdit) {
      await provider.update(habit);
    } else {
      await provider.add(habit);
    }
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final habit = widget.habit!;
    final provider = context.read<HabitProvider>();
    final navigator = Navigator.of(context);
    final ok = await confirmDeleteHabit(context, habit);
    if (!ok) return;
    await provider.delete(habit.id!);
    navigator.pop();
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit habit' : 'New habit')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label('Habit name *'),
                      TextFormField(
                        controller: _nameCtrl,
                        textInputAction: TextInputAction.next,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(hintText: 'e.g. Read 20 pages'),
                        validator: _validateName,
                      ),
                      const SizedBox(height: 18),
                      _label('Description (optional)'),
                      TextFormField(
                        controller: _descCtrl,
                        minLines: 3,
                        maxLines: 3,
                        textCapitalization: TextCapitalization.sentences,
                        decoration:
                            const InputDecoration(hintText: 'Why does this habit matter to you?'),
                        validator: _validateDescription,
                      ),
                      const SizedBox(height: 18),
                      _label('Reminder time'),
                      TextFormField(
                        controller: _timeCtrl,
                        readOnly: true,
                        onTap: _pickTime,
                        decoration: InputDecoration(
                          hintText: 'Pick a time',
                          suffixIcon: Icon(Icons.access_time_rounded,
                              size: 20, color: AppTheme.subText(context)),
                        ),
                      ),
                      const SizedBox(height: 18),
                      _label('Frequency'),
                      Wrap(
                        spacing: 8,
                        children: [
                          for (final f in Habit.frequencies)
                            ChoiceChip(
                              label: Text(f),
                              selected: _frequency == f,
                              showCheckmark: false,
                              selectedColor: AppTheme.primary,
                              backgroundColor: AppTheme.card(context),
                              side: BorderSide(
                                  color: _frequency == f ? AppTheme.primary : AppTheme.border(context)),
                              shape: const StadiumBorder(),
                              labelStyle: TextStyle(
                                fontWeight: FontWeight.w500,
                                color: _frequency == f ? Colors.white : null,
                              ),
                              onSelected: (_) => setState(() => _frequency = f),
                            ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      _label('Color'),
                      Row(
                        children: [
                          for (var i = 0; i < AppTheme.habitColors.length; i++)
                            GestureDetector(
                              onTap: () => setState(() => _color = i),
                              child: Container(
                                margin: const EdgeInsets.only(right: 10),
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: _color == i ? AppTheme.primary : Colors.transparent,
                                    width: 2,
                                  ),
                                ),
                                child: CircleAvatar(
                                    radius: 14, backgroundColor: AppTheme.habitColors[i]),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FilledButton(
                    onPressed: _saving ? null : _save,
                    child: Text(_isEdit ? 'Save changes' : 'Save habit'),
                  ),
                  if (_isEdit)
                    TextButton.icon(
                      onPressed: _delete,
                      style: TextButton.styleFrom(
                        foregroundColor: AppTheme.red,
                        minimumSize: const Size.fromHeight(48),
                      ),
                      icon: const Icon(Icons.delete_outline_rounded, size: 18),
                      label: const Text('Delete habit',
                          style: TextStyle(fontWeight: FontWeight.w600)),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
