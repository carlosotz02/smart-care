// =====================================================================
// pulse_line.dart
// La firma visual de SmartCare: la forma de una señal de acelerómetro
// calmándose. Un solo color (el acento), con un glow sutil detrás del
// punto que la recorre - el único "efecto especial" que se permite
// esta pantalla, hecho a propósito.
// =====================================================================

import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../theme/smartcare_theme.dart';

class PulseLine extends StatefulWidget {
  final double width;
  final double height;
  final bool animado;
  final Color? color;

  const PulseLine({
    super.key,
    this.width = 64,
    this.height = 20,
    this.animado = false,
    this.color,
  });

  @override
  State<PulseLine> createState() => _PulseLineState();
}

class _PulseLineState extends State<PulseLine> with SingleTickerProviderStateMixin {
  AnimationController? _controlador;

  @override
  void initState() {
    super.initState();
    if (widget.animado) {
      _controlador = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 2800),
      )..repeat();
    }
  }

  @override
  void dispose() {
    _controlador?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? AppColors.acento;

    if (!widget.animado) {
      return SizedBox(
        width: widget.width,
        height: widget.height,
        child: CustomPaint(painter: _PulseLinePainter(color: color)),
      );
    }

    return AnimatedBuilder(
      animation: _controlador!,
      builder: (context, _) {
        return SizedBox(
          width: widget.width,
          height: widget.height,
          child: CustomPaint(
            painter: _PulseLinePainter(color: color, posicionPunto: _controlador!.value),
          ),
        );
      },
    );
  }
}

class _PulseLinePainter extends CustomPainter {
  final Color color;
  final double? posicionPunto;

  _PulseLinePainter({required this.color, this.posicionPunto});

  @override
  void paint(Canvas canvas, Size size) {
    final pintura = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path();
    final medioY = size.height / 2;
    final finZonaIrregular = size.width * 0.55;

    path.moveTo(0, medioY);
    path.lineTo(size.width * 0.08, medioY);
    path.lineTo(size.width * 0.14, medioY - size.height * 0.5);
    path.lineTo(size.width * 0.18, medioY + size.height * 0.35);
    path.lineTo(size.width * 0.22, medioY);
    path.lineTo(size.width * 0.32, medioY);
    path.lineTo(size.width * 0.37, medioY - size.height * 0.3);
    path.lineTo(size.width * 0.41, medioY);
    path.lineTo(finZonaIrregular, medioY);
    path.lineTo(size.width, medioY);

    canvas.drawPath(path, pintura);

    if (posicionPunto != null) {
      final t = posicionPunto!;
      Offset posicion;
      if (t < 0.55) {
        final fraccion = t / 0.55;
        posicion = Offset(
          size.width * fraccion,
          medioY - math.sin(fraccion * math.pi * 3) * size.height * 0.28,
        );
      } else {
        posicion = Offset(size.width * t, medioY);
      }

      // Glow sutil detrás del punto - el único "brillo" permitido
      canvas.drawCircle(posicion, 7, Paint()..color = color.withOpacity(0.18));
      canvas.drawCircle(posicion, 3.5, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(covariant _PulseLinePainter oldDelegate) =>
      oldDelegate.posicionPunto != posicionPunto;
}