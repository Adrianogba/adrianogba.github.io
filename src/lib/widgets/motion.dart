import 'package:flutter/material.dart';

/// Curva padrão das entradas: começa rápida e assenta devagar.
const Curve curvaDeEntrada = Cubic(0.2, 0.8, 0.2, 1);

/// Aparece subindo um pouco, uma vez, quando entra na tela. Com [atraso],
/// vários em sequência formam uma cascata. Respeita a opção do sistema de
/// reduzir movimento.
class Entrada extends StatefulWidget {
  final Widget child;
  final Duration atraso;
  final Duration duracao;

  /// Quanto sobe, em pixels.
  final double deslocamento;

  const Entrada({super.key, required this.child, this.atraso = Duration.zero, this.duracao = const Duration(milliseconds: 520), this.deslocamento = 16});

  /// Atraso do item [indice] numa cascata, sem passar de [maximo] para que
  /// listas longas não demorem a aparecer.
  static Duration emCascata(int indice, {int passoMs = 55, int maximoMs = 440}) => Duration(milliseconds: (indice * passoMs).clamp(0, maximoMs));

  @override
  State<Entrada> createState() => _EntradaState();
}

class _EntradaState extends State<Entrada> with SingleTickerProviderStateMixin {
  late final AnimationController _controle = AnimationController(vsync: this, duration: widget.duracao);
  late final Animation<double> _curva = CurvedAnimation(parent: _controle, curve: curvaDeEntrada);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controle.isAnimating || _controle.isCompleted) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controle.value = 1;
    } else {
      // Na abertura do site, espera a tela de carregamento sair; depois disso
      // o primeiro quadro já foi desenhado e a espera termina na hora.
      WidgetsBinding.instance.waitUntilFirstFrameRasterized.then((_) => Future.delayed(widget.atraso)).then((_) {
        if (mounted) _controle.forward();
      });
    }
  }

  @override
  void dispose() {
    _controle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _curva,
      builder: (context, child) {
        final t = _curva.value;
        return Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: Transform.translate(offset: Offset(0, widget.deslocamento * (1 - t)), child: child),
        );
      },
      child: widget.child,
    );
  }
}

/// Levanta um pouco ao passar o mouse, para os cards parecerem tocáveis.
class Flutuar extends StatefulWidget {
  final Widget child;
  final double raio;

  const Flutuar({super.key, required this.child, this.raio = 16});

  @override
  State<Flutuar> createState() => _FlutuarState();
}

class _FlutuarState extends State<Flutuar> {
  bool _sobre = false;

  @override
  Widget build(BuildContext context) {
    final sombra = Theme.of(context).colorScheme.shadow;
    return MouseRegion(
      onEnter: (_) => setState(() => _sobre = true),
      onExit: (_) => setState(() => _sobre = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(0, _sobre ? -4 : 0, 0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(widget.raio),
          boxShadow: [
            BoxShadow(
              color: sombra.withValues(alpha: _sobre ? 0.16 : 0),
              blurRadius: _sobre ? 24 : 8,
              offset: Offset(0, _sobre ? 10 : 2),
            ),
          ],
        ),
        child: widget.child,
      ),
    );
  }
}
