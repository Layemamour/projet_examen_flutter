import '../models/weather.dart';

enum LoadStatus { idle, loading, loaded, error }

class WeatherState {
  const WeatherState({
    required this.status,
    required this.progress,
    required this.message,
    required this.weatherList,
    required this.errorMessage,
    required this.lastUpdated,
    required this.fromCache,
  });

  factory WeatherState.initial() => const WeatherState(
        status: LoadStatus.idle,
        progress: 0,
        message: 'Pret a charger les donnees',
        weatherList: <Weather>[],
        errorMessage: '',
        lastUpdated: null,
        fromCache: false,
      );

  final LoadStatus status;
  final double progress;
  final String message;
  final List<Weather> weatherList;
  final String errorMessage;
  final DateTime? lastUpdated;
  final bool fromCache;

  bool get isLoaded => status == LoadStatus.loaded;
  bool get isLoading => status == LoadStatus.loading;
  bool get hasError => status == LoadStatus.error;

  WeatherState copyWith({
    LoadStatus? status,
    double? progress,
    String? message,
    List<Weather>? weatherList,
    String? errorMessage,
    DateTime? lastUpdated,
    bool? fromCache,
  }) =>
      WeatherState(
        status: status ?? this.status,
        progress: progress ?? this.progress,
        message: message ?? this.message,
        weatherList: weatherList ?? this.weatherList,
        errorMessage: errorMessage ?? this.errorMessage,
        lastUpdated: lastUpdated ?? this.lastUpdated,
        fromCache: fromCache ?? this.fromCache,
      );
}
