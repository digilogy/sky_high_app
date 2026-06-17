import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sky_high/core/services/storage_service.dart';

void main() {
  group('Theme Preference Tests', () {
    late StorageService storageService;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      storageService = StorageService(prefs);
      
      // Clean register singleton
      if (GetIt.I.isRegistered<StorageService>()) {
        await GetIt.I.unregister<StorageService>();
      }
      GetIt.I.registerSingleton<StorageService>(storageService);
    });

    test('default theme preference is app_preference', () {
      expect(storageService.getThemePreference(), 'app_preference');
    });

    test('saving theme preference updates storage correctly', () async {
      await storageService.setThemePreference('dark');
      expect(storageService.getThemePreference(), 'dark');

      await storageService.setThemePreference('light');
      expect(storageService.getThemePreference(), 'light');
    });

    testWidgets('updating theme Preference changes app state dynamically', (WidgetTester tester) async {
      String themePreference = 'app_preference';

      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) {
            return MaterialApp(
              themeMode: themePreference == 'dark' ? ThemeMode.dark : ThemeMode.light,
              theme: ThemeData.light(),
              darkTheme: ThemeData.dark(),
              home: Scaffold(
                body: ElevatedButton(
                  onPressed: () {
                    setState(() {
                      themePreference = 'dark';
                    });
                  },
                  child: const Text('Change Theme'),
                ),
              ),
            );
          },
        ),
      );

      // Initially, themeMode is ThemeMode.light
      final materialAppWidget = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(materialAppWidget.themeMode, ThemeMode.light);

      // Trigger change
      await tester.tap(find.text('Change Theme'));
      await tester.pump();

      // ThemeMode is now ThemeMode.dark
      final rebuiltMaterialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(rebuiltMaterialApp.themeMode, ThemeMode.dark);
    });
  });
}
