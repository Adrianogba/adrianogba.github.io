import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

/// Lâmina de vidro líquido (liquid_glass_widgets): desfoca e refrata o que
/// passa por trás, com reflexo na borda. Leva uma tinta da superfície do tema
/// por baixo para o texto continuar legível sobre qualquer conteúdo.
class FrostedGlassContainer extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;

  /// Quanto da tinta aparece: diálogos, que são lidos, pedem mais.
  final double opacity;

  const FrostedGlassContainer({
    super.key,
    required this.child,
    this.borderRadius = 30,
    this.padding = const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
    this.margin,
    this.opacity = 0.62,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final escuro = theme.brightness == Brightness.dark;
    final tinta = (escuro ? const Color(0xFF1A2332) : Colors.white).withValues(alpha: opacity);

    return Padding(
      padding: margin ?? EdgeInsets.zero,
      child: GlassContainer(
        useOwnLayer: true,
        shape: LiquidRoundedSuperellipse(borderRadius: borderRadius),
        clipBehavior: Clip.antiAlias,
        settings: LiquidGlassSettings(
          thickness: 14,
          blur: 18,
          frost: 6,
          glassColor: tinta.withValues(alpha: tinta.a * 0.4),
          backerColor: tinta,
          lightAngle: 2.356,
          lightIntensity: escuro ? 0.5 : 0.3,
          refractiveIndex: 1.15,
          saturation: 1.2,
          chromaticAberration: 0,
          rimLight: escuro ? 0.5 : 0.3,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}
