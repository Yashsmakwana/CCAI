import 'package:flutter/material.dart';
import '../domain/entities/pacing_preferences.dart';

class ChangePaceDialog extends StatefulWidget {
  final PacingPreferences? currentPreferences;
  final void Function(PacingPreferences preferences) onSave;

  const ChangePaceDialog({
    super.key,
    this.currentPreferences,
    required this.onSave,
  });

  /// Show the dialog and return the new preferences (or null if cancelled).
  static Future<PacingPreferences?> show(
    BuildContext context, {
    PacingPreferences? currentPreferences,
  }) {
    return showDialog<PacingPreferences>(
      context: context,
      builder: (ctx) => ChangePaceDialog(
        currentPreferences: currentPreferences,
        onSave: (prefs) => Navigator.of(ctx).pop(prefs),
      ),
    );
  }

  @override
  State<ChangePaceDialog> createState() => _ChangePaceDialogState();
}

class _ChangePaceDialogState extends State<ChangePaceDialog> {
  late final TextEditingController _hoursController;
  DateTime? _deadline;
  String? _error;

  @override
  void initState() {
    super.initState();
    _hoursController = TextEditingController(
      text: widget.currentPreferences?.availableHoursPerWeek.toString() ?? '10',
    );
    _deadline = widget.currentPreferences?.targetDeadline;
  }

  @override
  void dispose() {
    _hoursController.dispose();
    super.dispose();
  }

  void _submit() {
    final hours = int.tryParse(_hoursController.text.trim());
    if (hours == null || hours < 1) {
      setState(() => _error = 'Enter at least 1 hour per week.');
      return;
    }
    if (hours > 168) {
      setState(() => _error = 'Maximum 168 hours per week.');
      return;
    }
    if (_deadline != null && _deadline!.isBefore(DateTime.now())) {
      setState(() => _error = 'Deadline must be in the future.');
      return;
    }

    widget.onSave(PacingPreferences(
      availableHoursPerWeek: hours,
      targetDeadline: _deadline,
    ));
  }

  Future<void> _pickDeadline() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _deadline ?? now.add(const Duration(days: 90)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365 * 3)),
    );
    if (picked != null) {
      setState(() {
        _deadline = picked;
        _error = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Set Your Pace'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('How many hours per week can you dedicate to learning?'),
            const SizedBox(height: 12),
            TextField(
              controller: _hoursController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Hours per week',
                hintText: 'e.g. 10',
                border: OutlineInputBorder(),
                suffixText: 'hrs/week',
              ),
              onChanged: (_) => setState(() => _error = null),
            ),
            const SizedBox(height: 16),
            const Text('Target deadline (optional):'),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    _deadline != null
                        ? '${_deadline!.day}/${_deadline!.month}/${_deadline!.year}'
                        : 'No deadline set',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.calendar_month),
                  onPressed: _pickDeadline,
                ),
                if (_deadline != null)
                  IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () => setState(() => _deadline = null),
                  ),
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!, style: TextStyle(color: Colors.red[300], fontSize: 13)),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _submit,
          child: const Text('Apply'),
        ),
      ],
    );
  }
}
