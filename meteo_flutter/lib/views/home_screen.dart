import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../utils/app_router.dart';
import '../providers.dart';
import '../widgets/animated_weather_icon.dart';
import '../widgets/fade_in_slide.dart';
import '../widgets/glass_panel.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final ThemeMode mode = ref.watch(themeModeProvider);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: <Widget>[
          IconButton(
            tooltip: 'Changer le theme',
            onPressed: () => ref.read(themeModeProvider.notifier).toggleTheme(),
            icon: Icon(_themeIcon(mode)),
          ),
        ],
      ),
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? const <Color>[Color(0xFF070B17), Color(0xFF192246), Color(0xFF2B2169)]
                : const <Color>[Color(0xFF68C3FF), Color(0xFF82A9FF), Color(0xFF987CFD)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: FadeInSlide(
                  child: GlassPanel(
                    padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 30),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const AnimatedWeatherIcon(iconCode: '02d', size: 86),
                        const SizedBox(height: 18),
                        Text(
                          'Application Meteo Mondiale',
                          textAlign: TextAlign.center,
                          style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'BIENVENU DANS L\'APPLICATION METEO MONDIALE',
                          textAlign: TextAlign.center,
                          style: text.bodyLarge,
                        ),
                        const SizedBox(height: 24),
                        FilledButton.icon(
                          onPressed: () {
                            Navigator.of(this.context).pushNamed(AppRouter.weather);
                          },
                          icon: const Icon(Icons.wb_sunny_outlined),
                          label: const Text('Explorer la meteo'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  IconData _themeIcon(ThemeMode mode) {
    if (mode == ThemeMode.system) {
      return Icons.brightness_auto;
    }
    if (mode == ThemeMode.dark) {
      return Icons.dark_mode;
    }
    return Icons.light_mode;
  }
}
