import '../models/weather.dart';
import '../services/weather_api_service.dart';
import '../services/weather_cache_service.dart';
import '../utils/constants.dart';
import 'weather_repository.dart';

class WeatherRepositoryImpl implements WeatherRepository {
  WeatherRepositoryImpl({
    required WeatherApiService apiService,
    required WeatherCacheService cacheService,
  })  : _apiService = apiService,
        _cacheService = cacheService;

  final WeatherApiService _apiService;
  final WeatherCacheService _cacheService;

  @override
  Future<Weather> fetchCityWeather(String city) async {
    final response = await _apiService.getCityWeather(
      city,
      AppConstants.openWeatherApiKey,
      'metric',
      'fr',
    );
    return response.toModel();
  }

  @override
  List<Weather> loadCache() => _cacheService.load();

  @override
  Future<void> saveCache(List<Weather> weatherList) => _cacheService.save(weatherList);
}
