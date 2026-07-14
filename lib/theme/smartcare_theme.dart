// =====================================================================
// smartcare_theme.dart
// Dirección: "minimalismo iOS con un solo acento".
// Fondo casi blanco, UN color con carácter (no una paleta arcoíris),
// vidrio esmerilado usado con moderación (no fondo completo), y el
// "wow" viene del movimiento (ver pulse_line.dart) más que del color.
//
// Requiere en pubspec.yaml:
//   google_fonts: ^6.2.1
//   flutter_animate: ^4.5.0
// =====================================================================

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // --- Base: casi todo vive aquí, en escala de grises cálidos ---
  static const fondo = Color(0xFFFAFAFB);
  static const superficie = Color(0xFFFFFFFF);
  static const textoPrincipal = Color(0xFF16161D);
  static const textoSecundario = Color(0xFF8A8A99);
  static const bordeSutil = Color(0xFFEBEBF0);

  // --- El ÚNICO acento con carácter. Todo lo interactivo lo usa. ---
  static const acento = Color(0xFF5546FF); // índigo eléctrico

  // --- Uso semántico, no decorativo (datos / estado) ---
  static const acentoSalud = Color(0xFF2FBF9F);   // vitales
  static const acentoAlerta = Color(0xFFFFB020);  // advertencia
  static const peligro = Color(0xFFFF4757);       // solo emergencia real

  // --- Vidrio esmerilado (uso puntual, no como fondo general) ---
  static const vidrio = Color(0xCCFFFFFF); // white al 80%
  static const vidrioBorde = Color(0x33FFFFFF);

  static const skeletonBase = Color(0xFFECECF1);
  static const skeletonBrillo = Color(0xFFF6F6F9);
}

class AppTextStyles {
  // "Outfit" - geométrica, redondeada, lo más cercano a SF Pro Rounded
  // disponible libre. Es la que le da el aire "iOS/espacial" que pediste.
  static TextStyle titulo = GoogleFonts.outfit(
    fontSize: 32,
    fontWeight: FontWeight.w600,
    color: AppColors.textoPrincipal,
    letterSpacing: -0.5,
    height: 1.1,
  );

  static TextStyle tituloSeccion = GoogleFonts.outfit(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: AppColors.textoPrincipal,
    letterSpacing: -0.3,
  );

  static TextStyle subtitulo = GoogleFonts.outfit(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    color: AppColors.textoSecundario,
    height: 1.4,
  );

  static TextStyle botonPrimario = GoogleFonts.outfit(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: Colors.white,
    letterSpacing: -0.2,
  );

  static TextStyle cuerpo = GoogleFonts.outfit(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.textoPrincipal,
  );

  static TextStyle datoVital = GoogleFonts.outfit(
    fontSize: 40,
    fontWeight: FontWeight.w700,
    color: AppColors.textoPrincipal,
    letterSpacing: -1,
  );
}

class AppRadius {
  static const boton = 28.0;
  static const tarjeta = 24.0; // radios grandes = más "iOS"
  static const capsula = 100.0;
}