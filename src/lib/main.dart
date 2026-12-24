import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'navigation/abas_router.dart';
import 'providers/providers.dart';
import 'widgets/app_glass.dart';
import 'widgets/theme_reveal.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // O primeiro quadro espera as imagens do topo: até lá fica a tela de
  // carregamento do index.html, e a página entra pronta, sem o mosaico e os
  // ícones surgindo depois.
  WidgetsBinding.instance.deferFirstFrame();
  // Independentes entre si, então em paralelo. O vidro compila os shaders
  // antes do primeiro quadro, para os controles não piscarem ao aparecer.
  await Future.wait([Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform), LiquidGlassWidgets.initialize()]);
  runApp(
    // Theme.maybeBrightnessOf faz o vidro seguir o tema do app, não só o do
    // sistema.
    LiquidGlassWidgets.wrap(theme: AppGlass.theme, brightnessResolver: Theme.maybeBrightnessOf, child: const MyApp()),
  );
  // Numa rede lenta não vale prender a página: depois de 4s ela aparece e as
  // imagens que faltarem chegam sozinhas.
  await _carregarImagensDoTopo().timeout(const Duration(seconds: 4), onTimeout: () {});
  WidgetsBinding.instance.allowFirstFrame();
}

/// Baixa e decodifica as imagens do topo, que ficam guardadas no cache de
/// imagens para o primeiro quadro já usá-las.
Future<void> _carregarImagensDoTopo() {
  final arquivos = [
    'assets/hero/mosaic.webp',
    'web/icons/2891052.jpeg',
    for (final nome in ['flutter', 'android', 'apple', 'kotlin', 'compose', 'swift', 'react']) 'assets/hero/tech-$nome.webp',
  ];
  return Future.wait([for (final arquivo in arquivos) _carregar(AssetImage(arquivo))]);
}

Future<void> _carregar(ImageProvider imagem) {
  final pronto = Completer<void>();
  final stream = imagem.resolve(ImageConfiguration.empty);
  late final ImageStreamListener ouvinte;
  void fim() {
    if (!pronto.isCompleted) pronto.complete();
    stream.removeListener(ouvinte);
  }

  // Uma imagem que falhar não pode travar a página.
  ouvinte = ImageStreamListener((_, _) => fim(), onError: (_, _) => fim());
  stream.addListener(ouvinte);
  return pronto.future;
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // Firebase Analytics instance
  static FirebaseAnalytics analytics = FirebaseAnalytics.instance;
  static FirebaseAnalyticsObserver observer = FirebaseAnalyticsObserver(analytics: analytics);

  /// Um só para o app inteiro: sobrevive às reconstruções por tema e idioma.
  static final AbasRouterDelegate _rotas = AbasRouterDelegate(observers: [observer]);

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
              return MaterialApp.router(
                title: 'Adriano Pontes | Full Stack Mobile Developer',
                debugShowCheckedModeBanner: false,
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
                // Cada aba tem endereço próprio (/#/portfolio, /#/curriculo).
                routerDelegate: _rotas,
                routeInformationParser: const AbasRouteParser(),
              );
            },
          );
        },
      ),
    );
  }
}
