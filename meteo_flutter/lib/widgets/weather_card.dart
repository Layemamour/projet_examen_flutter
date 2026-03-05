import 'package:flutter/material.dart';

import '../models/weather.dart';
import 'animated_weather_icon.dart';
import 'bouncy_tap.dart';

class WeatherCard extends StatelessWidget {
  const WeatherCard({
    super.key,
    required this.weather,
    required this.onTap,
  });

  final Weather weather;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return BouncyTap(
      onTap: onTap,
      child: Card(
        elevation: 0,
        shadowColor: colors.shadow.withValues(alpha: 0.18),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      weather.cityName,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text('Temperature: ${weather.temperature.toStringAsFixed(1)} °C'),
                    Text('Description: ${weather.description}'),
                    Text('Humidite: ${weather.humidity}%'),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              AnimatedWeatherIcon(iconCode: weather.iconCode, size: 52),
            ],
          ),
        ),
      ),
    );
  }
}
