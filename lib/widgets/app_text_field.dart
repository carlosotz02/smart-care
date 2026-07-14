// =====================================================================
// app_text_field.dart
// =====================================================================

import 'package:flutter/material.dart';
import '../theme/smartcare_theme.dart';

class AppTextField extends StatelessWidget {
  final TextEditingController controller;
  final String etiqueta;
  final IconData icono;
  final Widget? iconoFinal;
  final bool ocultarTexto;
  final TextInputType? tipoTeclado;
  final String? Function(String?)? validador;

  const AppTextField({
    super.key,
    required this.controller,
    required this.etiqueta,
    required this.icono,
    this.iconoFinal,
    this.ocultarTexto = false,
    this.tipoTeclado,
    this.validador,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: ocultarTexto,
      keyboardType: tipoTeclado,
      validator: validador,
      style: AppTextStyles.cuerpo,
      decoration: InputDecoration(
        labelText: etiqueta,
        labelStyle: AppTextStyles.subtitulo.copyWith(fontSize: 14),
        prefixIcon: Icon(icono, color: AppColors.textoSecundario, size: 20),
        suffixIcon: iconoFinal,
        filled: true,
        fillColor: AppColors.superficie,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.bordeSutil),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.bordeSutil),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.acento, width: 1.5),
        ),
      ),
    );
  }
}