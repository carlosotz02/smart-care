// =====================================================================
// vitals_trend_chart.dart
// Sparkline simple, sin ejes ni cuadrícula - consistente con el
// lenguaje minimalista del resto de la app. Sin datos, muestra un
// estado vacío honesto en vez de inventar una curva.
// =====================================================================

import 'package:flutter/material.dart';
import '../theme/smartcare_theme.dart';

class VitalsTrendChart extends StatelessWidget {
  final List<double> valores;
  final Color color;

  const VitalsTrendChart({super.key, required this.valores, this.color = AppColors.acentoSalud});

  @override
  Widget build(BuildContext context) {
    if (valores.length < 2) {
      return Container(
        height: 140,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.superficie,
          borderRadius: BorderRadius.circular(AppRadius.tarjeta),
          border: Border.all(color: AppColors.bordeSutil),
        ),
        child: Text(
          'Aún no hay suficiente historial',
          style: AppTextStyles.subtitulo.copyWith(fontSize: 13),
        ),
      );
    }

    return Container(
      height: 140,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.superficie,
        borderRadius: BorderRadius.circular(AppRadius.tarjeta),
        border: Border.all(color: AppColors.bordeSutil),
      ),
      child: CustomPaint(
        size: Size.infinite,
        painter: _SparklinePainter(valores: valores, color: color),
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  final List<double> valores;
  final Color color;

  _SparklinePainter({required this.valores, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final minimo = valores.reduce((a, b) => a < b ? a : b);
    final maximo = valores.reduce((a, b) => a > b ? a : b);
    final rango = (maximo - minimo).abs() < 0.001 ? 1 : (maximo - minimo);

    final pintura = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path();
    for (int i = 0; i < valores.length; i++) {
      final x = size.width * (i / (valores.length - 1));
      final normalizado = (valores[i] - minimo) / rango;
      final y = size.height - (normalizado * size.height * 0.8) - size.height * 0.1;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(path, pintura);

    // Relleno degradado suave debajo de la línea
    final pathRelleno = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      pathRelleno,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [color.withOpacity(0.12), color.withOpacity(0.0)],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );

    // Punto final destacado
    final ultimoX = size.width;
    final normalizadoUltimo = (valores.last - minimo) / rango;
    final ultimoY = size.height - (normalizadoUltimo * size.height * 0.8) - size.height * 0.1;
    canvas.drawCircle(Offset(ultimoX, ultimoY), 4, Paint()..color = color);
    canvas.drawCircle(Offset(ultimoX, ultimoY), 7, Paint()..color = color.withOpacity(0.18));
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) => oldDelegate.valores != valores;
}