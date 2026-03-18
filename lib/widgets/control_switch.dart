import 'package:flutter/material.dart';

class ControlSwitch extends StatelessWidget {
  final bool withinMyControl;
  final ValueChanged<bool> onChanged;

  const ControlSwitch({
    super.key,
    required this.withinMyControl,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.surfaceContainerHighest,
          width: 0.5,
        ),
      ),
      child: Row(
        children: [
          Icon(
            withinMyControl ? Icons.adjust : Icons.circle_outlined,
            size: 20,
            color: theme.colorScheme.tertiary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'DICOTOMÍA DEL CONTROL',
                  style: theme.textTheme.labelSmall?.copyWith(
                    letterSpacing: 2,
                    color: theme.colorScheme.secondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  withinMyControl ? 'Bajo mi control' : 'Fuera de mi control',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: withinMyControl
                        ? theme.colorScheme.tertiary
                        : theme.colorScheme.secondary,
                  ),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: withinMyControl,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
