import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meteo_flutter/viewmodels/theme_view_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('cycles between system, light and dark mode', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final ThemeViewModel vm = ThemeViewModel(prefs);

    expect(vm.state, ThemeMode.system);
    await vm.toggleTheme();
    expect(vm.state, ThemeMode.light);
    await vm.toggleTheme();
    expect(vm.state, ThemeMode.dark);
    await vm.toggleTheme();
    expect(vm.state, ThemeMode.system);
  });
}
