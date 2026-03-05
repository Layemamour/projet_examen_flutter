import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../models/weather.dart';
import '../providers.dart';
import '../utils/app_router.dart';
import '../utils/date_helper.dart';
import '../viewmodels/weather_state.dart';
import '../widgets/animated_progress_gauge.dart';
import '../widgets/animated_weather_icon.dart';
import '../widgets/fade_in_slide.dart';
import '../widgets/glass_panel.dart';
import '../widgets/weather_data_table.dart';

class WeatherScreen extends ConsumerStatefulWidget {
  const WeatherScreen({super.key});

  @override
  ConsumerState<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends ConsumerState<WeatherScreen> {
  String _search = '';
  String _selectedCountry = 'Tous';
  String? _selectedCity;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(weatherViewModelProvider.notifier).startLoading();
    });
  }

  @override
  Widget build(BuildContext context) {
    final WeatherState state = ref.watch(weatherViewModelProvider);
    final ThemeMode mode = ref.watch(themeModeProvider);
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Meteo Mondiale'),
        leading: IconButton(
          onPressed: () {
            Navigator.of(this.context).pushNamedAndRemoveUntil(
              AppRouter.home,
              (Route<dynamic> route) => false,
            );
          },
          icon: const Icon(Icons.arrow_back),
        ),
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
                ? const <Color>[Color(0xFF070B17), Color(0xFF162244), Color(0xFF261B61)]
                : const <Color>[Color(0xFF6DC8FF), Color(0xFF8EA5FF), Color(0xFF9A81FF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 450),
          switchInCurve: Curves.easeOutCubic,
          child: _buildBody(context, state),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, WeatherState state) {
    if (state.hasError) {
      return Center(
        key: const ValueKey<String>('error'),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: GlassPanel(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Icon(Icons.warning_rounded, size: 42, color: Color(0xFFFF8B8B)),
                const SizedBox(height: 10),
                Text(
                  state.errorMessage,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => ref.read(weatherViewModelProvider.notifier).retry(),
                  child: const Text('Reessayer'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (state.isLoading || state.status == LoadStatus.idle) {
      return Center(
        key: const ValueKey<String>('loading'),
        child: GlassPanel(
          child: AnimatedProgressGauge(
            progress: state.progress,
            message: state.message,
          ),
        ),
      );
    }

    final List<Weather> filtered = _filteredWeather(state.weatherList);
    final Weather? selected = _selectedWeather(filtered);

    return RefreshIndicator(
      key: const ValueKey<String>('dashboard'),
      onRefresh: () => ref.read(weatherViewModelProvider.notifier).refreshAll(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: <Widget>[
          FadeInSlide(
            child: GlassPanel(
              child: Center(
                child: AnimatedProgressGauge(
                  progress: 1,
                  message: state.message,
                  onRestart: () => ref.read(weatherViewModelProvider.notifier).restart(),
                  restartLabel: 'Recommencer',
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          FadeInSlide(
            child: _buildSearchSection(state.weatherList),
          ),
          const SizedBox(height: 14),
          if (selected != null) ...<Widget>[
            FadeInSlide(
              delay: const Duration(milliseconds: 80),
              child: _CurrentWeatherCard(
                weather: selected,
                fromCache: state.fromCache,
                lastUpdated: state.lastUpdated,
                onOpenDetails: () {
                  Navigator.of(this.context).pushNamed(
                    AppRouter.details,
                    arguments: selected,
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
            FadeInSlide(
              delay: const Duration(milliseconds: 130),
              child: _MapPreview(weather: selected),
            ),
            const SizedBox(height: 14),
            FadeInSlide(
              delay: const Duration(milliseconds: 190),
              child: _HourlyForecast(weather: selected),
            ),
            const SizedBox(height: 14),
            FadeInSlide(
              delay: const Duration(milliseconds: 240),
              child: _WeeklyForecast(weather: selected),
            ),
            const SizedBox(height: 14),
          ],
          FadeInSlide(
            delay: const Duration(milliseconds: 280),
            child: GlassPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Villes suivies',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  WeatherDataTable(
                    weatherList: filtered,
                    onCityTap: (Weather weather) {
                      Navigator.of(this.context).pushNamed(
                        AppRouter.details,
                        arguments: weather,
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchSection(List<Weather> source) {
    final List<String> countries = <String>{for (final Weather weather in source) _countryForCity(weather.cityName)}.toList()
      ..sort();
    final List<String> options = <String>['Tous', 'Monde', ...countries.where((String c) => c != 'Monde')];
    if (!options.contains(_selectedCountry)) {
      _selectedCountry = 'Tous';
    }

    return GlassPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Recherche par pays',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          TextField(
            onChanged: (String value) {
              setState(() {
                _search = value.trim().toLowerCase();
                _selectedCity = null;
              });
            },
            decoration: const InputDecoration(
              hintText: 'Rechercher une ville ou un pays',
              prefixIcon: Icon(Icons.search),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: options
                .map(
                  (String country) => ChoiceChip(
                    label: Text(country),
                    selected: _selectedCountry == country,
                    onSelected: (_) => setState(() => _selectedCountry = country),
                  ),
                )
                .toList(growable: false),
          ),
        ],
      ),
    );
  }

  List<Weather> _filteredWeather(List<Weather> source) {
    final List<Weather> filtered = source.where((Weather weather) {
      final String country = _countryForCity(weather.cityName).toLowerCase();
      final bool matchCountry =
          _selectedCountry == 'Tous' || _selectedCountry == 'Monde' || country == _selectedCountry.toLowerCase();
      if (!matchCountry) {
        return false;
      }
      if (_search.isEmpty) {
        return true;
      }
      final String city = weather.cityName.toLowerCase();
      return city.contains(_search) || country.contains(_search);
    }).toList(growable: false);

    filtered.sort((Weather a, Weather b) => a.cityName.toLowerCase().compareTo(b.cityName.toLowerCase()));
    return filtered;
  }

  Weather? _selectedWeather(List<Weather> filtered) {
    if (filtered.isEmpty) {
      return null;
    }
    if (_selectedCity != null) {
      for (final Weather weather in filtered) {
        if (weather.cityName == _selectedCity) {
          return weather;
        }
      }
    }
    _selectedCity = filtered.first.cityName;
    return filtered.first;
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

  String _countryForCity(String city) {
    switch (city.toLowerCase()) {
      case 'dakar':
        return 'Senegal';
      case 'paris':
        return 'France';
      case 'new york':
        return 'Etats-Unis';
      case 'tokyo':
        return 'Japon';
      case 'london':
        return 'Royaume-Uni';
      default:
        return 'Monde';
    }
  }
}

class _CurrentWeatherCard extends StatelessWidget {
  const _CurrentWeatherCard({
    required this.weather,
    required this.fromCache,
    required this.lastUpdated,
    required this.onOpenDetails,
  });

  final Weather weather;
  final bool fromCache;
  final DateTime? lastUpdated;
  final VoidCallback onOpenDetails;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return GlassPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Expanded(
                child: Text(
                  'Temperature actuelle',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
                ),
              ),
              AnimatedWeatherIcon(iconCode: weather.iconCode, size: 60),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            weather.cityName,
            style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 2),
          Text(
            weather.description,
            style: text.bodyLarge,
          ),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              _MetricTile(icon: Icons.thermostat, label: 'Temp', value: '${weather.temperature.toStringAsFixed(1)} °C'),
              const SizedBox(width: 8),
              _MetricTile(icon: Icons.water_drop, label: 'Humidite', value: '${weather.humidity}%'),
              const SizedBox(width: 8),
              _MetricTile(icon: Icons.air, label: 'Vent', value: '${weather.windSpeed.toStringAsFixed(1)} m/s'),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'Mise a jour: ${DateHelper.format(lastUpdated)}${fromCache ? ' (cache)' : ''}',
                  style: text.bodySmall,
                ),
              ),
              TextButton(
                onPressed: onOpenDetails,
                child: const Text('Voir details'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: Colors.white.withValues(alpha: Theme.of(context).brightness == Brightness.dark ? 0.08 : 0.45),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(icon, size: 18),
            const SizedBox(height: 4),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
            Text(value, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}

class _MapPreview extends StatelessWidget {
  const _MapPreview({required this.weather});

  final Weather weather;

  @override
  Widget build(BuildContext context) {
    final LatLng center = LatLng(weather.lat, weather.lon);
    return GlassPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Carte meteo',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: SizedBox(
              height: 220,
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  FlutterMap(
                    options: MapOptions(initialCenter: center, initialZoom: 5.5),
                    children: <Widget>[
                      TileLayer(
                        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.example.meteo_flutter',
                      ),
                      MarkerLayer(
                        markers: <Marker>[
                          Marker(
                            point: center,
                            width: 52,
                            height: 52,
                            child: const Icon(Icons.location_pin, color: Color(0xFF9B6DFF), size: 46),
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
        ],
      ),
    );
  }
}

class _HourlyForecast extends StatelessWidget {
  const _HourlyForecast({required this.weather});

  final Weather weather;

  @override
  Widget build(BuildContext context) {
    final DateTime now = DateTime.now();
    final List<double> temps = List<double>.generate(
      12,
      (int index) => weather.temperature + (math.sin(index / 2) * 2.2),
    );
    return GlassPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Previsions horaires',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 128,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: temps.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (BuildContext context, int index) {
                final DateTime hour = now.add(Duration(hours: index + 1));
                return Container(
                  width: 88,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: Colors.white.withValues(alpha: Theme.of(context).brightness == Brightness.dark ? 0.08 : 0.45),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text('${hour.hour.toString().padLeft(2, '0')}:00'),
                      AnimatedWeatherIcon(iconCode: weather.iconCode, size: 30),
                      Text('${temps[index].toStringAsFixed(1)}°'),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _WeeklyForecast extends StatelessWidget {
  const _WeeklyForecast({required this.weather});

  final Weather weather;

  @override
  Widget build(BuildContext context) {
    final DateTime now = DateTime.now();
    final List<double> temps = List<double>.generate(
      7,
      (int index) => weather.temperature + (math.sin(index * 0.9) * 3.8),
    );
    return GlassPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Previsions sur 7 jours',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          ...List<Widget>.generate(temps.length, (int index) {
            final DateTime day = now.add(Duration(days: index + 1));
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  color: Colors.white.withValues(alpha: Theme.of(context).brightness == Brightness.dark ? 0.08 : 0.45),
                ),
                child: Row(
                  children: <Widget>[
                    SizedBox(width: 100, child: Text(_weekday(day.weekday))),
                    const Spacer(),
                    AnimatedWeatherIcon(iconCode: weather.iconCode, size: 26),
                    const SizedBox(width: 10),
                    Text('${temps[index].toStringAsFixed(1)}°C'),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  String _weekday(int weekday) {
    switch (weekday) {
      case DateTime.monday:
        return 'Lundi';
      case DateTime.tuesday:
        return 'Mardi';
      case DateTime.wednesday:
        return 'Mercredi';
      case DateTime.thursday:
        return 'Jeudi';
      case DateTime.friday:
        return 'Vendredi';
      case DateTime.saturday:
        return 'Samedi';
      default:
        return 'Dimanche';
    }
  }
}
