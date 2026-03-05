import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/weather.dart';
import '../widgets/animated_weather_icon.dart';
import '../widgets/fade_in_slide.dart';
import '../widgets/glass_panel.dart';

class CityDetailsScreen extends StatelessWidget {
  const CityDetailsScreen({super.key, required this.weather});

  final Weather weather;

  @override
  Widget build(BuildContext context) {
    final LatLng position = LatLng(weather.lat, weather.lon);
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(title: Text(weather.cityName)),
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? const <Color>[Color(0xFF070B17), Color(0xFF162244), Color(0xFF261B61)]
                : const <Color>[Color(0xFF6DC8FF), Color(0xFF8EA5FF), Color(0xFF9A81FF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            FadeInSlide(
              child: GlassPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            weather.cityName,
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                        AnimatedWeatherIcon(iconCode: weather.iconCode),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text('Temperature: ${weather.temperature.toStringAsFixed(1)} °C'),
                    Text('Description: ${weather.description}'),
                    Text('Pression: ${weather.pressure} hPa'),
                    Text('Humidite: ${weather.humidity}%'),
                    Text('Vitesse du vent: ${weather.windSpeed.toStringAsFixed(1)} m/s'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            FadeInSlide(
              delay: const Duration(milliseconds: 90),
              child: SizedBox(
                height: 320,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Stack(
                    fit: StackFit.expand,
                    children: <Widget>[
                      FlutterMap(
                        options: MapOptions(
                          initialCenter: position,
                          initialZoom: 11,
                        ),
                        children: <Widget>[
                          TileLayer(
                            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                            userAgentPackageName: 'com.example.meteo_flutter',
                          ),
                          MarkerLayer(
                            markers: <Marker>[
                              Marker(
                                point: position,
                                width: 50,
                                height: 50,
                                child: const Icon(Icons.location_pin, color: Color(0xFF9B6DFF), size: 42),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: <Color>[
                              const Color(0xFF5FC0FF).withValues(alpha: 0.16),
                              const Color(0xFF8D79FF).withValues(alpha: 0.26),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            FadeInSlide(
              delay: const Duration(milliseconds: 150),
              child: FilledButton.icon(
                onPressed: () => _openGoogleMaps(position),
                icon: const Icon(Icons.map),
                label: const Text('Ouvrir dans Google Maps'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openGoogleMaps(LatLng position) async {
    final Uri uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${position.latitude},${position.longitude}',
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
