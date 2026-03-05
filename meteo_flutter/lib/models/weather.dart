class Weather {
  Weather({
    required this.cityName,
    required this.lat,
    required this.lon,
    required this.temperature,
    required this.tempMin,
    required this.tempMax,
    required this.pressure,
    required this.humidity,
    required this.windSpeed,
    required this.description,
    required this.iconCode,
  });

  final String cityName;
  final double lat;
  final double lon;
  final double temperature;
  final double tempMin;
  final double tempMax;
  final int pressure;
  final int humidity;
  final double windSpeed;
  final String description;
  final String iconCode;

  String get iconUrl => 'https://openweathermap.org/img/wn/$iconCode@2x.png';

  Map<String, dynamic> toJson() => <String, dynamic>{
        'cityName': cityName,
        'lat': lat,
        'lon': lon,
        'temperature': temperature,
        'tempMin': tempMin,
        'tempMax': tempMax,
        'pressure': pressure,
        'humidity': humidity,
        'windSpeed': windSpeed,
        'description': description,
        'iconCode': iconCode,
      };

  factory Weather.fromJson(Map<String, dynamic> json) => Weather(
        cityName: json['cityName'] as String,
        lat: (json['lat'] as num).toDouble(),
        lon: (json['lon'] as num).toDouble(),
        temperature: (json['temperature'] as num).toDouble(),
        tempMin: (json['tempMin'] as num).toDouble(),
        tempMax: (json['tempMax'] as num).toDouble(),
        pressure: json['pressure'] as int,
        humidity: json['humidity'] as int,
        windSpeed: (json['windSpeed'] as num).toDouble(),
        description: json['description'] as String,
        iconCode: json['iconCode'] as String,
      );
}
