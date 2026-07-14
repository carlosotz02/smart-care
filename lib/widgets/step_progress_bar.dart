// =====================================================================
// step_progress_bar.dart
// Barra de progreso segmentada (no una barra continua) - se ve más
// clara para saber "voy en el paso 2 de 5" de un vistazo.
// =====================================================================

import 'package:flutter/material.dart';
import '../theme/smartcare_theme.dart';

class StepProgressBar extends StatelessWidget {
  final int pasoActual; // 1-based
  final int totalPasos;

  const StepProgressBar({super.key, required this.pasoActual, required this.totalPasos});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(totalPasos, (i) {
        final activo = i < pasoActual;
        return Expanded(
          child: Container(
            margin: EdgeInsets.only(right: i == totalPasos - 1 ? 0 : 6),
            height: 4,
            decoration: BoxDecoration(
              color: activo ? AppColors.acento : AppColors.bordeSutil,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        );
      }),
    );
  }
}