import 'package:flutter/material.dart';
import 'package:habbit_tracker/core/core.dart';
import 'package:habbit_tracker/domain/models/model.dart';
import 'package:habbit_tracker/services/habbit_service.dart';
import 'package:habbit_tracker/services/log_service.dart';

Future<void> showAddSystemLogDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => const _AddSystemLogDialog(),
  );
}

class _AddSystemLogDialog extends StatefulWidget {
  const _AddSystemLogDialog();

  @override
  State<_AddSystemLogDialog> createState() => _AddSystemLogDialogState();
}

class _AddSystemLogDialogState extends State<_AddSystemLogDialog> {
  final _logService = LogService();
  final _habbitService = HabbitService();

  Habbit? _habbit;
  DateTime _completedAt = DateTime.now();
  bool _saving = false;

  List<Habbit> get _habbits => _habbitService.getHabbitsSync();

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _completedAt,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked == null) return;
    setState(() {
      _completedAt = DateTime(
        picked.year,
        picked.month,
        picked.day,
        _completedAt.hour,
        _completedAt.minute,
      );
    });
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_completedAt),
    );
    if (picked == null) return;
    setState(() {
      _completedAt = DateTime(
        _completedAt.year,
        _completedAt.month,
        _completedAt.day,
        picked.hour,
        picked.minute,
      );
    });
  }

  Future<void> _save() async {
    final habbit = _habbit;
    if (habbit == null) return;

    setState(() => _saving = true);
    try {
      await _logService.createSystemLog(
        habbitId: habbit.id,
        completedAt: _completedAt,
      );
      if (!mounted) return;
      Navigator.pop(context);
      showSnackBar(context, 'System log added');
    } on ArgumentError catch (e) {
      if (!mounted) return;
      showSnackBar(context, e.message ?? 'Could not save log');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String _formatCompletedAt() {
    final d = _completedAt;
    final date =
        '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    return '$date ${TimeFormatter.formatTime(d)}';
  }

  @override
  Widget build(BuildContext context) {
    final habbits = _habbits;

    return AlertDialog(
      title: const Text('Add system log'),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InputDecorator(
              decoration: const InputDecoration(
                labelText: 'Habit',
                border: OutlineInputBorder(),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<Habbit>(
                  isExpanded: true,
                  value: _habbit,
                  hint: const Text('Select habit'),
                  items: habbits
                      .map(
                        (h) => DropdownMenuItem(
                          value: h,
                          child: Text(h.name, overflow: TextOverflow.ellipsis),
                        ),
                      )
                      .toList(),
                  onChanged:
                      habbits.isEmpty ? null : (h) => setState(() => _habbit = h),
                ),
              ),
            ),
            if (habbits.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text('No habits. Create one on Home first.'),
              ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Completion date'),
              subtitle: Text(_formatCompletedAt().split(' ').first),
              trailing: const Icon(Icons.calendar_today),
              onTap: _pickDate,
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Completion time'),
              subtitle: Text(TimeFormatter.formatTime(_completedAt)),
              trailing: const Icon(Icons.schedule),
              onTap: _pickTime,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _saving || _habbit == null || habbits.isEmpty ? null : _save,
          child: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Save'),
        ),
      ],
    );
  }
}