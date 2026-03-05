import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'repositories/weather_repository.dart';
import 'repositories/weather_repository_impl.dart';
import 'services/weather_api_service.dart';
import 'services/weather_cache_service.dart';
import 'utils/constants.dart';
import 'viewmodels/theme_view_model.dart';
import 'viewmodels/weather_state.dart';
import 'viewmodels/weather_view_model.dart';

final sharedPrefsProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError();
});

final dioProvider = Provider<Dio>((ref) {
  return Dio(BaseOptions(
    baseUrl: AppConstants.openWeatherBaseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
  ));
});

final weatherApiServiceProvider = Provider<WeatherApiService>((ref) {
  final dio = ref.watch(dioProvider);
  return WeatherApiService(dio);
});

final weatherCacheServiceProvider = Provider<WeatherCacheService>((ref) {
  final prefs = ref.watch(sharedPrefsProvider);
  return WeatherCacheService(prefs);
});

final weatherRepositoryProvider = Provider<WeatherRepository>((ref) {
  return WeatherRepositoryImpl(
    apiService: ref.watch(weatherApiServiceProvider),
    cacheService: ref.watch(weatherCacheServiceProvider),
  );
});

final weatherViewModelProvider =
    StateNotifierProvider<WeatherViewModel, WeatherState>((ref) {
  return WeatherViewModel(
    ref.watch(weatherRepositoryProvider),
    requestDelay: AppConstants.weatherRequestDelay,
    autoRefreshInterval: AppConstants.autoRefreshInterval,
  );
});

final themeModeProvider = StateNotifierProvider<ThemeViewModel, ThemeMode>((ref) {
  return ThemeViewModel(ref.watch(sharedPrefsProvider));
});
