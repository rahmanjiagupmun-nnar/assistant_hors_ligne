import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/theme/colors.dart';
import 'data/state.dart';
import 'features/splash/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarDividerColor: Colors.transparent,
    systemNavigationBarIconBrightness: Brightness.dark,
  ));
  await initializeDateFormatting('fr_FR');
  final prefs = await SharedPreferences.getInstance();
  runApp(MboaPrepaApp(state: AppState(prefs)));
}

class MboaPrepaApp extends StatelessWidget {
  const MboaPrepaApp({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      child: MaterialApp(
        title: 'MboaPrépa IA',
        debugShowCheckedModeBanner: false,
        locale: const Locale('fr', 'FR'),
        supportedLocales: const [Locale('fr', 'FR')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: ThemeData(
          useMaterial3: true,
          fontFamily: 'Jakarta',
          scaffoldBackgroundColor: C.bg,
          colorScheme: ColorScheme.fromSeed(
            seedColor: C.violet,
            primary: C.violet,
            secondary: C.green,
            surface: C.surface,
            brightness: Brightness.light,
          ),
          splashFactory: InkRipple.splashFactory,
          textSelectionTheme: const TextSelectionThemeData(cursorColor: C.violet, selectionHandleColor: C.violet),
          dividerTheme: const DividerThemeData(color: C.line, thickness: 1, space: 1),
        ),
        builder: (context, child) {
          // taille de texte du telephone respectee, dans une limite raisonnable
          final mq = MediaQuery.of(context);
          return MediaQuery(
            data: mq.copyWith(textScaler: mq.textScaler.clamp(minScaleFactor: 0.9, maxScaleFactor: 1.2)),
            child: child!,
          );
        },
        home: const SplashScreen(),
      ),
    );
  }
}
