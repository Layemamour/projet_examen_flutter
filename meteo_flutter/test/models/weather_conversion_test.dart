import 'package:flutter_test/flutter_test.dart';
import 'package:meteo_flutter/services/weather_api_response.dart';

void main() {
  test('converts openweather payload to Weather model', () {
    final WeatherApiResponse response = WeatherApiResponse.fromJson(<String, dynamic>{
      'name': 'Paris',
      'coord': <String, dynamic>{'lat': 48.85, 'lon': 2.35},
      'main': <String, dynamic>{
        'temp': 18.2,
        'temp_min': 16.1,
        'temp_max': 20.7,
        'pressure': 1013,
        'humidity': 60,
      },
      'weather': <Map<String, dynamic>>[
        <String, dynamic>{'description': 'ciel degage', 'icon': '01d'},
      ],
      'wind': <String, dynamic>{'speed': 4.3},
    });

    final weather = response.toModel();

    expect(weather.cityName, 'Paris');
    expect(weather.tempMin, 16.1);
    expect(weather.tempMax, 20.7);
    expect(weather.humidity, 60);
    expect(weather.windSpeed, 4.3);
    expect(weather.pressure, 1013);
    expect(weather.description, 'ciel degage');
  });
}
