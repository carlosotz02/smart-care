// =====================================================================
// floating_bottom_nav.dart
// Nav flotante y SUPERPUESTO (no empuja el contenido, va encima con
// Stack + Positioned). El propio widget expone su altura aproximada
// para que la pantalla que lo usa deje espacio al hacer scroll y no
// tape la última tarjeta.
// =====================================================================

import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/smartcare_theme.dart';

class FloatingBottomNav extends StatelessWidget {
  static const alturaAproximada = 96.0; // barra + margen inferior, para que las pantallas reserven espacio

  final int indiceActivo;
  final ValueChanged<int> onCambiar;
  final List<({IconData icono, String etiqueta})> items;

  const FloatingBottomNav({
    super.key,
    required this.indiceActivo,
    required this.onCambiar,
    required this.items,
  });

  static const itemsUsuario = [
    (icono: Icons.home_rounded, etiqueta: 'Inicio'),
    (icono: Icons.favorite_rounded, etiqueta: 'Salud'),
    (icono: Icons.medication_rounded, etiqueta: 'Medicación'),
    (icono: Icons.settings_rounded, etiqueta: 'Ajustes'),
  ];

  static const itemsFamiliar = [
    (icono: Icons.dashboard_rounded, etiqueta: 'Resumen'),
    (icono: Icons.history_rounded, etiqueta: 'Historial'),
    (icono: Icons.medication_rounded, etiqueta: 'Medicación'),
    (icono: Icons.settings_rounded, etiqueta: 'Ajustes'),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.capsula),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            height: 68,
            decoration: BoxDecoration(
              color: AppColors.vidrio,
              borderRadius: BorderRadius.circular(AppRadius.capsula),
              border: Border.all(color: AppColors.vidrioBorde, width: 1),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(items.length, (i) {
                final activo = i == indiceActivo;
                final item = items[i];
                return GestureDetector(
                  onTap: () => onCambiar(i),
                  behavior: HitTestBehavior.opaque,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: activo ? AppColors.acento.withOpacity(0.10) : Colors.transparent,
                      borderRadius: BorderRadius.circular(AppRadius.capsula),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          item.icono,
                          size: 22,
                          color: activo ? AppColors.acento : AppColors.textoSecundario,
                        ),
                        if (activo) ...[
                          const SizedBox(width: 6),
                          Text(
                            item.etiqueta,
                            style: AppTextStyles.cuerpo.copyWith(
                              color: AppColors.acento,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}