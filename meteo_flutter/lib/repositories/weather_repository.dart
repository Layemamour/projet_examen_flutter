import '../models/weather.dart';

abstract class WeatherRepository {
  Future<Weather> fetchCityWeather(String city);
  Future<void> saveCache(List<Weather> weatherList);
  List<Weather> loadCache();
}
