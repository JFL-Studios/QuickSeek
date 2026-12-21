import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/detection/recognition_engine.dart';
import 'l10n/strings.dart';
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
  // French unless the phone is in English; sets S.current for the whole app.
  final language = S.load(PlatformDispatcher.instance.locale.languageCode);
  final useLiveCamera =
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);
  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        languageProvider.overrideWith((ref) => language),
        if (useLiveCamera)
          recognitionEngineProvider.overrideWith((ref) {
            final engine = LiveRecognitionEngine();
            ref.onDispose(engine.disposeEngine);
            return engine;
          }),
      ],
      child: const QuickSeekApp(),
    ),
  );
}
