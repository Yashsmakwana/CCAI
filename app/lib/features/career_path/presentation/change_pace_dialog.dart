import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../domain/entities/pacing_preferences.dart';

class ChangePaceDialog extends StatefulWidget {
  final PacingPreferences? currentPreferences;
  final void Function(PacingPreferences preferences) onSave;

  const ChangePaceDialog({
    super.key,
    this.currentPreferences,
    required this.onSave,
  });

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
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final fgMuted = isDark ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280);
    final fgSubtle = isDark ? const Color(0xFF6B7280) : const Color(0xFF9CA3AF);

    return AlertDialog(
      title: Text(
        'SET YOUR PACE',
        style: GoogleFonts.jetBrainsMono(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          letterSpacing: 1,
        ),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'How many hours per week can you dedicate to learning?',
              style: GoogleFonts.jetBrainsMono(
                fontSize: 12,
                color: fgMuted,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _hoursController,
              keyboardType: TextInputType.number,
              style: GoogleFonts.jetBrainsMono(fontSize: 14),
              decoration: InputDecoration(
                labelText: 'Hours per week',
                hintText: 'e.g. 10',
                suffixIconConstraints: const BoxConstraints(),
                suffixIcon: Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    'hrs/week',
                    style: GoogleFonts.jetBrainsMono(color: fgSubtle, fontSize: 12),
                  ),
                ),
              ),
              onChanged: (_) => setState(() => _error = null),
            ),
            const SizedBox(height: 24),
            Text(
              'TARGET DEADLINE (OPTIONAL)',
              style: GoogleFonts.jetBrainsMono(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: fgSubtle,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    _deadline != null
                        ? '${_deadline!.day}/${_deadline!.month}/${_deadline!.year}'
                        : 'No deadline set',
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.calendar_month_outlined, size: 20),
                  onPressed: _pickDeadline,
                ),
                if (_deadline != null)
                  IconButton(
                    icon: const Icon(Icons.clear, size: 20),
                    onPressed: () => setState(() => _deadline = null),
                  ),
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: GoogleFonts.jetBrainsMono(color: Colors.redAccent, fontSize: 11),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('CANCEL'),
        ),
        ElevatedButton(
          onPressed: _submit,
          child: const Text('APPLY'),
        ),
      ],
    );
  }
}
