import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'logic/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  LicenseRegistry.addLicense(() async* {
    for (final (family, file) in const [
      ('Big Shoulders Display', 'OFL-BigShouldersDisplay.txt'),
      ('Inter', 'OFL-Inter.txt'),
    ]) {
      yield LicenseEntryWithLineBreaks([family], await rootBundle.loadString('assets/fonts/$file'));
    }
  });
  final prefs = await SharedPreferences.getInstance();
  final language = PlatformDispatcher.instance.locale.languageCode == 'en' ? 'en' : 'fr';
  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        languageProvider.overrideWith((ref) => language),
      ],
      child: const QuickSeekApp(),
    ),
  );
}
