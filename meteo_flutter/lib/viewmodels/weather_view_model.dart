import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vibration/vibration.dart';

import '../models/weather.dart';
import '../repositories/weather_repository.dart';
import '../utils/constants.dart';
import 'weather_state.dart';

class WeatherViewModel extends StateNotifier<WeatherState> {
  WeatherViewModel(
    this._repository, {
    Future<void> Function()? onCompleted,
    this.requestDelay = AppConstants.weatherRequestDelay,
    this.autoRefreshInterval = Duration.zero,
  })  : _onCompleted = onCompleted,
        super(WeatherState.initial());

  final WeatherRepository _repository;
  final Future<void> Function()? _onCompleted;
  final Duration requestDelay;
  final Duration autoRefreshInterval;
  Timer? _messageTimer;
  Timer? _autoRefreshTimer;
  bool _isBackgroundRefreshing = false;

  Future<void> startLoading() async {
    _autoRefreshTimer?.cancel();
    _messageTimer?.cancel();
    state = WeatherState.initial().copyWith(
      status: LoadStatus.loading,
      message: AppConstants.loadingMessages.first,
    );

    int messageIndex = 0;
    _messageTimer = Timer.periodic(requestDelay, (_) {
      if (!mounted || !state.isLoading) {
        return;
      }
      messageIndex = (messageIndex + 1) % AppConstants.loadingMessages.length;
      state = state.copyWith(message: AppConstants.loadingMessages[messageIndex]);
    });

    final List<Weather> loaded = <Weather>[];
    for (int i = 0; i < AppConstants.trackedCities.length; i++) {
      final String city = AppConstants.trackedCities[i];
      try {
        final Weather weather = await _repository.fetchCityWeather(city);
        loaded.add(weather);
      } catch (_) {
        // On continue avec les autres villes, l'erreur globale est geree plus bas.
      }

      state = state.copyWith(
        progress: (i + 1) / AppConstants.trackedCities.length,
      );

      if (i < AppConstants.trackedCities.length - 1) {
        await Future<void>.delayed(requestDelay);
      }
    }

    _messageTimer?.cancel();
    if (loaded.isNotEmpty) {
      await _repository.saveCache(loaded);
      await _notifyCompletion();
      state = state.copyWith(
        status: LoadStatus.loaded,
        weatherList: loaded,
        message: 'Chargement termine',
        errorMessage: '',
        lastUpdated: DateTime.now(),
        fromCache: false,
      );
      _startAutoRefresh();
      return;
    }

    final List<Weather> cached = _repository.loadCache();
    if (cached.isNotEmpty) {
      await _notifyCompletion();
      state = state.copyWith(
        status: LoadStatus.loaded,
        weatherList: cached,
        message: 'Donnees chargees depuis le cache',
        errorMessage: '',
        lastUpdated: DateTime.now(),
        fromCache: true,
      );
      _startAutoRefresh();
      return;
    }

    state = state.copyWith(
      status: LoadStatus.error,
      errorMessage: 'Impossible de recuperer les donnees.',
      message: 'Erreur de chargement',
    );
  }

  Future<void> refreshAll() async {
    _autoRefreshTimer?.cancel();
    state = state.copyWith(status: LoadStatus.loading, progress: 0);
    await startLoading();
  }

  Future<void> retry() => startLoading();

  Future<void> restart() => startLoading();

  void _startAutoRefresh() {
    if (autoRefreshInterval <= Duration.zero) {
      return;
    }
    _autoRefreshTimer?.cancel();
    _autoRefreshTimer = Timer.periodic(autoRefreshInterval, (_) {
      _refreshSilently();
    });
  }

  Future<void> _refreshSilently() async {
    if (!mounted || !state.isLoaded || _isBackgroundRefreshing) {
      return;
    }
    _isBackgroundRefreshing = true;
    try {
      final List<Weather> refreshed = <Weather>[];

      for (int i = 0; i < AppConstants.trackedCities.length; i++) {
        final String city = AppConstants.trackedCities[i];
        try {
          final Weather weather = await _repository.fetchCityWeather(city);
          refreshed.add(weather);
        } catch (_) {
          // Keep previous data when one city fails during background refresh.
        }

        if (i < AppConstants.trackedCities.length - 1) {
          await Future<void>.delayed(requestDelay);
        }
      }

      if (refreshed.isNotEmpty && mounted) {
        await _repository.saveCache(refreshed);
        state = state.copyWith(
          weatherList: refreshed,
          message: 'Donnees actualisees en temps reel',
          errorMessage: '',
          lastUpdated: DateTime.now(),
          fromCache: false,
        );
      }
    } finally {
      _isBackgroundRefreshing = false;
    }
  }

  Future<void> _triggerCompletionVibration() async {
    final bool canVibrate = await Vibration.hasVibrator();
    if (canVibrate) {
      await Vibration.vibrate(duration: 120, amplitude: 80);
    }
  }

  Future<void> _notifyCompletion() async {
    final Future<void> Function()? onCompleted = _onCompleted;
    if (onCompleted != null) {
      await onCompleted();
      return;
    }
    await _triggerCompletionVibration();
  }

  @override
  void dispose() {
    _messageTimer?.cancel();
    _autoRefreshTimer?.cancel();
    super.dispose();
  }
}
