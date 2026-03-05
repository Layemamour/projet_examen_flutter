import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/weather.dart';

class WeatherCacheService {
  WeatherCacheService(this._prefs);

  static const String _cacheKey = 'cached_weather';
  final SharedPreferences _prefs;

  Future<void> save(List<Weather> weatherList) async {
    final List<String> encoded = weatherList
        .map((Weather weather) => jsonEncode(weather.toJson()))
        .toList(growable: false);
    await _prefs.setStringList(_cacheKey, encoded);
  }

  List<Weather> load() {
    final List<String>? encoded = _prefs.getStringList(_cacheKey);
    if (encoded == null || encoded.isEmpty) {
      return <Weather>[];
    }
    return encoded
        .map((String item) => Weather.fromJson(jsonDecode(item) as Map<String, dynamic>))
        .toList(growable: false);
  }
}
