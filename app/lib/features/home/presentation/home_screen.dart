import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_theme.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accent = theme.accent;
    final fgSubtle = theme.fgSubtle;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Logo / Brand
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: accent.withAlpha(20),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: accent.withAlpha(60),
                        width: 1.5,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        'CC',
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: accent,
                        ),
                      ),
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 600.ms)
                      .scale(begin: const Offset(0.8, 0.8), end: const Offset(1.0, 1.0), duration: 600.ms),
                  const SizedBox(height: 16),
                  Text(
                    'CCAI',
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 4,
                    ),
                  ).animate().fadeIn(delay: 200.ms, duration: 500.ms),
                  const SizedBox(height: 4),
                  Text(
                    'CareerCraft AI',
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 12,
                      color: fgSubtle,
                      letterSpacing: 2,
                    ),
                  ).animate().fadeIn(delay: 400.ms, duration: 500.ms),

                  const SizedBox(height: 36),

                  // AGENTS DASHBOARD HEADER
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF111827) : const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isDark ? const Color(0xFF1F2937) : const Color(0xFFE5E7EB),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: Color(0xFF22C55E), // Green active indicator
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'AGENTS DASHBOARD',
                              style: GoogleFonts.jetBrainsMono(
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 2,
                                color: accent,
                              ),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFF22C55E).withAlpha(25),
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: const Color(0xFF22C55E).withAlpha(80)),
                              ),
                              child: Text(
                                '4 ONLINE',
                                style: GoogleFonts.jetBrainsMono(
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF22C55E),
                                  letterSpacing: 1,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Multi-agent command center. Select an agent to launch or switch context.',
                          style: GoogleFonts.jetBrainsMono(
                            fontSize: 10,
                            color: fgSubtle,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 500.ms, duration: 500.ms),

                  const SizedBox(height: 20),

                  // Feature Agent Cards
                  _FeatureCard(
                    index: 0,
                    icon: Icons.route_rounded,
                    title: 'Career Strategist Agent',
                    subtitle: 'AI-powered personalized career roadmaps',
                    badgeText: 'READY',
                    accentColor: accent,
                    onTap: () => context.go('/career-path'),
                  ),
                  const SizedBox(height: 14),
                  _FeatureCard(
                    index: 1,
                    icon: Icons.radar_rounded,
                    title: 'Job Hunting Agent',
                    subtitle: 'Async agent for real-time job discovery',
                    badgeText: 'ONLINE',
                    accentColor: const Color(0xFF3B82F6), // Blue
                    onTap: () => context.go('/job-hunter'),
                  ),
                  const SizedBox(height: 14),
                  _FeatureCard(
                    index: 2,
                    icon: Icons.hub_rounded,
                    title: 'Deep Research Agent',
                    subtitle: 'Evidence-backed deep-dive analysis',
                    badgeText: 'STANDBY',
                    accentColor: const Color(0xFFA855F7), // Purple
                    onTap: () => context.go('/deep-research'),
                  ),
                  const SizedBox(height: 14),
                  _FeatureCard(
                    index: 3,
                    icon: Icons.school_rounded,
                    title: 'Skill Builder Agent',
                    subtitle: 'DAG-based personalized skill roadmaps',
                    badgeText: 'NEW',
                    accentColor: const Color(0xFF10B981), // Emerald
                    onTap: () => context.go('/skill-builder'),
                  ),

                  const SizedBox(height: 36),

                  // Global Archive Link
                  TextButton.icon(
                    onPressed: () => context.go('/archive'),
                    icon: Icon(Icons.inventory_2_outlined, size: 16, color: fgSubtle),
                    label: Text(
                      'Global Archive',
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 11,
                        color: fgSubtle,
                        letterSpacing: 1,
                      ),
                    ),
                  ).animate().fadeIn(delay: 800.ms, duration: 500.ms),

                  const SizedBox(height: 8),

                  // Settings
                  TextButton.icon(
                    onPressed: () => context.push('/settings'),
                    icon: Icon(Icons.settings_outlined, size: 16, color: fgSubtle),
                    label: Text(
                      'Settings',
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 11,
                        color: fgSubtle,
                        letterSpacing: 1,
                      ),
                    ),
                  ).animate().fadeIn(delay: 900.ms, duration: 500.ms),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FeatureCard extends StatefulWidget {
  final int index;
  final IconData icon;
  final String title;
  final String subtitle;
  final String? badgeText;
  final Color accentColor;
  final VoidCallback onTap;

  const _FeatureCard({
    required this.index,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.badgeText,
    required this.accentColor,
    required this.onTap,
  });

  @override
  State<_FeatureCard> createState() => _FeatureCardState();
}

class _FeatureCardState extends State<_FeatureCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final borderColor = isDark ? const Color(0xFF1F2937) : const Color(0xFFE5E7EB);

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                // Glassmorphism base: semi-transparent surface
                color: _isPressed
                    ? widget.accentColor.withAlpha(isDark ? 20 : 12)
                    : (isDark
                        ? const Color(0xFF111827).withAlpha(200)
                        : const Color(0xFFF9FAFB).withAlpha(210)),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: _isPressed
                      ? widget.accentColor.withAlpha(120)
                      : borderColor,
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: widget.accentColor.withAlpha(_isPressed ? 30 : 10),
                    blurRadius: _isPressed ? 20 : 10,
                    offset: const Offset(0, 4),
                  ),
                  BoxShadow(
                    color: Colors.black.withAlpha(isDark ? 60 : 20),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
                // Gradient overlay on press
                gradient: _isPressed
                    ? LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          widget.accentColor.withAlpha(isDark ? 18 : 10),
                          Colors.transparent,
                        ],
                      )
                    : null,
              ),
              child: Row(
                children: [
                  // Icon Container
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: widget.accentColor.withAlpha(25),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      widget.icon,
                      color: widget.accentColor,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Text
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                widget.title,
                                style: GoogleFonts.jetBrainsMono(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            if (widget.badgeText != null) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                                decoration: BoxDecoration(
                                  color: widget.accentColor.withAlpha(20),
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(color: widget.accentColor.withAlpha(60)),
                                ),
                                child: Text(
                                  widget.badgeText!,
                                  style: GoogleFonts.jetBrainsMono(
                                    fontSize: 8,
                                    fontWeight: FontWeight.bold,
                                    color: widget.accentColor,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.subtitle,
                          style: GoogleFonts.jetBrainsMono(
                            fontSize: 11,
                            color: theme.fgMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: theme.fgSubtle,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    )
        .animate()
        .fadeIn(delay: Duration(milliseconds: 300 + (widget.index * 150)), duration: 500.ms)
        .slideX(begin: 0.05, end: 0, delay: Duration(milliseconds: 300 + (widget.index * 150)), duration: 500.ms);
  }
}

