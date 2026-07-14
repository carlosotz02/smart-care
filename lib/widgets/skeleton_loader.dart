// =====================================================================
// skeleton_loader.dart
// Sistema reutilizable de "esqueletos" (placeholders grises animados)
// para cualquier pantalla que esté esperando datos (Supabase, BLE, etc).
//
// Piezas:
//   - SkeletonShimmer: envuelve cualquier composición de SkeletonBox y
//     les aplica una animación de brillo que se desliza (efecto shimmer).
//   - SkeletonBox: un "div gris" individual, con ancho/alto/redondeo.
//   - SkeletonHomeDashboard: ejemplo ya armado imitando el layout del
//     Home (útil de referencia para armar el skeleton de cualquier
//     pantalla nueva más adelante).
//
// Uso típico:
//   isCargando
//     ? const SkeletonHomeDashboard()
//     : HomeDashboardReal(datos: datos)
// =====================================================================

import 'package:flutter/material.dart';
import '../theme/smartcare_theme.dart';

// ---------------------------------------------------------------
// SkeletonBox: la unidad básica, un rectángulo gris redondeado
// ---------------------------------------------------------------
class SkeletonBox extends StatelessWidget {
  final double width;
  final double height;
  final double borderRadius;

  const SkeletonBox({
    super.key,
    this.width = double.infinity,
    required this.height,
    this.borderRadius = 8,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.skeletonBase,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    );
  }
}

// ---------------------------------------------------------------
// SkeletonShimmer: envuelve cualquier grupo de SkeletonBox y les
// pasa una franja de brillo animada por encima, de izquierda a derecha
// ---------------------------------------------------------------
class SkeletonShimmer extends StatefulWidget {
  final Widget child;

  const SkeletonShimmer({super.key, required this.child});

  @override
  State<SkeletonShimmer> createState() => _SkeletonShimmerState();
}

class _SkeletonShimmerState extends State<SkeletonShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controlador;

  @override
  void initState() {
    super.initState();
    _controlador = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controlador,
      builder: (context, child) {
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) {
            final desplazamiento = _controlador.value;
            return LinearGradient(
              colors: [
                AppColors.skeletonBase,
                AppColors.skeletonBrillo,
                AppColors.skeletonBase,
              ],
              stops: const [0.35, 0.5, 0.65],
              begin: Alignment(-1.5 + desplazamiento * 3, 0),
              end: Alignment(1.5 + desplazamiento * 3, 0),
            ).createShader(bounds);
          },
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

// ---------------------------------------------------------------
// EJEMPLO ARMADO: skeleton del Home Dashboard
// (header + 3 tarjetas horizontales + gráfico + tarjeta de medicación
// + lista de eventos) - así se ve mientras Supabase/BLE aún cargan.
// Cuando construyamos el Home real, esto es lo que se muestra antes.
// ---------------------------------------------------------------
class SkeletonHomeDashboard extends StatelessWidget {
  const SkeletonHomeDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return SkeletonShimmer(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: "Hola, [Nombre]"
            const SkeletonBox(width: 160, height: 22),
            const SizedBox(height: 6),
            const SkeletonBox(width: 100, height: 14),
            const SizedBox(height: 24),

            // 3 tarjetas de signos vitales, scroll horizontal
            SizedBox(
              height: 90,
              child: Row(
                children: List.generate(3, (i) {
                  return Padding(
                    padding: EdgeInsets.only(right: i < 2 ? 12 : 0),
                    child: const SkeletonBox(width: 110, height: 90, borderRadius: 12),
                  );
                }),
              ),
            ),
            const SizedBox(height: 24),

            // Gráfico de tendencia
            const SkeletonBox(height: 140, borderRadius: 12),
            const SizedBox(height: 24),

            // Tarjeta "próxima medicación"
            const SkeletonBox(height: 80, borderRadius: 12),
            const SizedBox(height: 16),

            // Tarjeta "últimos eventos" (2 líneas simuladas)
            const SkeletonBox(height: 22, width: 140),
            const SizedBox(height: 10),
            const SkeletonBox(height: 56, borderRadius: 10),
            const SizedBox(height: 10),
            const SkeletonBox(height: 56, borderRadius: 10),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------
// Skeleton de la pantalla Salud: pestañas + selector de parámetro +
// gráfico grande + fila de estadísticas + lista de mediciones.
// ---------------------------------------------------------------
class SkeletonSaludScreen extends StatelessWidget {
  const SkeletonSaludScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SkeletonShimmer(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SkeletonBox(width: 180, height: 22),
            const SizedBox(height: 20),

            // Pestañas Hoy/Semana/Mes
            const SkeletonBox(height: 40, borderRadius: 100),
            const SizedBox(height: 16),

            // Selector de parámetro (3 chips)
            SizedBox(
              height: 34,
              child: Row(
                children: List.generate(3, (i) {
                  return Padding(
                    padding: EdgeInsets.only(right: i < 2 ? 10 : 0),
                    child: const SkeletonBox(width: 80, height: 34, borderRadius: 100),
                  );
                }),
              ),
            ),
            const SizedBox(height: 20),

            // Gráfico grande
            const SkeletonBox(height: 200, borderRadius: 16),
            const SizedBox(height: 20),

            // Fila de estadísticas
            Row(
              children: List.generate(3, (i) {
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: i < 2 ? 10 : 0),
                    child: const SkeletonBox(height: 70, borderRadius: 12),
                  ),
                );
              }),
            ),
            const SizedBox(height: 24),

            const SkeletonBox(width: 160, height: 18),
            const SizedBox(height: 12),
            ...List.generate(4, (i) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: const SkeletonBox(height: 50, borderRadius: 12),
                )),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------
// Skeleton de la pantalla Medicación: título + lista de tarjetas
// ---------------------------------------------------------------
class SkeletonMedicacionScreen extends StatelessWidget {
  const SkeletonMedicacionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SkeletonShimmer(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SkeletonBox(width: 160, height: 22),
            const SizedBox(height: 20),
            ...List.generate(5, (i) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: const SkeletonBox(height: 78, borderRadius: 16),
                )),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------
// Skeleton de la pantalla Ajustes: perfil + secciones
// ---------------------------------------------------------------
class SkeletonAjustesScreen extends StatelessWidget {
  const SkeletonAjustesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SkeletonShimmer(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const SkeletonBox(width: 64, height: 64, borderRadius: 32),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      SkeletonBox(width: 140, height: 18),
                      SizedBox(height: 8),
                      SkeletonBox(width: 180, height: 14),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            ...List.generate(3, (i) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: const SkeletonBox(height: 100, borderRadius: 16),
                )),
          ],
        ),
      ),
    );
  }
}