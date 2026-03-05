import 'package:flutter/material.dart';

import '../models/weather.dart';
import 'animated_weather_icon.dart';
import 'bouncy_tap.dart';

class WeatherDataTable extends StatefulWidget {
  const WeatherDataTable({
    super.key,
    required this.weatherList,
    required this.onCityTap,
  });

  final List<Weather> weatherList;
  final ValueChanged<Weather> onCityTap;

  @override
  State<WeatherDataTable> createState() => _WeatherDataTableState();
}

class _WeatherDataTableState extends State<WeatherDataTable> {
  int _sortColumnIndex = 0;
  bool _sortAscending = true;
  late List<Weather> _rows;

  @override
  void initState() {
    super.initState();
    _rows = List<Weather>.from(widget.weatherList)
      ..sort((Weather a, Weather b) => a.cityName.toLowerCase().compareTo(b.cityName.toLowerCase()));
  }

  @override
  void didUpdateWidget(covariant WeatherDataTable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.weatherList != widget.weatherList) {
      _rows = List<Weather>.from(widget.weatherList)
        ..sort((Weather a, Weather b) => a.cityName.toLowerCase().compareTo(b.cityName.toLowerCase()));
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Theme(
      data: Theme.of(context).copyWith(
        dividerColor: Colors.transparent,
        dataTableTheme: DataTableThemeData(
          headingRowColor: WidgetStatePropertyAll(
            Colors.white.withValues(alpha: isDark ? 0.1 : 0.5),
          ),
          dataRowMinHeight: 62,
          dataRowMaxHeight: 62,
          headingTextStyle: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          sortColumnIndex: _sortColumnIndex,
          sortAscending: _sortAscending,
          columns: <DataColumn>[
            DataColumn(
              label: const Text('Ville'),
              onSort: (int columnIndex, bool ascending) =>
                  _sort<String>(columnIndex, ascending, (Weather w) => w.cityName),
            ),
            DataColumn(
              label: const Text('Temp'),
              numeric: true,
              onSort: (int columnIndex, bool ascending) =>
                  _sort<num>(columnIndex, ascending, (Weather w) => w.temperature),
            ),
            DataColumn(
              label: const Text('Min/Max'),
              onSort: (int columnIndex, bool ascending) =>
                  _sort<num>(columnIndex, ascending, (Weather w) => w.tempMin + w.tempMax),
            ),
            const DataColumn(label: Text('Humidite')),
            const DataColumn(label: Text('Vent')),
            const DataColumn(label: Text('Condition')),
          ],
          rows: _rows.map(_rowFor).toList(growable: false),
        ),
      ),
    );
  }

  DataRow _rowFor(Weather weather) {
    return DataRow(
      cells: <DataCell>[
        DataCell(
          Semantics(
            button: true,
            label: 'Voir details de ${weather.cityName}',
            child: BouncyTap(
              onTap: () => widget.onCityTap(weather),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(weather.cityName),
              ),
            ),
          ),
        ),
        DataCell(Text('${weather.temperature.toStringAsFixed(1)} °C')),
        DataCell(Text('${weather.tempMin.toStringAsFixed(1)} / ${weather.tempMax.toStringAsFixed(1)}')),
        DataCell(Text('${weather.humidity}%')),
        DataCell(Text('${weather.windSpeed.toStringAsFixed(1)} m/s')),
        DataCell(
          Row(
            children: <Widget>[
              AnimatedWeatherIcon(iconCode: weather.iconCode, size: 24),
              const SizedBox(width: 6),
              Text(weather.description),
            ],
          ),
        ),
      ],
    );
  }

  void _sort<T>(int columnIndex, bool ascending, Comparable<T> Function(Weather row) selector) {
    setState(() {
      _sortColumnIndex = columnIndex;
      _sortAscending = ascending;
      _rows.sort((Weather a, Weather b) {
        final Comparable<T> valueA = selector(a);
        final Comparable<T> valueB = selector(b);
        return ascending ? Comparable.compare(valueA, valueB) : Comparable.compare(valueB, valueA);
      });
    });
  }
}
