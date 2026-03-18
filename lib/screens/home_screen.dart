import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/journal_entry.dart';
import '../providers/journal_provider.dart';
import '../providers/quote_provider.dart';
import '../widgets/quote_card.dart';
import 'morning_entry_screen.dart';
import 'evening_entry_screen.dart';
import 'history_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _staggerController;

  @override
  void initState() {
    super.initState();
    _staggerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();
  }

  @override
  void dispose() {
    _staggerController.dispose();
    super.dispose();
  }

  Animation<double> _fadeSlide(double begin, double end) =>
      CurvedAnimation(
        parent: _staggerController,
        curve: Interval(begin, end, curve: Curves.easeOut),
      );

  void _navigateTo(BuildContext context, Widget screen) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, animation, __) =>
            FadeTransition(opacity: animation, child: screen),
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final quoteProvider = context.watch<QuoteProvider>();
    final journalProvider = context.watch<JournalProvider>();
    final today = DateTime.now();
    final todayEntries = journalProvider.entriesForDate(today);
    final hasMorning = todayEntries.any((e) => e.type == EntryType.morning);
    final hasEvening = todayEntries.any((e) => e.type == EntryType.evening);

    return Scaffold(
      appBar: AppBar(
        title: const Text('MEMENTO MORI'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () =>
                _navigateTo(context, const HistoryScreen()),
            tooltip: 'Historial',
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () =>
                _navigateTo(context, const SettingsScreen()),
            tooltip: 'Ajustes',
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > 720;
          final contentWidth = isWide ? 640.0 : double.infinity;
          final padding = isWide ? 32.0 : 20.0;

          return SingleChildScrollView(
            padding: EdgeInsets.all(padding),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: contentWidth),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Date
                    _StaggeredItem(
                      animation: _fadeSlide(0.0, 0.3),
                      child: Text(
                        DateFormat('EEEE, d MMMM yyyy', 'es')
                            .format(today)
                            .toUpperCase(),
                        style: theme.textTheme.bodySmall?.copyWith(
                          letterSpacing: 1.5,
                          color: theme.colorScheme.secondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Quote
                    _StaggeredItem(
                      animation: _fadeSlide(0.1, 0.45),
                      child: QuoteCard(
                        quote: quoteProvider.todayQuote,
                        onRefresh: quoteProvider.refresh,
                      ),
                    ),
                    const SizedBox(height: 36),

                    // Section label
                    _StaggeredItem(
                      animation: _fadeSlide(0.25, 0.55),
                      child: Text(
                        'PRÁCTICA DIARIA',
                        style: theme.textTheme.labelSmall?.copyWith(
                          letterSpacing: 3,
                          color: theme.colorScheme.tertiary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Morning card
                    _StaggeredItem(
                      animation: _fadeSlide(0.35, 0.65),
                      child: _PracticeCard(
                        icon: Icons.wb_sunny_outlined,
                        title: 'Praemeditatio Malorum',
                        subtitle: 'Reflexión matutina',
                        completed: hasMorning,
                        onTap: () => _navigateTo(
                          context,
                          const MorningEntryScreen(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Evening card
                    _StaggeredItem(
                      animation: _fadeSlide(0.45, 0.75),
                      child: _PracticeCard(
                        icon: Icons.nightlight_outlined,
                        title: 'Examen de Conciencia',
                        subtitle: 'Reflexión nocturna',
                        completed: hasEvening,
                        onTap: () => _navigateTo(
                          context,
                          const EveningEntryScreen(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),

                    // Stats
                    _StaggeredItem(
                      animation: _fadeSlide(0.6, 0.9),
                      child: _StatsRow(
                        entries: journalProvider.entries,
                        streak: journalProvider.streak,
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Staggered fade + slide animation wrapper
// ---------------------------------------------------------------------------

class _StaggeredItem extends StatelessWidget {
  final Animation<double> animation;
  final Widget child;

  const _StaggeredItem({required this.animation, required this.child});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        return Opacity(
          opacity: animation.value,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - animation.value)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

// ---------------------------------------------------------------------------
// Practice card
// ---------------------------------------------------------------------------

class _PracticeCard extends StatefulWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool completed;
  final VoidCallback onTap;

  const _PracticeCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.completed,
    required this.onTap,
  });

  @override
  State<_PracticeCard> createState() => _PracticeCardState();
}

class _PracticeCardState extends State<_PracticeCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _tapController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _tapController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
      reverseDuration: const Duration(milliseconds: 200),
    );
    _scaleAnimation = Tween(begin: 1.0, end: 0.97).animate(
      CurvedAnimation(parent: _tapController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _tapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) => Transform.scale(
        scale: _scaleAnimation.value,
        child: child,
      ),
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTapDown: (_) => _tapController.forward(),
          onTapUp: (_) {
            _tapController.reverse();
            widget.onTap();
          },
          onTapCancel: () => _tapController.reverse(),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        theme.colorScheme.primary.withValues(alpha: 0.15),
                        theme.colorScheme.tertiary.withValues(alpha: 0.1),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(widget.icon,
                      color: theme.colorScheme.tertiary, size: 22),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.title, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 2),
                      Text(
                        widget.subtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.secondary,
                        ),
                      ),
                    ],
                  ),
                ),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  transitionBuilder: (child, animation) => ScaleTransition(
                    scale: animation,
                    child: child,
                  ),
                  child: widget.completed
                      ? Container(
                          key: const ValueKey('done'),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary
                                .withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.check,
                                  size: 14, color: theme.colorScheme.primary),
                              const SizedBox(width: 4),
                              Text(
                                'Hecho',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                            ],
                          ),
                        )
                      : Icon(
                          Icons.chevron_right,
                          key: const ValueKey('arrow'),
                          color: theme.colorScheme.secondary,
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Stats row
// ---------------------------------------------------------------------------

class _StatsRow extends StatelessWidget {
  final List entries;
  final int streak;

  const _StatsRow({required this.entries, required this.streak});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
            child: _StatChip(
                label: 'Racha',
                value: '$streak',
                icon: Icons.local_fire_department,
                theme: theme)),
        const SizedBox(width: 8),
        Expanded(
            child: _StatChip(
                label: 'Total', value: '${entries.length}', theme: theme)),
        const SizedBox(width: 8),
        Expanded(
            child: _StatChip(
                label: 'Días',
                value: '${_uniqueDays()}',
                theme: theme)),
      ],
    );
  }

  int _uniqueDays() {
    final days = <String>{};
    for (final e in entries) {
      days.add('${e.date.year}-${e.date.month}-${e.date.day}');
    }
    return days.length;
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  final IconData? icon;
  final ThemeData theme;

  const _StatChip({
    required this.label,
    required this.value,
    this.icon,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.surfaceContainerHighest,
          width: 0.5,
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: theme.colorScheme.tertiary),
                const SizedBox(width: 4),
              ],
              Text(
                value,
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: theme.colorScheme.tertiary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.secondary,
            ),
          ),
        ],
      ),
    );
  }
}
