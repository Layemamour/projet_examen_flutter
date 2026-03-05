import '../models/weather.dart';

class WeatherApiResponse {
  WeatherApiResponse({
    required this.name,
    required this.coord,
    required this.main,
    required this.weather,
    required this.wind,
  });

  final String name;
  final CoordDto coord;
  final MainDto main;
  final List<WeatherDto> weather;
  final WindDto wind;

  factory WeatherApiResponse.fromJson(Map<String, dynamic> json) =>
      WeatherApiResponse(
        name: json['name'] as String? ?? '',
        coord: CoordDto.fromJson(json['coord'] as Map<String, dynamic>),
        main: MainDto.fromJson(json['main'] as Map<String, dynamic>),
        weather: (json['weather'] as List<dynamic>? ?? <dynamic>[])
            .map((dynamic item) => WeatherDto.fromJson(item as Map<String, dynamic>))
            .toList(),
        wind: WindDto.fromJson(json['wind'] as Map<String, dynamic>? ?? <String, dynamic>{}),
      );

  Weather toModel() {
    final WeatherDto descriptionDto =
        weather.isEmpty ? WeatherDto(description: '-', icon: '01d') : weather.first;
    return Weather(
      cityName: name,
      lat: coord.lat,
      lon: coord.lon,
      temperature: main.temp,
      tempMin: main.tempMin,
      tempMax: main.tempMax,
      pressure: main.pressure,
      humidity: main.humidity,
      windSpeed: wind.speed,
      description: descriptionDto.description,
      iconCode: descriptionDto.icon,
    );
  }
}

class CoordDto {
  CoordDto({required this.lat, required this.lon});

  final double lat;
  final double lon;

  factory CoordDto.fromJson(Map<String, dynamic> json) => CoordDto(
        lat: (json['lat'] as num? ?? 0).toDouble(),
        lon: (json['lon'] as num? ?? 0).toDouble(),
      );
}

class MainDto {
  MainDto({
    required this.temp,
    required this.tempMin,
    required this.tempMax,
    required this.pressure,
    required this.humidity,
  });

  final double temp;
  final double tempMin;
  final double tempMax;
  final int pressure;
  final int humidity;

  factory MainDto.fromJson(Map<String, dynamic> json) => MainDto(
        temp: (json['temp'] as num? ?? 0).toDouble(),
        tempMin: (json['temp_min'] as num? ?? 0).toDouble(),
        tempMax: (json['temp_max'] as num? ?? 0).toDouble(),
        pressure: (json['pressure'] as num? ?? 0).toInt(),
        humidity: (json['humidity'] as num? ?? 0).toInt(),
      );
}

class WeatherDto {
  WeatherDto({required this.description, required this.icon});

  final String description;
  final String icon;

  factory WeatherDto.fromJson(Map<String, dynamic> json) => WeatherDto(
        description: json['description'] as String? ?? '-',
        icon: json['icon'] as String? ?? '01d',
      );
}

class WindDto {
  WindDto({required this.speed});

  final double speed;

  factory WindDto.fromJson(Map<String, dynamic> json) => WindDto(
        speed: (json['speed'] as num? ?? 0).toDouble(),
      );
}
