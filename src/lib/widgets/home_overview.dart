import 'package:flutter/material.dart';
import 'package:url_launcher/link.dart';

import '../localization/app_localizations.dart';
import '../services/analytics_service.dart';
import 'project_screenshot.dart';
import 'section_title.dart';

/// Aba inicial: o mesmo texto e arranjo do README do perfil do GitHub.
/// Apresentação, trabalho publicado e stack.
class HomeOverview extends StatelessWidget {
  final AppLocalizations strings;

  const HomeOverview({super.key, required this.strings});

  /// Destinos das marcações `[rótulo](chave)` dos textos traduzidos.
  static const Map<String, String> _links = {
    'linkedin': 'https://www.linkedin.com/in/adrianogba/',
    'playDev': 'https://play.google.com/store/apps/dev?id=7788545968722340730',
    'appStoreDev': 'https://apps.apple.com/developer/id6835104211',
    'banricardPlay': 'https://play.google.com/store/apps/details?id=br.com.sejavero.banricardmulti',
    'banricardAppStore': 'https://apps.apple.com/br/app/banricard-multi/id6800410716',
    'pubDev': 'https://pub.dev/publishers/adrianogba.is-a.dev/packages',
    'maven': 'https://central.sonatype.com/namespace/io.github.adrianogba',
    'spi': 'https://swiftpackageindex.com/Adrianogba',
    'flagsJs': 'https://github.com/Adrianogba/brazil-state-flags-js',
  };

  @override
  Widget build(BuildContext context) {
    final escuro = Theme.of(context).brightness == Brightness.dark;

    Widget paragrafo(String chave) => Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: _Marcacao(strings.get(chave), links: _links),
    );

    Widget lista(String chaveIntro, List<String> itens) => Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Marcacao(strings.get(chaveIntro), links: _links),
          const SizedBox(height: 6),
          for (final item in itens) _ItemDeLista(child: _Marcacao(strings.get(item), links: _links)),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        paragrafo('homeIntro1'),
        paragrafo('homeIntro2'),
        const SizedBox(height: 16),

        SectionTitle(title: strings.get('publishedWork')),
        lista('pwPersonalLead', ['pwAndroid', 'pwIos']),
        lista('pwClientsLead', ['pwBanricard']),
        lista('pwOpenLead', ['pwFlutter', 'pwCompose', 'pwSwift', 'pwWeb']),
        const SizedBox(height: 4),
        const ProjectScreenshot(
          asset: 'assets/screens/work.webp',
          label: 'Banricard Multi, material_glimmer_ui, Selic Agora, Brazil State Flags',
          maxHeight: 460,
        ),
        const SizedBox(height: 32),

        SectionTitle(title: strings.get('stack')),
        // A mesma faixa de ícones do README, rasterizada em 3x a partir do SVG
        // (o Flutter não desenha SVG sem pacote, e este tem SVGs aninhados).
        Image.asset(
          escuro ? 'assets/screens/stack-dark.webp' : 'assets/screens/stack-light.webp',
          semanticLabel:
              'Flutter, Dart, Android, iOS, Kotlin, Swift, TypeScript, React, Vue, Go, Spring, PostgreSQL, Firebase, Docker, GitHub Actions, Grafana',
          filterQuality: FilterQuality.medium,
        ),
        const SizedBox(height: 16),
        for (final chave in ['stackMobile', 'stackBackend', 'stackWeb', 'stackInfra'])
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: _Marcacao(strings.get(chave), links: _links),
          ),
        const SizedBox(height: 16),
      ],
    );
  }
}

/// Item de lista com marcador, como os bullets do Markdown.
class _ItemDeLista extends StatelessWidget {
  final Widget child;

  const _ItemDeLista({required this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('•  ', style: TextStyle(fontSize: 16, height: 1.6, color: Theme.of(context).colorScheme.primary)),
          Expanded(child: child),
        ],
      ),
    );
  }
}

/// Texto com a marcação mínima dos textos traduzidos: `**negrito**` e
/// `[rótulo](chave)`, em que a chave aponta para uma URL de [links]. Assim
/// cada idioma posiciona os links no ponto certo da frase.
class _Marcacao extends StatelessWidget {
  final String texto;
  final Map<String, String> links;

  const _Marcacao(this.texto, {required this.links});

  static final RegExp _token = RegExp(r'\*\*(.+?)\*\*|\[(.+?)\]\((\w+)\)');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final base = TextStyle(fontSize: 16, height: 1.6, color: theme.colorScheme.onSurface);
    final spans = <InlineSpan>[];
    var inicio = 0;

    for (final m in _token.allMatches(texto)) {
      if (m.start > inicio) spans.add(TextSpan(text: texto.substring(inicio, m.start)));
      if (m.group(1) != null) {
        spans.add(
          TextSpan(
            text: m.group(1),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        );
      } else {
        final url = links[m.group(3)]!;
        spans.add(
          WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: _LinkEmTexto(rotulo: m.group(2)!, url: url, estilo: base),
          ),
        );
      }
      inicio = m.end;
    }
    if (inicio < texto.length) spans.add(TextSpan(text: texto.substring(inicio)));

    return Text.rich(TextSpan(style: base, children: spans));
  }
}

/// Link no meio do texto. O [Link] vira uma âncora `<a>` de verdade na web:
/// abre em nova aba com o botão do meio, mostra a URL e é lido como link.
class _LinkEmTexto extends StatelessWidget {
  final String rotulo;
  final String url;
  final TextStyle estilo;

  const _LinkEmTexto({required this.rotulo, required this.url, required this.estilo});

  @override
  Widget build(BuildContext context) {
    final cor = Theme.of(context).colorScheme.primary;
    return Link(
      uri: Uri.parse(url),
      target: LinkTarget.blank,
      builder: (context, seguir) => MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: () {
            AnalyticsService().logLinkClick('home_inline', url);
            seguir?.call();
          },
          child: Text(
            rotulo,
            style: estilo.copyWith(color: cor, fontWeight: FontWeight.w600, decoration: TextDecoration.underline, decorationColor: cor.withValues(alpha: 0.5)),
          ),
        ),
      ),
    );
  }
}
