import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import 'hero_banner.dart';

/// Abas do cabeçalho num controle segmentado de vidro líquido: a lente da aba
/// atual desliza (e pode ser arrastada) entre as opções. Usa as cores do
/// cabeçalho, onde fica.
class PillTabBar extends StatefulWidget {
  final TabController controller;
  final List<String> labels;

  const PillTabBar({super.key, required this.controller, required this.labels});

  @override
  State<PillTabBar> createState() => _PillTabBarState();
}

class _PillTabBarState extends State<PillTabBar> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_mudou);
  }

  @override
  void didUpdateWidget(PillTabBar antigo) {
    super.didUpdateWidget(antigo);
    if (antigo.controller != widget.controller) {
      antigo.controller.removeListener(_mudou);
      widget.controller.addListener(_mudou);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_mudou);
    super.dispose();
  }

  void _mudou() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final destaque = Theme.of(context).colorScheme.primary;
    final cores = HeroColors.of(context);
    final escuro = Theme.of(context).brightness == Brightness.dark;
    const base = TextStyle(fontSize: 14, letterSpacing: 0.2);

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 120.0 * widget.labels.length + 8),
        // Altura fixa: texto muito ampliado não caberia.
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.2,
          child: GlassSegmentedControl(
            useOwnLayer: true,
            segments: [for (final label in widget.labels) GlassSegment(label: label)],
            selectedIndex: widget.controller.index,
            onSegmentSelected: (i) {
              if (i != widget.controller.index) widget.controller.animateTo(i);
            },
            height: 44,
            borderRadius: 22,
            indicatorBorderRadius: 18,
            padding: const EdgeInsets.all(4),
            backgroundColor: (escuro ? Colors.white : Colors.black).withValues(alpha: escuro ? 0.06 : 0.05),
            indicatorColor: destaque.withValues(alpha: escuro ? 0.30 : 0.16),
            labelPadding: const EdgeInsets.symmetric(horizontal: 6),
            selectedTextStyle: base.copyWith(fontWeight: FontWeight.w700, color: cores.foreground),
            unselectedTextStyle: base.copyWith(fontWeight: FontWeight.w500, color: cores.secondaryForeground),
          ),
        ),
      ),
    );
  }
}
