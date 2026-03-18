import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/journal_entry.dart';
import '../providers/journal_provider.dart';
import 'morning_entry_screen.dart';
import 'evening_entry_screen.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  Map<DateTime, List<JournalEntry>> _groupByDay(List<JournalEntry> entries) {
    final map = <DateTime, List<JournalEntry>>{};
    for (final e in entries) {
      final key = DateTime(e.date.year, e.date.month, e.date.day);
      map.putIfAbsent(key, () => []).add(e);
    }
    return map;
  }

  @override
  Widget build(BuildContext context) {
    final entries = context.watch<JournalProvider>().entries;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('HISTORIAL')),
      body: entries.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.auto_stories,
                        size: 48, color: theme.colorScheme.secondary),
                    const SizedBox(height: 16),
                    Text(
                      'Aún no hay reflexiones.',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.secondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Comienza tu práctica estoica hoy.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.secondary,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth > 720;
                final padding = isWide ? 32.0 : 16.0;
                final grouped = _groupByDay(entries);
                final days = grouped.keys.toList()
                  ..sort((a, b) => b.compareTo(a));

                return ListView.builder(
                  padding: EdgeInsets.all(padding),
                  itemCount: days.length,
                  itemBuilder: (context, i) {
                    final day = days[i];
                    final dayEntries = grouped[day]!;

                    return Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 640),
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _DayAccordion(
                            day: day,
                            entries: dayEntries,
                            initiallyExpanded: i == 0,
                            onDelete: (entry) =>
                                _confirmDelete(context, entry),
                            onEdit: (entry) => _editEntry(context, entry),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }

  void _editEntry(BuildContext context, JournalEntry entry) {
    final route = PageRouteBuilder(
      pageBuilder: (_, animation, __) {
        final screen = entry.type == EntryType.morning
            ? MorningEntryScreen(existing: entry)
            : EveningEntryScreen(existing: entry);
        return FadeTransition(opacity: animation, child: screen);
      },
      transitionDuration: const Duration(milliseconds: 300),
    );
    Navigator.push(context, route);
  }

  void _confirmDelete(BuildContext context, JournalEntry entry) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar reflexión'),
        content:
            const Text('¿Estás seguro de que quieres eliminar esta entrada?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              context.read<JournalProvider>().remove(entry.id);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Reflexión eliminada.')),
              );
            },
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Accordion tile per day
// ---------------------------------------------------------------------------

class _DayAccordion extends StatefulWidget {
  final DateTime day;
  final List<JournalEntry> entries;
  final bool initiallyExpanded;
  final void Function(JournalEntry) onDelete;
  final void Function(JournalEntry) onEdit;

  const _DayAccordion({
    required this.day,
    required this.entries,
    required this.initiallyExpanded,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  State<_DayAccordion> createState() => _DayAccordionState();
}

class _DayAccordionState extends State<_DayAccordion>
    with SingleTickerProviderStateMixin {
  late bool _expanded;
  late AnimationController _controller;
  late Animation<double> _heightFactor;
  late Animation<double> _iconTurns;

  @override
  void initState() {
    super.initState();
    _expanded = widget.initiallyExpanded;
    _controller = AnimationController(
      duration: const Duration(milliseconds: 250),
      vsync: this,
    );
    _heightFactor = _controller.drive(CurveTween(curve: Curves.easeInOut));
    _iconTurns = _controller.drive(
      Tween(begin: 0.0, end: 0.5).chain(CurveTween(curve: Curves.easeInOut)),
    );
    if (_expanded) _controller.value = 1.0;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() {
      _expanded = !_expanded;
      if (_expanded) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    });
  }

  String _dayLabel(DateTime day) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    if (day == today) return 'Hoy';
    if (day == yesterday) return 'Ayer';
    return DateFormat("EEEE d 'de' MMMM, yyyy", 'es').format(day);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final morningEntries =
        widget.entries.where((e) => e.type == EntryType.morning).toList();
    final eveningEntries =
        widget.entries.where((e) => e.type == EntryType.evening).toList();
    final hasMorning = morningEntries.isNotEmpty;
    final hasEvening = eveningEntries.isNotEmpty;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // Header – tappable
          InkWell(
            onTap: _toggle,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color:
                          theme.colorScheme.tertiary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        '${widget.day.day}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.tertiary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _dayLabel(widget.day),
                          style: theme.textTheme.titleSmall,
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            if (hasMorning) ...[
                              Icon(Icons.wb_sunny_outlined,
                                  size: 12,
                                  color: theme.colorScheme.tertiary),
                              const SizedBox(width: 3),
                              Text(
                                'Mañana',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.secondary,
                                ),
                              ),
                            ],
                            if (hasMorning && hasEvening)
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 6),
                                child: Text('·',
                                    style: TextStyle(
                                        color: theme.colorScheme.secondary)),
                              ),
                            if (hasEvening) ...[
                              Icon(Icons.nightlight_outlined,
                                  size: 12,
                                  color: theme.colorScheme.tertiary),
                              const SizedBox(width: 3),
                              Text(
                                'Noche',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.secondary,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  RotationTransition(
                    turns: _iconTurns,
                    child: Icon(Icons.expand_more,
                        color: theme.colorScheme.secondary),
                  ),
                ],
              ),
            ),
          ),

          // Expandable content
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) => ClipRect(
              child: Align(
                alignment: Alignment.topCenter,
                heightFactor: _heightFactor.value,
                child: child,
              ),
            ),
            child: Column(
              children: [
                Divider(
                    height: 1,
                    color: theme.colorScheme.surfaceContainerHighest),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      if (hasMorning)
                        ...morningEntries.map((e) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: _EntryCard(
                                entry: e,
                                onDelete: () => widget.onDelete(e),
                                onEdit: () => widget.onEdit(e),
                              ),
                            )),
                      if (hasEvening)
                        ...eveningEntries.map((e) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: _EntryCard(
                                entry: e,
                                onDelete: () => widget.onDelete(e),
                                onEdit: () => widget.onEdit(e),
                              ),
                            )),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Individual entry card inside the accordion
// ---------------------------------------------------------------------------

class _EntryCard extends StatelessWidget {
  final JournalEntry entry;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const _EntryCard({
    required this.entry,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isMorning = entry.type == EntryType.morning;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: theme.colorScheme.surfaceContainerHighest,
          width: 0.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isMorning
                    ? Icons.wb_sunny_outlined
                    : Icons.nightlight_outlined,
                size: 16,
                color: theme.colorScheme.tertiary,
              ),
              const SizedBox(width: 6),
              Text(
                isMorning ? 'Praemeditatio Malorum' : 'Examen de Conciencia',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.tertiary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Text(
                DateFormat('HH:mm').format(entry.date),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.secondary,
                ),
              ),
              const SizedBox(width: 2),
              SizedBox(
                width: 28,
                height: 28,
                child: IconButton(
                  icon: Icon(Icons.edit_outlined,
                      size: 16, color: theme.colorScheme.tertiary),
                  onPressed: onEdit,
                  padding: EdgeInsets.zero,
                  tooltip: 'Editar',
                ),
              ),
              SizedBox(
                width: 28,
                height: 28,
                child: IconButton(
                  icon: Icon(Icons.delete_outline,
                      size: 16, color: theme.colorScheme.secondary),
                  onPressed: onDelete,
                  padding: EdgeInsets.zero,
                  tooltip: 'Eliminar',
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (isMorning && entry.morningReflection != null)
            Text(entry.morningReflection!,
                style: theme.textTheme.bodyMedium?.copyWith(height: 1.5)),
          if (!isMorning) ...[
            if (entry.whatWentWell?.isNotEmpty == true)
              _SectionText(
                icon: Icons.thumb_up_outlined,
                label: 'Bien',
                text: entry.whatWentWell!,
              ),
            if (entry.whatWentWrong?.isNotEmpty == true)
              _SectionText(
                icon: Icons.thumb_down_outlined,
                label: 'Mal',
                text: entry.whatWentWrong!,
              ),
            if (entry.improvement?.isNotEmpty == true)
              _SectionText(
                icon: Icons.trending_up,
                label: 'Mejorar',
                text: entry.improvement!,
              ),
          ],
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  entry.withinMyControl
                      ? Icons.adjust
                      : Icons.circle_outlined,
                  size: 12,
                  color: theme.colorScheme.secondary,
                ),
                const SizedBox(width: 4),
                Text(
                  entry.withinMyControl
                      ? 'Bajo mi control'
                      : 'Fuera de mi control',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.secondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------

class _SectionText extends StatelessWidget {
  final IconData icon;
  final String label;
  final String text;

  const _SectionText({
    required this.icon,
    required this.label,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 15, color: theme.colorScheme.tertiary),
          const SizedBox(width: 6),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
                children: [
                  TextSpan(
                    text: '$label: ',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  TextSpan(text: text),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
