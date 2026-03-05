import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../utils/app_router.dart';
import '../providers.dart';
import '../widgets/animated_weather_icon.dart';
import '../widgets/glass_panel.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 2), () {
      if (mounted) {
        Navigator.of(context).pushReplacementNamed(AppRouter.home);
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? const <Color>[Color(0xFF0A1020), Color(0xFF1B2250), Color(0xFF3C2E7A)]
                : const <Color>[Color(0xFF6BBEFF), Color(0xFF8A9EFF), Color(0xFFA280FF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: <Widget>[
              const Positioned(
                top: 30,
                left: -50,
                child: _GlowCircle(size: 180),
              ),
              const Positioned(
                bottom: -50,
                right: -30,
                child: _GlowCircle(size: 220),
              ),
              Center(
                child: GlassPanel(
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 30),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const AnimatedWeatherIcon(iconCode: '01d', size: 74),
                      const SizedBox(height: 14),
                      Text(
                        'Global Weather',
                        style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Chargement de votre tableau meteo mondial',
                        textAlign: TextAlign.center,
                        style: text.bodyMedium,
                      ),
                      const SizedBox(height: 18),
                      const _PulseLoader(),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: IconButton(
                  tooltip: 'Changer le theme',
                  onPressed: () => ref.read(themeModeProvider.notifier).toggleTheme(),
                  icon: Icon(
                    Theme.of(context).brightness == Brightness.dark ? Icons.light_mode : Icons.dark_mode,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PulseLoader extends StatefulWidget {
  const _PulseLoader();

  @override
  State<_PulseLoader> createState() => _PulseLoaderState();
}

class _PulseLoaderState extends State<_PulseLoader> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, _) {
        final double value = Curves.easeInOut.transform(_controller.value);
        return Transform.scale(
          scale: 0.9 + (value * 0.25),
          child: Opacity(
            opacity: 0.6 + (value * 0.4),
            child: const Icon(Icons.blur_circular_rounded, size: 28),
          ),
        );
      },
    );
  }
}

class _GlowCircle extends StatelessWidget {
  const _GlowCircle({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: SweepGradient(
          colors: const <Color>[Color(0xAA7FDBFF), Color(0xAA8D8BFF), Color(0xAA7FDBFF)],
          transform: GradientRotation(math.pi / 5),
        ),
      ),
    );
  }
}
