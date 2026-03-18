import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/journal_provider.dart';
import '../providers/theme_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeProvider = context.watch<ThemeProvider>();
    final journalProvider = context.watch<JournalProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('AJUSTES')),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > 720;
          final padding = isWide ? 32.0 : 20.0;

          return SingleChildScrollView(
            padding: EdgeInsets.all(padding),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'APARIENCIA',
                      style: theme.textTheme.labelSmall?.copyWith(
                        letterSpacing: 2,
                        color: theme.colorScheme.secondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Card(
                      child: SwitchListTile.adaptive(
                        title: Text('Modo oscuro',
                            style: theme.textTheme.bodyLarge),
                        subtitle: Text(
                          themeProvider.isDark
                              ? 'Tema oscuro activo'
                              : 'Tema claro activo',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.secondary,
                          ),
                        ),
                        secondary: Icon(
                          themeProvider.isDark
                              ? Icons.dark_mode
                              : Icons.light_mode,
                          color: theme.colorScheme.tertiary,
                        ),
                        value: themeProvider.isDark,
                        onChanged: (_) => themeProvider.toggle(),
                      ),
                    ),
                    const SizedBox(height: 32),
                    Text(
                      'DATOS',
                      style: theme.textTheme.labelSmall?.copyWith(
                        letterSpacing: 2,
                        color: theme.colorScheme.secondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Card(
                      child: ListTile(
                        leading: Icon(Icons.auto_stories,
                            color: theme.colorScheme.tertiary),
                        title: Text('Reflexiones guardadas',
                            style: theme.textTheme.bodyLarge),
                        trailing: Text(
                          '${journalProvider.entries.length}',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: theme.colorScheme.tertiary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Card(
                      child: ListTile(
                        leading: Icon(Icons.delete_forever,
                            color: theme.colorScheme.error),
                        title: Text('Borrar todos los datos',
                            style: theme.textTheme.bodyLarge),
                        subtitle: Text(
                          'Esta acción no se puede deshacer',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.secondary,
                          ),
                        ),
                        onTap: () => _confirmClear(context),
                      ),
                    ),
                    const SizedBox(height: 32),
                    Text(
                      'ACERCA DE',
                      style: theme.textTheme.labelSmall?.copyWith(
                        letterSpacing: 2,
                        color: theme.colorScheme.secondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Memento Mori',
                                style: theme.textTheme.titleMedium),
                            const SizedBox(height: 4),
                            Text(
                              'Diario Estoico v2.0.0 — Vaporwave Edition',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.secondary,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              '"Recuerda que morirás" — Este diario te ayuda a vivir cada día con intención, reflexionando sobre tus acciones a la luz de la filosofía estoica.',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                height: 1.5,
                                fontStyle: FontStyle.italic,
                                color: theme.colorScheme.secondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _confirmClear(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Borrar todos los datos'),
        content: const Text(
          '¿Estás seguro? Se eliminarán todas tus reflexiones. Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              final provider = context.read<JournalProvider>();
              final entries = provider.entries.toList();
              for (final e in entries) {
                await provider.remove(e.id);
              }
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Datos eliminados.')),
                );
              }
            },
            child: const Text('Borrar todo'),
          ),
        ],
      ),
    );
  }
}
