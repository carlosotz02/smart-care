// =====================================================================
// segmented_control.dart
// Selector tipo "pill" con varias opciones, una activa a la vez.
// Reutilizable en cualquier pantalla que necesite este patrón.
// =====================================================================

import 'package:flutter/material.dart';
import '../theme/smartcare_theme.dart';

class SegmentedControl extends StatelessWidget {
  final List<String> opciones;
  final int indiceSeleccionado;
  final ValueChanged<int> onCambiar;

  const SegmentedControl({
    super.key,
    required this.opciones,
    required this.indiceSeleccionado,
    required this.onCambiar,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.superficie,
        borderRadius: BorderRadius.circular(AppRadius.capsula),
        border: Border.all(color: AppColors.bordeSutil),
      ),
      child: Row(
        children: List.generate(opciones.length, (i) {
          final activo = i == indiceSeleccionado;
          return Expanded(
            child: GestureDetector(
              onTap: () => onCambiar(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: BoxDecoration(
                  color: activo ? AppColors.acento : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppRadius.capsula),
                ),
                alignment: Alignment.center,
                child: Text(
                  opciones[i],
                  style: AppTextStyles.cuerpo.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: activo ? Colors.white : AppColors.textoSecundario,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}