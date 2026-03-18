import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/journal_entry.dart';
import '../providers/journal_provider.dart';
import '../widgets/control_switch.dart';

class MorningEntryScreen extends StatefulWidget {
  final JournalEntry? existing;

  const MorningEntryScreen({super.key, this.existing});

  @override
  State<MorningEntryScreen> createState() => _MorningEntryScreenState();
}

class _MorningEntryScreenState extends State<MorningEntryScreen> {
  final _controller = TextEditingController();
  bool _withinControl = true;
  bool _saving = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      _controller.text = widget.existing!.morningReflection ?? '';
      _withinControl = widget.existing!.withinMyControl;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Escribe tu reflexión antes de guardar.')),
      );
      return;
    }

    setState(() => _saving = true);
    final provider = context.read<JournalProvider>();

    if (_isEditing) {
      final updated = widget.existing!.copyWith(
        morningReflection: text,
        withinMyControl: _withinControl,
      );
      await provider.update(updated);
    } else {
      final entry = JournalEntry(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        date: DateTime.now(),
        type: EntryType.morning,
        morningReflection: text,
        withinMyControl: _withinControl,
      );
      await provider.add(entry);
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isEditing
              ? 'Reflexión actualizada.'
              : 'Reflexión matutina guardada.'),
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'EDITAR REFLEXIÓN' : 'PRAEMEDITATIO MALORUM'),
      ),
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
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.tertiary
                            .withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          Icon(Icons.wb_sunny_outlined,
                              size: 28, color: theme.colorScheme.tertiary),
                          const SizedBox(height: 12),
                          Text(
                            '¿Qué retos enfrentaré hoy y cómo responderé con virtud?',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontStyle: FontStyle.italic,
                              color: theme.colorScheme.tertiary,
                              height: 1.4,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    TextField(
                      controller: _controller,
                      maxLines: 10,
                      autofocus: !_isEditing,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        hintText:
                            'Reflexiona sobre los obstáculos del día y cómo enfrentarlos con sabiduría...',
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ControlSwitch(
                      withinMyControl: _withinControl,
                      onChanged: (v) => setState(() => _withinControl = v),
                    ),
                    const SizedBox(height: 28),
                    FilledButton.icon(
                      onPressed: _saving ? null : _save,
                      icon: _saving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white),
                            )
                          : Icon(_isEditing ? Icons.save : Icons.check),
                      label: Text(_saving
                          ? 'Guardando...'
                          : _isEditing
                              ? 'Actualizar reflexión'
                              : 'Guardar reflexión'),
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
}
