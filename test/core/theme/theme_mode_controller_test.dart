import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sambasku_mobile/core/theme/theme_mode_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProviderContainer container;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    ThemeModeController.initial = ThemeMode.system;
    container = ProviderContainer();
  });

  tearDown(() async {
    container.dispose();
  });

  group('ThemeModeController.preload', () {
    test('tanpa nilai tersimpan → system', () async {
      await ThemeModeController.preload();
      expect(ThemeModeController.initial, ThemeMode.system);
    });

    test('nilai kosong → system', () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('themeMode', '');
      await ThemeModeController.preload();
      expect(ThemeModeController.initial, ThemeMode.system);
    });

    test('light tersimpan → light', () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('themeMode', 'light');
      await ThemeModeController.preload();
      expect(ThemeModeController.initial, ThemeMode.light);
    });

    test('dark tersimpan → dark', () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('themeMode', 'dark');
      await ThemeModeController.preload();
      expect(ThemeModeController.initial, ThemeMode.dark);
    });

    test('system tersimpan → system', () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('themeMode', 'system');
      await ThemeModeController.preload();
      expect(ThemeModeController.initial, ThemeMode.system);
    });

    test('nilai tak dikenal → system', () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('themeMode', 'midnight');
      await ThemeModeController.preload();
      expect(ThemeModeController.initial, ThemeMode.system);
    });
  });

  test('build() memakai seed preload', () async {
    await ThemeModeController.preload();
    // override nilai seed supaya build terukur
    ThemeModeController.initial = ThemeMode.dark;
    expect(container.read(themeModeControllerProvider), ThemeMode.dark);
  });

  group('ThemeModeController.toggle', () {
    test('dark efektif → light + persist', () async {
      await ThemeModeController.preload();
      final notifier = container.read(themeModeControllerProvider.notifier);
      await notifier.toggle(Brightness.dark);
      expect(container.read(themeModeControllerProvider), ThemeMode.light);
      expect(ThemeModeController.initial, ThemeMode.light);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('themeMode'), 'light');
    });

    test('light efektif → dark + persist', () async {
      await ThemeModeController.preload();
      final notifier = container.read(themeModeControllerProvider.notifier);
      await notifier.toggle(Brightness.light);
      expect(container.read(themeModeControllerProvider), ThemeMode.dark);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('themeMode'), 'dark');
    });
  });

  test('set(mode) eksplisit → state + persist', () async {
    await ThemeModeController.preload();
    final notifier = container.read(themeModeControllerProvider.notifier);
    await notifier.set(ThemeMode.system);
    expect(container.read(themeModeControllerProvider), ThemeMode.system);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('themeMode'), 'system');
    await notifier.set(ThemeMode.light);
    expect(container.read(themeModeControllerProvider), ThemeMode.light);
    expect(prefs.getString('themeMode'), 'light');
  });
}
