// =====================================================================
// vital_card.dart
// Tarjeta individual de signo vital, usada en scroll horizontal en Home.
// =====================================================================

import 'package:flutter/material.dart';
import '../theme/smartcare_theme.dart';

class VitalCard extends StatelessWidget {
  final IconData icono;
  final String etiqueta;
  final String valor;
  final String unidad;
  final Color color;

  const VitalCard({
    super.key,
    required this.icono,
    required this.etiqueta,
    required this.valor,
    required this.unidad,
    this.color = AppColors.acentoSalud,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 128,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.superficie,
        borderRadius: BorderRadius.circular(AppRadius.tarjeta),
        border: Border.all(color: AppColors.bordeSutil, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color.withOpacity(0.10),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icono, color: color, size: 18),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(valor, style: AppTextStyles.tituloSeccion.copyWith(fontSize: 22)),
              const SizedBox(width: 3),
              Text(unidad, style: AppTextStyles.subtitulo.copyWith(fontSize: 12)),
            ],
          ),
          const SizedBox(height: 2),
          Text(etiqueta, style: AppTextStyles.subtitulo.copyWith(fontSize: 12)),
        ],
      ),
    );
  }
}