// =====================================================================
// soft_blob_background.dart
// Decoración de fondo con moderación: UNA mancha de color, muy
// difuminada, muy baja opacidad. No es un mesh gradient vistoso -
// es el mismo truco que usa Apple en fondos "vacíos" para que no
// se sientan planos, sin que se note que hay color ahí hasta que
// lo miras con atención.
// =====================================================================

import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/smartcare_theme.dart';

class SoftBlobBackground extends StatelessWidget {
  final Widget child;

  const SoftBlobBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(child: Container(color: AppColors.fondo)),

        // Una sola mancha, arriba a la derecha, muy sutil
        Positioned(
          top: -80,
          right: -60,
          child: ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 90, sigmaY: 90),
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.acento.withOpacity(0.10),
              ),
            ),
          ),
        ),

        // Segunda mancha, mucho más tenue, abajo a la izquierda
        Positioned(
          bottom: -100,
          left: -80,
          child: ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 100, sigmaY: 100),
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.acentoSalud.withOpacity(0.06),
              ),
            ),
          ),
        ),

        child,
      ],
    );
  }
}