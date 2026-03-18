import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'home_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;

  static const _pages = [
    _PageData(
      icon: Icons.auto_stories,
      title: 'Memento Mori',
      subtitle: 'Recuerda que morirás',
      body:
          'Esta app es tu compañero diario para la práctica estoica. Reflexiona cada mañana y cada noche, como lo hacían Marco Aurelio, Séneca y Epicteto.',
    ),
    _PageData(
      icon: Icons.wb_sunny_outlined,
      title: 'Praemeditatio Malorum',
      subtitle: 'Reflexión matutina',
      body:
          'Cada mañana, anticipa los retos del día. Prepárate mentalmente para responder con virtud ante cualquier obstáculo.',
    ),
    _PageData(
      icon: Icons.nightlight_outlined,
      title: 'Examen de Conciencia',
      subtitle: 'Reflexión nocturna',
      body:
          'Cada noche, revisa tu día con honestidad. ¿Qué hiciste bien? ¿Qué hiciste mal? ¿Qué puedes mejorar?',
    ),
    _PageData(
      icon: Icons.adjust,
      title: 'Dicotomía del Control',
      subtitle: 'Lo que depende de ti',
      body:
          'Clasifica cada situación: ¿estaba bajo tu control o no? Con el tiempo, aprenderás a enfocar tu energía solo en lo que puedes cambiar.',
    ),
  ];

  Future<void> _finish() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_done', true);
    if (mounted) {
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (_, a, __) =>
              FadeTransition(opacity: a, child: const HomeScreen()),
          transitionDuration: const Duration(milliseconds: 500),
        ),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLast = _page == _pages.length - 1;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth > 720;

            return Column(
              children: [
                // Skip button
                Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: TextButton(
                      onPressed: _finish,
                      child: Text(
                        'Saltar',
                        style: TextStyle(color: theme.colorScheme.secondary),
                      ),
                    ),
                  ),
                ),

                // Pages
                Expanded(
                  child: PageView.builder(
                    controller: _controller,
                    itemCount: _pages.length,
                    onPageChanged: (i) => setState(() => _page = i),
                    itemBuilder: (context, i) {
                      final p = _pages[i];
                      return Center(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: isWide ? 500 : double.infinity,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 32),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 80,
                                  height: 80,
                                  decoration: BoxDecoration(
                                    color: theme.colorScheme.tertiary
                                        .withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Icon(p.icon,
                                      size: 36,
                                      color: theme.colorScheme.tertiary),
                                ),
                                const SizedBox(height: 32),
                                Text(
                                  p.title,
                                  style:
                                      theme.textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  p.subtitle,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    color: theme.colorScheme.tertiary,
                                    fontStyle: FontStyle.italic,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 24),
                                Text(
                                  p.body,
                                  style: theme.textTheme.bodyLarge?.copyWith(
                                    height: 1.6,
                                    color: theme.colorScheme.secondary,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // Dots + button
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Dots
                      Row(
                        children: List.generate(
                          _pages.length,
                          (i) => AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            margin: const EdgeInsets.only(right: 8),
                            width: i == _page ? 24 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: i == _page
                                  ? theme.colorScheme.tertiary
                                  : theme.colorScheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ),
                      // Button
                      FilledButton(
                        onPressed: isLast
                            ? _finish
                            : () => _controller.nextPage(
                                  duration: const Duration(milliseconds: 400),
                                  curve: Curves.easeInOut,
                                ),
                        child: Text(isLast ? 'Comenzar' : 'Siguiente'),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _PageData {
  final IconData icon;
  final String title;
  final String subtitle;
  final String body;

  const _PageData({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.body,
  });
}
