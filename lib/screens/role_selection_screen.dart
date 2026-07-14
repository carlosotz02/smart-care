// =====================================================================
// role_selection_screen.dart - Pantalla 2: Selección de Rol
// =====================================================================

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/smartcare_theme.dart';
import '../widgets/soft_blob_background.dart';
import '../widgets/pulse_line.dart';
import 'login_screen.dart';
import 'qr_scanner_screen.dart';
import '../widgets/nombre_rapido_sheet.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SoftBlobBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Spacer(flex: 2),

                Text('¿Quién eres?', style: AppTextStyles.titulo, textAlign: TextAlign.center)
                    .animate()
                    .fadeIn(duration: 500.ms)
                    .slideY(begin: 0.15, end: 0, duration: 500.ms),

                const SizedBox(height: 12),

                const PulseLine(width: 56, height: 18)
                    .animate()
                    .fadeIn(delay: 150.ms, duration: 500.ms),

                const SizedBox(height: 12),

                Text(
                  'Elige cómo vas a usar SmartCare',
                  style: AppTextStyles.subtitulo,
                  textAlign: TextAlign.center,
                )
                    .animate()
                    .fadeIn(delay: 200.ms, duration: 500.ms),

                const SizedBox(height: 40),

                _TarjetaRol(
                  icono: Icons.favorite_rounded,
                  titulo: 'Soy el usuario',
                  descripcion: 'Voy a usar la pulsera y monitorear mi salud',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                    );
                  },
                )
                    .animate()
                    .fadeIn(delay: 350.ms, duration: 500.ms)
                    .slideY(begin: 0.1, end: 0, delay: 350.ms, duration: 500.ms),

                const SizedBox(height: 14),

                _TarjetaRol(
                  icono: Icons.people_alt_rounded,
                  titulo: 'Soy familiar o cuidador',
                  descripcion: 'Quiero monitorear a alguien más',
                  onTap: () {
                    mostrarHojaNombreRapido(
                      context,
                      onListo: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const QrScannerScreen()),
                        );
                      },
                    );
                  },
                )
                    .animate()
                    .fadeIn(delay: 450.ms, duration: 500.ms)
                    .slideY(begin: 0.1, end: 0, delay: 450.ms, duration: 500.ms),

                const Spacer(flex: 3),

                Text(
                  'Ambos roles pueden gestionar la salud.',
                  style: AppTextStyles.subtitulo.copyWith(fontSize: 12),
                  textAlign: TextAlign.center,
                ).animate().fadeIn(delay: 600.ms, duration: 500.ms),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------
// Tarjeta con leve vidrio (no full blur, solo un tinte translúcido
// + borde fino) y micro-animación de presión al tocar.
// ---------------------------------------------------------------
class _TarjetaRol extends StatefulWidget {
  final IconData icono;
  final String titulo;
  final String descripcion;
  final VoidCallback onTap;

  const _TarjetaRol({
    required this.icono,
    required this.titulo,
    required this.descripcion,
    required this.onTap,
  });

  @override
  State<_TarjetaRol> createState() => _TarjetaRolState();
}

class _TarjetaRolState extends State<_TarjetaRol> {
  double _escala = 1.0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _escala = 0.98),
      onTapUp: (_) => setState(() => _escala = 1.0),
      onTapCancel: () => setState(() => _escala = 1.0),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _escala,
        duration: const Duration(milliseconds: 120),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.tarjeta),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.vidrio,
                borderRadius: BorderRadius.circular(AppRadius.tarjeta),
                border: Border.all(color: AppColors.bordeSutil, width: 1),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.acento.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(widget.icono, color: AppColors.acento, size: 22),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.titulo,
                          style: AppTextStyles.cuerpo.copyWith(fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.descripcion,
                          style: AppTextStyles.subtitulo.copyWith(fontSize: 12.5),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.arrow_forward_ios_rounded, color: AppColors.textoSecundario.withOpacity(0.4), size: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}