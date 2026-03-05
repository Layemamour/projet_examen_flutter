import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../utils/constants.dart';
import 'weather_api_response.dart';

part 'weather_api_service.g.dart';

@RestApi(baseUrl: AppConstants.openWeatherBaseUrl)
abstract class WeatherApiService {
  factory WeatherApiService(Dio dio, {String baseUrl}) = _WeatherApiService;

  @GET('/weather')
  Future<WeatherApiResponse> getCityWeather(
    @Query('q') String city,
    @Query('appid') String apiKey,
    @Query('units') String units,
    @Query('lang') String lang,
  );
}
