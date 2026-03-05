// GENERATED CODE - MANUALLY INCLUDED FOR THIS PROJECT SETUP.

part of 'weather_api_service.dart';

class _WeatherApiService implements WeatherApiService {
  _WeatherApiService(this._dio, {this.baseUrl});

  final Dio _dio;

  String? baseUrl;

  @override
  Future<WeatherApiResponse> getCityWeather(
    String city,
    String apiKey,
    String units,
    String lang,
  ) async {
    final Map<String, dynamic> queryParameters = <String, dynamic>{
      r'q': city,
      r'appid': apiKey,
      r'units': units,
      r'lang': lang,
    };
    final Options options = Options(method: 'GET');
    final String resolvedBaseUrl = baseUrl ?? _dio.options.baseUrl;
    final Response<Map<String, dynamic>> result =
        await _dio.fetch<Map<String, dynamic>>(
      options.compose(
        _dio.options,
        '/weather',
        queryParameters: queryParameters,
      ).copyWith(baseUrl: resolvedBaseUrl),
    );
    return WeatherApiResponse.fromJson(result.data ?? <String, dynamic>{});
  }
}
