// =====================================================================
// placeholder_screen.dart
// Pantalla temporal genérica. Se usa mientras construimos el flujo
// completo, para poder navegar y probar sin errores de compilación.
// =====================================================================

import 'package:flutter/material.dart';
import '../theme/smartcare_theme.dart';

class PlaceholderScreen extends StatelessWidget {
  final String titulo;
  const PlaceholderScreen({super.key, required this.titulo});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.fondo,
      appBar: AppBar(
        backgroundColor: AppColors.fondo,
        elevation: 0,
        title: Text(titulo, style: AppTextStyles.cuerpo),
      ),
      body: Center(
        child: Text(
          'Pantalla "$titulo" pendiente de construir',
          style: AppTextStyles.subtitulo,
        ),
      ),
    );
  }
}