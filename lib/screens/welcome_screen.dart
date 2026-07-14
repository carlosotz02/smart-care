// =====================================================================
// welcome_screen.dart - Pantalla 1: Bienvenida
// Minimalismo iOS: fondo casi blanco con una mancha sutil, una cápsula
// de vidrio esmerilado como único momento decorativo, y todo el "wow"
// viene de la animación de entrada en cascada - no del color.
// =====================================================================

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/smartcare_theme.dart';
import '../widgets/soft_blob_background.dart';
import '../widgets/pulse_line.dart';
import '../widgets/pressable_button.dart';
import 'role_selection_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SoftBlobBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(flex: 3),

                Text('SmartCare', style: AppTextStyles.titulo.copyWith(fontSize: 40))
                    .animate()
                    .fadeIn(duration: 600.ms, curve: Curves.easeOut)
                    .slideY(begin: 0.15, end: 0, duration: 600.ms, curve: Curves.easeOut),

                const SizedBox(height: 28),

                // Cápsula de vidrio esmerilado: el único elemento decorativo
                // "especial" de la pantalla, y contiene la firma de marca.
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.capsula),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
                      decoration: BoxDecoration(
                        color: AppColors.vidrio,
                        borderRadius: BorderRadius.circular(AppRadius.capsula),
                        border: Border.all(color: AppColors.vidrioBorde, width: 1),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.acento.withOpacity(0.08),
                            blurRadius: 24,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: const PulseLine(width: 200, height: 40, animado: true),
                    ),
                  ),
                )
                    .animate()
                    .fadeIn(delay: 250.ms, duration: 600.ms)
                    .scale(begin: const Offset(0.9, 0.9), end: const Offset(1, 1), delay: 250.ms, duration: 600.ms, curve: Curves.easeOutBack),

                const SizedBox(height: 28),

                Text(
                  'Tu salud, siempre vigilada.',
                  style: AppTextStyles.subtitulo,
                  textAlign: TextAlign.center,
                )
                    .animate()
                    .fadeIn(delay: 450.ms, duration: 600.ms)
                    .slideY(begin: 0.15, end: 0, delay: 450.ms, duration: 600.ms),

                const Spacer(flex: 4),

                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: PressableButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const RoleSelectionScreen()),
                      );
                    },
                    child: Text('Comenzar', style: AppTextStyles.botonPrimario),
                  ),
                )
                    .animate()
                    .fadeIn(delay: 650.ms, duration: 600.ms)
                    .slideY(begin: 0.15, end: 0, delay: 650.ms, duration: 600.ms),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}