import 'package:country_flags/country_flags.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/link.dart';

import '../models/profile_link_model.dart';
import '../services/analytics_service.dart';
import '../services/profile_link_service.dart';
import 'app_glass.dart';

/// Cores do cabeçalho. No escuro são as do banner da página de desenvolvedor
/// na Play Store; no claro, a mesma composição sobre um fundo quase branco.
/// O mosaico tem fundo transparente, então serve aos dois.
class HeroColors {
  final Color background;

  /// Brilho que o banner tem no alto.
  final Color glow;
  final Color foreground;
  final Color secondaryForeground;
  final Color border;

  const HeroColors._({required this.background, required this.glow, required this.foreground, required this.secondaryForeground, required this.border});

  static const escuro = HeroColors._(
    background: Color(0xFF0D1017),
    glow: Color(0xFF23214A),
    foreground: Color(0xFFF0F6FC),
    secondaryForeground: Color(0xFFC9D1D9),
    border: Color(0xFF30363D),
  );

  static const claro = HeroColors._(
    background: Color(0xFFF6F8FA),
    glow: Color(0xFFE6E3FF),
    foreground: Color(0xFF1F2328),
    secondaryForeground: Color(0xFF59636E),
    border: Color(0xFFD1D9E0),
  );

  static HeroColors of(BuildContext context) => Theme.of(context).brightness == Brightness.dark ? escuro : claro;
}

/// Cabeçalho inspirado no banner da Play Store: nome e cargo à esquerda, as
/// tecnologias em blocos e, à direita, um mosaico inclinado com telas dos apps.
/// Em telas estreitas o mosaico vira fundo, atrás do texto centralizado.
class HeroBanner extends StatefulWidget {
  final String jobTitle;

  const HeroBanner({super.key, required this.jobTitle});

  /// Abaixo disso o conteúdo é empilhado e centralizado.
  static const double larguraCompacta = 720;

  @override
  State<HeroBanner> createState() => _HeroBannerState();
}

class _HeroBannerState extends State<HeroBanner> with SingleTickerProviderStateMixin {
  // Entrada única ao abrir a página: nada fica animando depois, o que na web
  // manteria a GPU ocupada à toa.
  late final AnimationController _entrada = AnimationController(vsync: this, duration: const Duration(milliseconds: 1300));

  @override
  void initState() {
    super.initState();
    // Começa quando a tela de carregamento sai, não por trás dela: o primeiro
    // quadro só vai para a tela depois que as imagens do topo carregam.
    WidgetsBinding.instance.waitUntilFirstFrameRasterized.then((_) {
      Future.delayed(const Duration(milliseconds: 120), () {
        if (mounted) _entrada.forward();
      });
    });
  }

  @override
  void dispose() {
    _entrada.dispose();
    super.dispose();
  }

  Animation<double> _trecho(double inicio, double fim) => CurvedAnimation(
    parent: _entrada,
    curve: Interval(inicio, fim, curve: Curves.easeOutCubic),
  );

  @override
  Widget build(BuildContext context) {
    final compacto = MediaQuery.sizeOf(context).width < HeroBanner.larguraCompacta;

    return Stack(
      fit: StackFit.expand,
      children: [
        const _Fundo(),
        _Mosaico(compacto: compacto, animacao: _trecho(0.0, 0.85)),
        SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(compacto ? 16 : 48, kToolbarHeight - 8, compacto ? 16 : 48, 72),
            child: Align(
              alignment: compacto ? Alignment.center : Alignment.centerLeft,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 620),
                child: _Conteudo(jobTitle: widget.jobTitle, compacto: compacto, trecho: _trecho),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Fundo extends StatelessWidget {
  const _Fundo();

  @override
  Widget build(BuildContext context) {
    final cores = HeroColors.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: cores.background,
        gradient: RadialGradient(center: const Alignment(-0.35, -1.1), radius: 1.1, colors: [cores.glow, cores.background]),
      ),
    );
  }
}

/// O mosaico de telas. A borda esquerda (e a de baixo) se dissolve no fundo.
class _Mosaico extends StatelessWidget {
  final bool compacto;
  final Animation<double> animacao;

  const _Mosaico({required this.compacto, required this.animacao});

  @override
  Widget build(BuildContext context) {
    final imagem = ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (rect) => const LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        stops: [0.0, 0.35],
        colors: [Colors.transparent, Colors.white],
      ).createShader(rect),
      child: ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (rect) => const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          // Some no alto, atrás dos botões da barra, e embaixo, antes da
          // faixa das abas.
          stops: [0.0, 0.2, 0.72, 1.0],
          colors: [Color(0x1FFFFFFF), Colors.white, Colors.white, Colors.transparent],
        ).createShader(rect),
        child: Image.asset('assets/hero/mosaic.webp', fit: BoxFit.cover, alignment: Alignment.centerLeft, filterQuality: FilterQuality.medium),
      ),
    );

    final entrada = AnimatedBuilder(
      animation: animacao,
      builder: (context, child) => Opacity(
        opacity: animacao.value * (compacto ? 0.32 : 1),
        child: Transform.translate(offset: Offset(60 * (1 - animacao.value), 0), child: child),
      ),
      child: RepaintBoundary(child: imagem),
    );

    // Termina acima da faixa das abas, que é opaca e cortaria as telas.
    const faixaDasAbas = 64.0;
    if (compacto) return Positioned.fill(bottom: faixaDasAbas, child: entrada);
    return Positioned(top: 0, bottom: faixaDasAbas, right: 0, width: MediaQuery.sizeOf(context).width * 0.56, child: entrada);
  }
}

class _Conteudo extends StatelessWidget {
  final String jobTitle;
  final bool compacto;
  final Animation<double> Function(double, double) trecho;

  const _Conteudo({required this.jobTitle, required this.compacto, required this.trecho});

  @override
  Widget build(BuildContext context) {
    final cores = HeroColors.of(context);
    final alinhamento = compacto ? CrossAxisAlignment.center : CrossAxisAlignment.start;
    final alinhamentoTexto = compacto ? TextAlign.center : TextAlign.start;

    final nome = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: compacto ? 48 : 64,
          height: compacto ? 48 : 64,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            image: const DecorationImage(image: AssetImage('web/icons/2891052.jpeg'), fit: BoxFit.cover),
            border: Border.all(color: cores.border, width: 2),
          ),
        ),
        SizedBox(width: compacto ? 12 : 18),
        Flexible(
          child: Text(
            'Adriano Pontes',
            textAlign: alinhamentoTexto,
            style: TextStyle(
              fontSize: compacto ? 30 : 54,
              fontWeight: FontWeight.w700,
              letterSpacing: compacto ? -0.8 : -1.6,
              color: cores.foreground,
              height: 1.05,
            ),
          ),
        ),
      ],
    );

    final cargo = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            jobTitle,
            textAlign: alinhamentoTexto,
            style: TextStyle(fontSize: compacto ? 16 : 24, fontWeight: FontWeight.w500, color: cores.secondaryForeground),
          ),
        ),
        const SizedBox(width: 10),
        CountryFlag.fromCountryCode(
          'BR',
          theme: ImageTheme(height: compacto ? 14 : 18, width: compacto ? 20 : 26, shape: const RoundedRectangle(3)),
        ),
      ],
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: alinhamento,
      children: [
        _Surgir(animacao: trecho(0.0, 0.5), child: nome),
        SizedBox(height: compacto ? 6 : 10),
        _Surgir(animacao: trecho(0.1, 0.6), child: cargo),
        SizedBox(height: compacto ? 16 : 24),
        _Tecnologias(compacto: compacto, trecho: trecho),
        SizedBox(height: compacto ? 14 : 20),
        _Surgir(
          animacao: trecho(0.5, 1.0),
          child: _Links(compacto: compacto),
        ),
      ],
    );
  }
}

/// Sobe e aparece, para a entrada do cabeçalho.
class _Surgir extends StatelessWidget {
  final Animation<double> animacao;
  final Widget child;

  const _Surgir({required this.animacao, required this.child});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animacao,
      builder: (context, child) => Opacity(
        opacity: animacao.value,
        child: Transform.translate(offset: Offset(0, 14 * (1 - animacao.value)), child: child),
      ),
      child: child,
    );
  }
}

/// As tecnologias em blocos, como no banner da loja.
class _Tecnologias extends StatelessWidget {
  final bool compacto;
  final Animation<double> Function(double, double) trecho;

  const _Tecnologias({required this.compacto, required this.trecho});

  static const _itens = [
    ('flutter', 'Flutter'),
    ('android', 'Android'),
    ('apple', 'iOS'),
    ('kotlin', 'Kotlin'),
    ('compose', 'Compose Multiplatform'),
    ('swift', 'Swift'),
    ('react', 'React Native'),
  ];

  @override
  Widget build(BuildContext context) {
    final lado = compacto ? 38.0 : 52.0;
    return Wrap(
      spacing: compacto ? 7 : 10,
      runSpacing: 8,
      alignment: compacto ? WrapAlignment.center : WrapAlignment.start,
      children: [
        for (final (i, (arquivo, nome)) in _itens.indexed)
          _Surgir(
            animacao: trecho(0.2 + i * 0.05, 0.6 + i * 0.05),
            child: _BlocoTecnologia(arquivo: arquivo, nome: nome, lado: lado),
          ),
      ],
    );
  }
}

class _BlocoTecnologia extends StatefulWidget {
  final String arquivo;
  final String nome;
  final double lado;

  const _BlocoTecnologia({required this.arquivo, required this.nome, required this.lado});

  @override
  State<_BlocoTecnologia> createState() => _BlocoTecnologiaState();
}

class _BlocoTecnologiaState extends State<_BlocoTecnologia> {
  bool _emFoco = false;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: widget.nome,
      child: MouseRegion(
        onEnter: (_) => setState(() => _emFoco = true),
        onExit: (_) => setState(() => _emFoco = false),
        child: AnimatedScale(
          scale: _emFoco ? 1.1 : 1,
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOut,
          child: Image.asset(
            'assets/hero/tech-${widget.arquivo}.webp',
            width: widget.lado,
            height: widget.lado,
            filterQuality: FilterQuality.medium,
            semanticLabel: widget.nome,
          ),
        ),
      ),
    );
  }
}

/// GitHub e páginas de desenvolvedor nas lojas, em botões de vidro.
class _Links extends StatelessWidget {
  final bool compacto;

  const _Links({required this.compacto});

  @override
  Widget build(BuildContext context) {
    const servico = ProfileLinkService();
    // Os contatos ficam nas pílulas do rodapé; aqui, onde ver o trabalho.
    final links = [...servico.codigo, ...servico.lojas];
    return Wrap(
      spacing: compacto ? 6 : 8,
      runSpacing: 6,
      alignment: compacto ? WrapAlignment.center : WrapAlignment.start,
      children: [for (final link in links) _BotaoDeLink(link: link, altura: compacto ? 40 : 44)],
    );
  }
}

class _BotaoDeLink extends StatelessWidget {
  final ProfileLinkModel link;
  final double altura;

  const _BotaoDeLink({required this.link, required this.altura});

  @override
  Widget build(BuildContext context) {
    // Com o nome e a seta de link externo: só o ícone sobre o mosaico parecia
    // parte da arte, não um botão.
    return Link(
      // Link gera um <a> de verdade na web: dá para abrir em outra aba e o
      // endereço aparece ao passar o mouse.
      uri: Uri.parse(link.url),
      target: LinkTarget.blank,
      builder: (context, abrir) => GlassPill(
        icon: link.icon,
        label: link.label,
        height: altura,
        external: true,
        onTap: () {
          AnalyticsService().logLinkClick(link.linkType, link.url);
          abrir?.call();
        },
      ),
    );
  }
}
