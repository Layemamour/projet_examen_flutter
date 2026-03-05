import 'package:flutter_test/flutter_test.dart';
import 'package:meteo_flutter/models/weather.dart';
import 'package:meteo_flutter/repositories/weather_repository.dart';
import 'package:meteo_flutter/viewmodels/weather_state.dart';
import 'package:meteo_flutter/viewmodels/weather_view_model.dart';

class _FakeWeatherRepository implements WeatherRepository {
  _FakeWeatherRepository({required this.shouldFail});

  final bool shouldFail;
  final List<Weather> _cache = <Weather>[];

  @override
  Future<Weather> fetchCityWeather(String city) async {
    if (shouldFail) {
      throw Exception('network error');
    }
    return Weather(
      cityName: city,
      lat: 0,
      lon: 0,
      temperature: 22,
      tempMin: 20,
      tempMax: 24,
      pressure: 1012,
      humidity: 45,
      windSpeed: 2,
      description: 'ensoleille',
      iconCode: '01d',
    );
  }

  @override
  List<Weather> loadCache() => _cache;

  @override
  Future<void> saveCache(List<Weather> weatherList) async {
    _cache
      ..clear()
      ..addAll(weatherList);
  }
}

void main() {
  test('loads weather and ends in loaded status', () async {
    final WeatherViewModel vm = WeatherViewModel(
      _FakeWeatherRepository(shouldFail: false),
      onCompleted: () async {},
      requestDelay: Duration.zero,
    );

    await vm.startLoading();

    expect(vm.state.status, LoadStatus.loaded);
    expect(vm.state.weatherList.length, 5);
    expect(vm.state.progress, 1);
  });

  test('uses cache when api fails', () async {
    final _FakeWeatherRepository repo = _FakeWeatherRepository(shouldFail: false);
    await repo.saveCache(<Weather>[
      Weather(
        cityName: 'Cached City',
        lat: 1,
        lon: 1,
        temperature: 10,
        tempMin: 8,
        tempMax: 12,
        pressure: 1008,
        humidity: 50,
        windSpeed: 2,
        description: 'cache',
        iconCode: '01n',
      ),
    ]);

    final WeatherViewModel vm = WeatherViewModel(
      _FailingThenCacheRepository(repo),
      onCompleted: () async {},
      requestDelay: Duration.zero,
    );

    await vm.startLoading();
    expect(vm.state.status, LoadStatus.loaded);
    expect(vm.state.fromCache, true);
    expect(vm.state.weatherList.single.cityName, 'Cached City');
  });
}

class _FailingThenCacheRepository implements WeatherRepository {
  _FailingThenCacheRepository(this._cacheRepo);

  final _FakeWeatherRepository _cacheRepo;

  @override
  Future<Weather> fetchCityWeather(String city) => Future<Weather>.error(Exception('fail'));

  @override
  List<Weather> loadCache() => _cacheRepo.loadCache();

  @override
  Future<void> saveCache(List<Weather> weatherList) => _cacheRepo.saveCache(weatherList);
}
