import 'package:flutter/material.dart';

import '../models/weather.dart';
import '../views/city_details_screen.dart';
import '../views/home_screen.dart';
import '../views/weather_screen.dart';

class AppRouter {
  static const String home = '/home';
  static const String weather = '/weather';
  static const String details = '/details';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case home:
        return _fadeRoute(const HomeScreen(), settings);
      case weather:
        return _fadeRoute(const WeatherScreen(), settings);
      case details:
        final Weather weather = settings.arguments! as Weather;
        return _fadeRoute(CityDetailsScreen(weather: weather), settings);
      default:
        return _fadeRoute(const HomeScreen(), settings);
    }
  }

  static PageRouteBuilder<dynamic> _fadeRoute(Widget page, RouteSettings settings) {
    return PageRouteBuilder<dynamic>(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 450),
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (
        context,
        Animation<double> animation,
        Animation<double> secondaryAnimation,
        Widget child,
      ) {
        final Animation<Offset> slide = Tween<Offset>(
          begin: const Offset(0, 0.06),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic));
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(position: slide, child: child),
        );
      },
    );
  }
}
