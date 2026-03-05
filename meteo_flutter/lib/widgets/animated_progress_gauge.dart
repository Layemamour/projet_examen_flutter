import 'dart:math' as math;

import 'package:flutter/material.dart';

class AnimatedProgressGauge extends StatelessWidget {
  const AnimatedProgressGauge({
    super.key,
    required this.progress,
    required this.message,
    this.onRestart,
    this.restartLabel,
  });

  final double progress;
  final String message;
  final VoidCallback? onRestart;
  final String? restartLabel;

  @override
  Widget build(BuildContext context) {
    final int percent = (progress * 100).round();
    final Color gaugeColor = _colorFor(progress);
    final bool showRestart = onRestart != null && progress >= 1.0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: progress),
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeOutCubic,
          builder: (context, double value, child) {
            return CustomPaint(
              painter: _GaugePainter(progress: value, color: gaugeColor),
              child: SizedBox(
                width: 220,
                height: 220,
                child: Center(
                  child: Text(
                    '$percent%',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: gaugeColor,
                        ),
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 20),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: showRestart
              ? FilledButton(
                  key: const ValueKey<String>('restart'),
                  onPressed: onRestart,
                  child: Text(restartLabel ?? 'Recommencer'),
                )
              : Text(
                  message,
                  key: const ValueKey<String>('message'),
                  textAlign: TextAlign.center,
                ),
        ),
      ],
    );
  }

  Color _colorFor(double value) {
    if (value < 0.4) {
      return const Color(0xFF6FC4FF);
    }
    if (value < 0.75) {
      return const Color(0xFF7E96FF);
    }
    return const Color(0xFFA979FF);
  }
}

class _GaugePainter extends CustomPainter {
  _GaugePainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint background = Paint()
      ..color = Colors.white.withValues(alpha: 0.2)
      ..strokeWidth = 13
      ..style = PaintingStyle.stroke;
    final Paint foreground = Paint()
      ..color = color
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 13
      ..style = PaintingStyle.stroke;

    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = (size.width - 28) / 2;
    final Paint glow = Paint()
      ..color = color.withValues(alpha: 0.22)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16);
    canvas.drawCircle(center, radius, background);
    canvas.drawCircle(center, radius, glow);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      foreground,
    );
  }

  @override
  bool shouldRepaint(covariant _GaugePainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}
