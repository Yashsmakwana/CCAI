import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:careercraft/core/theme/app_theme.dart';
import '../providers/skill_roadmap_notifier.dart';

/// Multi-step wizard for creating a new [SkillSession].
///
/// Collects: target skill/role (inherited from career path context or typed),
/// experience level, weekly hour budget, and web search toggle.
class SkillWizardScreen extends ConsumerStatefulWidget {
  /// Optional pre-fill from Career Path handoff (role context).
  final String? inheritedRole;

  const SkillWizardScreen({super.key, this.inheritedRole});

  @override
  ConsumerState<SkillWizardScreen> createState() => _SkillWizardScreenState();
}

class _SkillWizardScreenState extends ConsumerState<SkillWizardScreen> {
  int _step = 0;

  final _skillController = TextEditingController();
  final _roleController = TextEditingController();
  String _experienceLevel = 'Intermediate';
  int _weeklyHours = 10;
  bool _webSearchEnabled = true;

  @override
  void initState() {
    super.initState();
    if (widget.inheritedRole != null) {
      _roleController.text = widget.inheritedRole!;
    }
  }

  @override
  void dispose() {
    _skillController.dispose();
    _roleController.dispose();
    super.dispose();
  }

  bool get _step0Valid =>
      _skillController.text.trim().isNotEmpty &&
      _roleController.text.trim().isNotEmpty;

  Future<void> _finish() async {
    final notifier = ref.read(skillRoadmapNotifierProvider.notifier);
    final created = await notifier.createSession(
      targetSkill: _skillController.text.trim(),
      targetRole: _roleController.text.trim(),
      weeklyHourBudget: _weeklyHours,
      experienceLevel: _experienceLevel,
      webSearchEnabled: _webSearchEnabled,
    );
    if (created && mounted) context.go('/skill-builder');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = theme.accent;
    final isDark = theme.brightness == Brightness.dark;
    final fgSubtle = theme.fgSubtle;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: fgSubtle),
          onPressed: () => context.pop(),
        ),
        title: Text(
          'SKILL BUILDER',
          style: GoogleFonts.jetBrainsMono(
            fontSize: 13,
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
            color: accent,
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: AnimatedSwitcher(
                duration: 300.ms,
                child: _step == 0 ? _buildStep0(theme, accent, isDark) : _buildStep1(theme, accent, isDark, fgSubtle),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStep0(ThemeData theme, Color accent, bool isDark) {
    return Column(
      key: const ValueKey('step0'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _stepHeader(accent, 'STEP 1 / 2', 'What do you want to master?'),
        const SizedBox(height: 28),
        _label('TARGET SKILL OR TECHNOLOGY', accent),
        const SizedBox(height: 8),
        _inputField(
          controller: _skillController,
          hint: 'e.g. Flutter, Kubernetes, System Design...',
          isDark: isDark,
          accent: accent,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 20),
        _label('TARGET CAREER ROLE', accent),
        const SizedBox(height: 8),
        _inputField(
          controller: _roleController,
          hint: 'e.g. Senior Flutter Engineer, DevOps Lead...',
          isDark: isDark,
          accent: accent,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 36),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: _step0Valid ? () => setState(() => _step = 1) : null,
            style: FilledButton.styleFrom(
              backgroundColor: accent,
              disabledBackgroundColor: accent.withAlpha(60),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: Text(
              'NEXT →',
              style: GoogleFonts.jetBrainsMono(
                fontSize: 13,
                fontWeight: FontWeight.w900,
                letterSpacing: 1,
              ),
            ),
          ),
        ),
      ],
    ).animate().fadeIn(duration: 300.ms).slideX(begin: 0.05, end: 0, duration: 300.ms);
  }

  Widget _buildStep1(ThemeData theme, Color accent, bool isDark, Color fgSubtle) {
    final levels = ['Beginner', 'Intermediate', 'Advanced'];
    final hourOptions = [5, 10, 15, 20, 30];
    final borderColor = isDark ? const Color(0xFF1F2937) : const Color(0xFFE5E7EB);

    return Column(
      key: const ValueKey('step1'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _stepHeader(accent, 'STEP 2 / 2', 'Personalize your learning plan'),
        const SizedBox(height: 28),

        // Experience level
        _label('EXPERIENCE LEVEL', accent),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: levels.map((level) {
            final selected = _experienceLevel == level;
            return GestureDetector(
              onTap: () => setState(() => _experienceLevel = level),
              child: AnimatedContainer(
                duration: 150.ms,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: selected ? accent.withAlpha(25) : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: selected ? accent : borderColor,
                    width: selected ? 1.5 : 1,
                  ),
                ),
                child: Text(
                  level,
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 12,
                    fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                    color: selected ? accent : fgSubtle,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 20),

        // Weekly hours
        _label('WEEKLY HOURS BUDGET', accent),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: hourOptions.map((h) {
            final selected = _weeklyHours == h;
            return GestureDetector(
              onTap: () => setState(() => _weeklyHours = h),
              child: AnimatedContainer(
                duration: 150.ms,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: selected ? accent.withAlpha(25) : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: selected ? accent : borderColor,
                    width: selected ? 1.5 : 1,
                  ),
                ),
                child: Text(
                  '${h}h/wk',
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 12,
                    fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                    color: selected ? accent : fgSubtle,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 20),

        // Web search toggle
        AnimatedContainer(
          duration: 200.ms,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _webSearchEnabled
                ? const Color(0xFF10B981).withAlpha(15)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _webSearchEnabled
                  ? const Color(0xFF10B981).withAlpha(80)
                  : borderColor,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'REAL-TIME WEB SEARCH',
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.5,
                        color: _webSearchEnabled
                            ? const Color(0xFF10B981)
                            : fgSubtle,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Fetch live resources via Tavily search grounding',
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 10,
                        color: fgSubtle,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: _webSearchEnabled,
                onChanged: (v) => setState(() => _webSearchEnabled = v),
                activeTrackColor: const Color(0xFF10B981),
              ),
            ],
          ),
        ),

        const SizedBox(height: 36),
        Row(
          children: [
            OutlinedButton(
              onPressed: () => setState(() => _step = 0),
              style: OutlinedButton.styleFrom(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                side: BorderSide(color: borderColor),
              ),
              child: Text(
                '← BACK',
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 12,
                  color: fgSubtle,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                onPressed: _finish,
                style: FilledButton.styleFrom(
                  backgroundColor: accent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(
                  'CREATE SESSION →',
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    ).animate().fadeIn(duration: 300.ms).slideX(begin: -0.05, end: 0, duration: 300.ms);
  }

  Widget _stepHeader(Color accent, String badge, String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: accent.withAlpha(20),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: accent.withAlpha(60)),
          ),
          child: Text(
            badge,
            style: GoogleFonts.jetBrainsMono(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: accent,
              letterSpacing: 1,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          style: GoogleFonts.jetBrainsMono(
            fontSize: 20,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }

  Widget _label(String text, Color accent) {
    return Text(
      text,
      style: GoogleFonts.jetBrainsMono(
        fontSize: 10,
        fontWeight: FontWeight.w900,
        letterSpacing: 1.5,
        color: accent,
      ),
    );
  }

  Widget _inputField({
    required TextEditingController controller,
    required String hint,
    required bool isDark,
    required Color accent,
    void Function(String)? onChanged,
  }) {
    final borderColor = isDark ? const Color(0xFF1F2937) : const Color(0xFFE5E7EB);
    return TextField(
      controller: controller,
      onChanged: onChanged,
      style: GoogleFonts.jetBrainsMono(fontSize: 13),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.jetBrainsMono(
          fontSize: 12,
          color: isDark ? const Color(0xFF4B5563) : const Color(0xFF9CA3AF),
        ),
        filled: true,
        fillColor: isDark ? const Color(0xFF111827) : const Color(0xFFF9FAFB),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: accent, width: 1.5),
        ),
      ),
    );
  }
}
