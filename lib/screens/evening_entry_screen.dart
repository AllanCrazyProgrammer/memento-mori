import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/journal_entry.dart';
import '../providers/journal_provider.dart';
import '../widgets/control_switch.dart';

class EveningEntryScreen extends StatefulWidget {
  final JournalEntry? existing;

  const EveningEntryScreen({super.key, this.existing});

  @override
  State<EveningEntryScreen> createState() => _EveningEntryScreenState();
}

class _EveningEntryScreenState extends State<EveningEntryScreen> {
  final _wellCtrl = TextEditingController();
  final _wrongCtrl = TextEditingController();
  final _improveCtrl = TextEditingController();
  bool _withinControl = true;
  bool _saving = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      _wellCtrl.text = widget.existing!.whatWentWell ?? '';
      _wrongCtrl.text = widget.existing!.whatWentWrong ?? '';
      _improveCtrl.text = widget.existing!.improvement ?? '';
      _withinControl = widget.existing!.withinMyControl;
    }
  }

  @override
  void dispose() {
    _wellCtrl.dispose();
    _wrongCtrl.dispose();
    _improveCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_wellCtrl.text.trim().isEmpty &&
        _wrongCtrl.text.trim().isEmpty &&
        _improveCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Completa al menos un campo antes de guardar.')),
      );
      return;
    }

    setState(() => _saving = true);
    final provider = context.read<JournalProvider>();

    if (_isEditing) {
      final updated = widget.existing!.copyWith(
        whatWentWell: _wellCtrl.text.trim(),
        whatWentWrong: _wrongCtrl.text.trim(),
        improvement: _improveCtrl.text.trim(),
        withinMyControl: _withinControl,
      );
      await provider.update(updated);
    } else {
      final entry = JournalEntry(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        date: DateTime.now(),
        type: EntryType.evening,
        whatWentWell: _wellCtrl.text.trim(),
        whatWentWrong: _wrongCtrl.text.trim(),
        improvement: _improveCtrl.text.trim(),
        withinMyControl: _withinControl,
      );
      await provider.add(entry);
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isEditing
              ? 'Reflexión actualizada.'
              : 'Reflexión nocturna guardada.'),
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
        title: Text(_isEditing ? 'EDITAR REFLEXIÓN' : 'EXAMEN DE CONCIENCIA'),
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
                          Icon(Icons.nightlight_outlined,
                              size: 28, color: theme.colorScheme.tertiary),
                          const SizedBox(height: 12),
                          Text(
                            'Revisa tu día con honestidad y compasión.',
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
                    _ReflectionField(
                      icon: Icons.thumb_up_outlined,
                      label: '¿Qué hice bien?',
                      controller: _wellCtrl,
                      hint:
                          'Acciones virtuosas, decisiones sabias, momentos de templanza...',
                    ),
                    const SizedBox(height: 16),
                    _ReflectionField(
                      icon: Icons.thumb_down_outlined,
                      label: '¿Qué hice mal?',
                      controller: _wrongCtrl,
                      hint:
                          'Reacciones impulsivas, vicios, oportunidades perdidas...',
                    ),
                    const SizedBox(height: 16),
                    _ReflectionField(
                      icon: Icons.trending_up,
                      label: '¿Qué puedo mejorar?',
                      controller: _improveCtrl,
                      hint:
                          'Hábitos a cultivar, respuestas más virtuosas, prioridades...',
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

class _ReflectionField extends StatelessWidget {
  final IconData icon;
  final String label;
  final TextEditingController controller;
  final String hint;

  const _ReflectionField({
    required this.icon,
    required this.label,
    required this.controller,
    required this.hint,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: theme.colorScheme.tertiary),
            const SizedBox(width: 8),
            Text(label, style: theme.textTheme.titleSmall),
          ],
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: 4,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(hintText: hint),
        ),
      ],
    );
  }
}
