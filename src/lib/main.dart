import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'providers/providers.dart';
import 'screens/screens.dart';
import 'widgets/app_glass.dart';
import 'widgets/theme_reveal.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // Compila os shaders do vidro antes do primeiro frame, para os controles
  // de vidro não piscarem ao aparecer.
  await LiquidGlassWidgets.initialize();
  runApp(
    // Theme.maybeBrightnessOf faz o vidro seguir o tema do app (e o Theme
    // escuro local do cabeçalho), não só o do sistema.
    LiquidGlassWidgets.wrap(theme: AppGlass.theme, brightnessResolver: Theme.maybeBrightnessOf, child: const MyApp()),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // Firebase Analytics instance
  static FirebaseAnalytics analytics = FirebaseAnalytics.instance;
  static FirebaseAnalyticsObserver observer = FirebaseAnalyticsObserver(analytics: analytics);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return Consumer<LanguageProvider>(
            builder: (context, languageProvider, _) {
              return MaterialApp(
                title: 'Portfólio - Adriano Pontes',
                debugShowCheckedModeBanner: false,
                navigatorObservers: [observer],
                // Aplicamos a fonte pelo nome da família em vez de
                // GoogleFonts.robotoTextTheme(): a partir do google_fonts 9 ele
                // devolve o TextTheme do pacote material_ui, que não encaixa no
                // ThemeData do Flutter. O TextStyle continua sendo o mesmo.
                theme: themeProvider.lightTheme.copyWith(textTheme: themeProvider.lightTheme.textTheme.apply(fontFamily: GoogleFonts.roboto().fontFamily)),
                darkTheme: themeProvider.darkTheme.copyWith(textTheme: themeProvider.darkTheme.textTheme.apply(fontFamily: GoogleFonts.roboto().fontFamily)),
                themeMode: themeProvider.themeMode,
                // Sem a interpolação padrão de 200ms: quem anima a troca é a bolha
                // do ThemeReveal, e interpolar reconstruiria o app inteiro a cada
                // frame por baixo dela.
                themeAnimationDuration: Duration.zero,
                // Envolve o app para a troca de tema poder revelar o novo tema
                // a partir do botão tocado.
                builder: (context, child) => ThemeReveal(child: child!),
                home: const PortfolioPage(),
              );
            },
          );
        },
      ),
    );
  }
}
