import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class AnimatedWeatherIcon extends StatefulWidget {
  const AnimatedWeatherIcon({
    super.key,
    required this.iconCode,
    this.size = 64,
  });

  final String iconCode;
  final double size;

  @override
  State<AnimatedWeatherIcon> createState() => _AnimatedWeatherIconState();
}

class _AnimatedWeatherIconState extends State<AnimatedWeatherIcon> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final _WeatherIconType type = _WeatherIconType.fromCode(widget.iconCode);
    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, _) {
        final double t = _controller.value;
        final double bob = math.sin(t * 2 * math.pi) * 3;
        final double turn = type == _WeatherIconType.clear ? t * 0.08 : 0;
        return Transform.translate(
          offset: Offset(0, bob),
          child: Transform.rotate(
            angle: turn * 2 * math.pi,
            child: SvgPicture.string(
              type.svg,
              width: widget.size,
              height: widget.size,
            ),
          ),
        );
      },
    );
  }
}

enum _WeatherIconType {
  clear,
  clouds,
  rain,
  storm,
  snow,
  mist;

  static _WeatherIconType fromCode(String code) {
    final String id = code.isNotEmpty ? code.substring(0, 2) : '01';
    switch (id) {
      case '01':
        return _WeatherIconType.clear;
      case '02':
      case '03':
      case '04':
        return _WeatherIconType.clouds;
      case '09':
      case '10':
        return _WeatherIconType.rain;
      case '11':
        return _WeatherIconType.storm;
      case '13':
        return _WeatherIconType.snow;
      default:
        return _WeatherIconType.mist;
    }
  }
}

extension on _WeatherIconType {
  String get svg {
    switch (this) {
      case _WeatherIconType.clear:
        return '''
<svg viewBox="0 0 64 64" xmlns="http://www.w3.org/2000/svg">
<circle cx="32" cy="32" r="13" fill="#FFD54A"/>
<g stroke="#FFD54A" stroke-width="4" stroke-linecap="round">
<line x1="32" y1="6" x2="32" y2="15"/><line x1="32" y1="49" x2="32" y2="58"/>
<line x1="6" y1="32" x2="15" y2="32"/><line x1="49" y1="32" x2="58" y2="32"/>
<line x1="13" y1="13" x2="19" y2="19"/><line x1="45" y1="45" x2="51" y2="51"/>
<line x1="13" y1="51" x2="19" y2="45"/><line x1="45" y1="19" x2="51" y2="13"/>
</g></svg>''';
      case _WeatherIconType.clouds:
        return '''
<svg viewBox="0 0 64 64" xmlns="http://www.w3.org/2000/svg">
<path d="M19 45h27c7 0 12-5 12-11s-5-11-12-11h-1C42 16 36 12 29 12c-9 0-16 7-16 16v1C8 30 4 34 4 39s4 6 9 6h6z" fill="#DCE8FF"/>
</svg>''';
      case _WeatherIconType.rain:
        return '''
<svg viewBox="0 0 64 64" xmlns="http://www.w3.org/2000/svg">
<path d="M15 37h31c6 0 11-4 11-10s-5-10-11-10h-1C42 12 37 9 31 9c-8 0-14 6-14 14-6 1-10 6-10 11s4 3 8 3z" fill="#DCE8FF"/>
<g stroke="#59A9FF" stroke-width="4" stroke-linecap="round">
<line x1="21" y1="43" x2="18" y2="54"/><line x1="32" y1="43" x2="29" y2="54"/><line x1="43" y1="43" x2="40" y2="54"/>
</g></svg>''';
      case _WeatherIconType.storm:
        return '''
<svg viewBox="0 0 64 64" xmlns="http://www.w3.org/2000/svg">
<path d="M15 37h31c6 0 11-4 11-10s-5-10-11-10h-1C42 12 37 9 31 9c-8 0-14 6-14 14-6 1-10 6-10 11s4 3 8 3z" fill="#CBD6F0"/>
<path d="M34 37h-9l4 8h-6l8 12-2-9h6z" fill="#FFD54A"/>
</svg>''';
      case _WeatherIconType.snow:
        return '''
<svg viewBox="0 0 64 64" xmlns="http://www.w3.org/2000/svg">
<path d="M15 37h31c6 0 11-4 11-10s-5-10-11-10h-1C42 12 37 9 31 9c-8 0-14 6-14 14-6 1-10 6-10 11s4 3 8 3z" fill="#E7F1FF"/>
<g stroke="#A9CBFF" stroke-width="3" stroke-linecap="round">
<line x1="23" y1="44" x2="23" y2="54"/><line x1="18" y1="49" x2="28" y2="49"/>
<line x1="39" y1="44" x2="39" y2="54"/><line x1="34" y1="49" x2="44" y2="49"/>
</g></svg>''';
      case _WeatherIconType.mist:
        return '''
<svg viewBox="0 0 64 64" xmlns="http://www.w3.org/2000/svg">
<g stroke="#C8D4EE" stroke-width="5" stroke-linecap="round">
<line x1="10" y1="22" x2="54" y2="22"/><line x1="6" y1="32" x2="58" y2="32"/><line x1="12" y1="42" x2="52" y2="42"/>
</g></svg>''';
    }
  }
}
