import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';

/// Troca de tema com uma bolha que cresce a partir de onde se tocou.
///
/// Antes de trocar, fotografa a tela no tema atual e a mantém por cima; o tema
/// novo já fica desenhado embaixo e é revelado por um círculo que se abre do
/// ponto do toque até cobrir a tela.
class ThemeReveal extends StatefulWidget {
  final Widget child;

  const ThemeReveal({super.key, required this.child});

  static ThemeRevealState of(BuildContext context) => context.findAncestorStateOfType<ThemeRevealState>()!;

  @override
  State<ThemeReveal> createState() => ThemeRevealState();
}

class ThemeRevealState extends State<ThemeReveal> with SingleTickerProviderStateMixin {
  final GlobalKey _fronteira = GlobalKey();
  late final AnimationController _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 650));

  ui.Image? _telaAnterior;
  late final Animation<double> _curva = CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic);
  Offset _origem = Offset.zero;

  /// Fotografa a tela, aplica [trocarTema] e anima a revelação a partir de
  /// [origem] (coordenadas globais). Se a foto falhar, só troca o tema.
  void trocar(Offset origem, VoidCallback trocarTema) {
    if (_telaAnterior != null) return;

    // toImageSync deixa a foto na GPU. O toImage assíncrono copiava a tela
    // inteira da GPU para a CPU antes de começar, e era esse o soluço inicial.
    final limite = _fronteira.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    ui.Image? foto;
    try {
      foto = limite?.toImageSync(pixelRatio: MediaQuery.devicePixelRatioOf(context));
    } catch (_) {
      foto = null;
    }
    if (foto == null) {
      trocarTema();
      return;
    }

    _controller.value = 0;
    setState(() {
      _telaAnterior = foto;
      _origem = origem;
    });
    trocarTema();

    // A animação só começa no frame seguinte: o rebuild pesado do tema novo
    // acontece enquanto a foto ainda cobre a tela inteira, sem aparecer.
    SchedulerBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await _controller.forward(from: 0);
      if (!mounted) return;
      setState(() {
        _telaAnterior?.dispose();
        _telaAnterior = null;
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _telaAnterior?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        RepaintBoundary(key: _fronteira, child: widget.child),
        if (_telaAnterior != null)
          Positioned.fill(
            // A foto é só imagem: os toques passam direto para a tela nova.
            child: IgnorePointer(
              // Camada própria e só repintura (sem rebuild) a cada frame: a
              // tela de baixo não é redesenhada durante a animação.
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: _RevelacaoPainter(imagem: _telaAnterior!, origem: _origem, animacao: _curva),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Desenha a tela antiga com um furo circular crescendo em [origem].
class _RevelacaoPainter extends CustomPainter {
  final ui.Image imagem;
  final Offset origem;
  final Animation<double> animacao;

  _RevelacaoPainter({required this.imagem, required this.origem, required this.animacao}) : super(repaint: animacao);

  @override
  void paint(Canvas canvas, Size size) {
    // Raio que alcança o canto mais distante do toque.
    final cantos = [Offset.zero, Offset(size.width, 0), Offset(0, size.height), Offset(size.width, size.height)];
    final raioMaximo = cantos.map((c) => (c - origem).distance).reduce(math.max);

    final tela = Offset.zero & size;
    final furo = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(tela)
      ..addOval(Rect.fromCircle(center: origem, radius: raioMaximo * animacao.value));

    canvas.clipPath(furo);
    canvas.drawImageRect(imagem, Offset.zero & Size(imagem.width.toDouble(), imagem.height.toDouble()), tela, Paint()..filterQuality = FilterQuality.medium);
  }

  @override
  bool shouldRepaint(_RevelacaoPainter old) => old.imagem != imagem || old.origem != origem || old.animacao != animacao;
}
