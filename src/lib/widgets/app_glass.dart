import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

/// Vidro do site, o mesmo do app Mapa da Criminalidade: polido, espesso e com
/// luz forte na borda, em vez do fosco discreto do padrão. Vale para tudo que
/// não passa `settings` próprio (botões, abas, pílulas de contato). Na web o
/// pacote usa a versão leve do shader, com estes mesmos parâmetros.
abstract final class AppGlass {
  static const theme = GlassThemeData(
    light: GlassThemeVariant(quality: GlassQuality.premium, settings: _claro),
    dark: GlassThemeVariant(quality: GlassQuality.premium, settings: _escuro),
  );

  // Pouca tinta e pouco fosco: aparece o conteúdo de trás, dobrado na borda.
  static const _claro = GlassThemeSettings(
    glassColor: Color(0x66FFFFFF),
    blur: 2,
    frost: 5,
    frostOpacity: 0.45,
    saturation: 1.8,
    thickness: 38,
    refractiveIndex: 1.36,
    chromaticAberration: 0.02,
    lightAngle: 2.356, // luz vindo de cima, à esquerda
    lightIntensity: 1.6,
    fresnelStrength: 1.6,
    specularSharpness: GlassSpecularSharpness.sharp,
    rimShade: 1.2,
    rimLight: 2.2,
    edgeAbsorption: 0.1, // borda um pouco mais escura: sobre fundo claro, é o que desenha o vidro
    shadow: [
      BoxShadow(color: Color(0x1F0B1B3A), blurRadius: 18, offset: Offset(0, 8)),
      BoxShadow(color: Color(0x140B1B3A), blurRadius: 3, offset: Offset(0, 1)),
    ],
  );

  static const _escuro = GlassThemeSettings(
    glassColor: Color(0x2EFFFFFF),
    blur: 2,
    frost: 5,
    frostOpacity: 0.45,
    saturation: 1.6,
    thickness: 38,
    refractiveIndex: 1.36,
    chromaticAberration: 0.02,
    lightAngle: 2.356,
    lightIntensity: 1.3,
    fresnelStrength: 1.6,
    specularSharpness: GlassSpecularSharpness.sharp,
    rimShade: 1,
    rimLight: 2,
    edgeAbsorption: 0.06,
    bodyShade: 0.15,
  );

  /// Painéis e diálogos com texto corrido: mais cor da superfície, para dar
  /// leitura sobre qualquer conteúdo.
  static LiquidGlassSettings surface(BuildContext context) {
    final escuro = Theme.of(context).brightness == Brightness.dark;
    return (escuro ? _escuro : _claro)
        .applyTo(LiquidGlassSettings.ios27(context))
        .copyWith(glassColor: Theme.of(context).colorScheme.surface.withValues(alpha: escuro ? 0.62 : 0.58), blur: 14);
  }
}

/// Fundo da página: brilhos suaves fixos (não rolam), para o vidro dos
/// controles flutuantes ter o que refratar. Sobre cor lisa ele parece chapado.
class GlassBackdrop extends StatelessWidget {
  final Widget child;

  const GlassBackdrop({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final escuro = Theme.of(context).brightness == Brightness.dark;
    final transparente = esquema.surface.withValues(alpha: 0);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(-1.0, 1.0),
          radius: 1.1,
          colors: [
            esquema.primary.withValues(alpha: escuro ? 0.22 : 0.14),
            transparente,
          ],
        ),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(1.0, 0.6),
            radius: 0.9,
            colors: [
              const Color(0xFF7C3AED).withValues(alpha: escuro ? 0.16 : 0.09),
              transparente,
            ],
          ),
        ),
        child: child,
      ),
    );
  }
}

/// Pílula de vidro com ícone e texto, para links e ações flutuantes.
class GlassPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  /// Sem o texto, só o ícone: para telas estreitas, onde as pílulas com
  /// texto não cabem lado a lado.
  final bool showLabel;

  /// Largura fixa (as pílulas de contato dividem a barra igualmente). Sem ela,
  /// a pílula tem o tamanho do conteúdo.
  final double? width;

  final double height;

  /// Seta de "abre em outro lugar" depois do texto, para o botão não ser lido
  /// como parte da arte em volta.
  final bool external;

  const GlassPill({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.showLabel = true,
    this.width,
    this.height = 42,
    this.external = false,
  });

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final pilula = GlassButton.custom(
      useOwnLayer: true,
      label: label,
      width: width,
      height: height,
      shape: LiquidRoundedSuperellipse(borderRadius: height / 2),
      // Vidro de leitura: as pílulas passam por cima de prints claros e
      // escuros, e o texto precisa ser lido sobre qualquer um.
      settings: AppGlass.surface(context).copyWith(backerColor: esquema.surface.withValues(alpha: 0.72)),
      tintColor: esquema.primary.withValues(alpha: 0.10),
      onTap: onTap ?? () {},
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: !showLabel ? 12 : (width != null && width! < 130 ? 8 : 14)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: height * 0.43, color: esquema.primary, semanticLabel: showLabel ? null : label),
            if (showLabel) ...[
              const SizedBox(width: 8),
              // Numa pílula estreita (celular), o nome encolhe um pouco em vez de
              // ser cortado.
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    softWrap: false,
                    style: Theme.of(context).textTheme.labelLarge
                        ?.copyWith(color: esquema.onSurface, fontWeight: FontWeight.w600, fontSize: height >= 48 ? 15 : 14),
                  ),
                ),
              ),
              if (external) ...[const SizedBox(width: 4), Icon(Icons.north_east_rounded, size: 14, color: esquema.onSurfaceVariant)],
            ],
          ],
        ),
      ),
    );
    // Só com o ícone, o nome aparece ao passar o mouse ou segurar.
    return showLabel ? pilula : Tooltip(message: label, child: pilula);
  }
}
