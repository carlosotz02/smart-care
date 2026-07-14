// =====================================================================
// home_familiar_screen.dart - Pantalla 12: Home Familiar (Vista Administrador)
//
// A diferencia del Home del usuario, este es de solo lectura: el
// familiar ve los signos vitales y eventos, pero no puede editar nada
// (RLS en Supabase ya bloquea escritura desde este lado igual, esto
// es solo para que la UI no ofrezca acciones que no van a funcionar).
// =====================================================================

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/smartcare_theme.dart';
import '../services/supabase_service.dart';
import '../widgets/soft_blob_background.dart';
import '../widgets/vital_card.dart';
import '../widgets/pressable_button.dart';
import 'welcome_screen.dart';

class HomeFamiliarScreen extends StatefulWidget {
  const HomeFamiliarScreen({super.key});

  @override
  State<HomeFamiliarScreen> createState() => _HomeFamiliarScreenState();
}

class _HomeFamiliarScreenState extends State<HomeFamiliarScreen> {
  final _supabaseService = SupabaseService();
  bool _cargando = true;
  Map<String, dynamic>? _datos;

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    setState(() => _cargando = true);
    final datos = await _supabaseService.obtenerUsuarioCuidado();
    if (!mounted) return;
    setState(() {
      _datos = datos;
      _cargando = false;
    });
  }

  Future<void> _cerrarSesion() async {
    await _supabaseService.cerrarSesion();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const WelcomeScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SoftBlobBackground(
        child: SafeArea(
          child: _cargando
              ? const Center(child: CircularProgressIndicator())
              : _datos == null
                  ? _SinVinculo(onCerrarSesion: _cerrarSesion)
                  : _ContenidoVinculado(datos: _datos!, onRefrescar: _cargarDatos, onCerrarSesion: _cerrarSesion),
        ),
      ),
    );
  }
}

class _SinVinculo extends StatelessWidget {
  final VoidCallback onCerrarSesion;
  const _SinVinculo({required this.onCerrarSesion});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.people_outline_rounded, size: 40, color: AppColors.textoSecundario),
            const SizedBox(height: 16),
            Text('Aún no cuidas a nadie', style: AppTextStyles.tituloSeccion.copyWith(fontSize: 18)),
            const SizedBox(height: 8),
            Text(
              'Escanea el código QR de un usuario para empezar a monitorear su salud.',
              textAlign: TextAlign.center,
              style: AppTextStyles.subtitulo,
            ),
            const SizedBox(height: 24),
            TextButton(
              onPressed: onCerrarSesion,
              child: Text('Cerrar sesión', style: TextStyle(color: AppColors.peligro)),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContenidoVinculado extends StatelessWidget {
  final Map<String, dynamic> datos;
  final VoidCallback onRefrescar;
  final VoidCallback onCerrarSesion;

  const _ContenidoVinculado({required this.datos, required this.onRefrescar, required this.onCerrarSesion});

  @override
  Widget build(BuildContext context) {
    final nombre = datos['nombre_completo'] ?? 'tu familiar';
    final vitales = datos['ultimos_vitales'] as Map<String, dynamic>?;
    final eventos = List<Map<String, dynamic>>.from(datos['eventos'] ?? []);

    final fc = vitales?['ritmo_cardiaco'];
    final spo2 = vitales?['oxigenacion'];
    final temp = vitales?['temperatura'];

    return RefreshIndicator(
      color: AppColors.acento,
      onRefresh: () async => onRefrescar(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Cuidando a', style: AppTextStyles.subtitulo),
                      Text(nombre, style: AppTextStyles.titulo.copyWith(fontSize: 24)),
                    ],
                  ),
                ),
                Container(
                  width: 10, height: 10,
                  decoration: const BoxDecoration(color: AppColors.acentoSalud, shape: BoxShape.circle),
                ),
              ],
            ).animate().fadeIn(duration: 400.ms),

            const SizedBox(height: 24),

            SizedBox(
              height: 128,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  VitalCard(
                    icono: Icons.favorite_rounded,
                    etiqueta: 'Ritmo cardíaco',
                    valor: fc != null ? '${(fc as num).round()}' : '--',
                    unidad: 'BPM',
                    color: AppColors.peligro,
                  ),
                  const SizedBox(width: 12),
                  VitalCard(
                    icono: Icons.air_rounded,
                    etiqueta: 'Oxigenación',
                    valor: spo2 != null ? '${(spo2 as num).round()}' : '--',
                    unidad: '%',
                    color: AppColors.acentoSalud,
                  ),
                  const SizedBox(width: 12),
                  VitalCard(
                    icono: Icons.thermostat_rounded,
                    etiqueta: 'Temperatura',
                    valor: temp != null ? (temp as num).toStringAsFixed(1) : '--',
                    unidad: '°C',
                    color: AppColors.acentoAlerta,
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 120.ms, duration: 400.ms),

            const SizedBox(height: 28),
            Text('Últimos eventos', style: AppTextStyles.tituloSeccion.copyWith(fontSize: 15)),
            const SizedBox(height: 10),

            if (eventos.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.superficie,
                  borderRadius: BorderRadius.circular(AppRadius.tarjeta),
                  border: Border.all(color: AppColors.bordeSutil),
                ),
                child: Text('Sin eventos registrados todavía', style: AppTextStyles.subtitulo.copyWith(fontSize: 13)),
              )
            else
              ...eventos.map((e) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _FilaEvento(evento: e),
                  )),

            const SizedBox(height: 32),
            PressableButton(
              color: AppColors.peligro,
              onPressed: () {
                // TODO: llamar directo al usuario o marcar como atendido
              },
              child: Text('Contactar ahora', style: AppTextStyles.botonPrimario),
            ).animate().fadeIn(delay: 200.ms, duration: 400.ms),

            const SizedBox(height: 20),
            Center(
              child: TextButton(
                onPressed: onCerrarSesion,
                child: Text('Cerrar sesión', style: TextStyle(color: AppColors.peligro)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilaEvento extends StatelessWidget {
  final Map<String, dynamic> evento;
  const _FilaEvento({required this.evento});

  @override
  Widget build(BuildContext context) {
    final tipo = evento['tipo'] as String? ?? '';
    final esCaida = tipo.contains('caida');
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.superficie,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.bordeSutil),
      ),
      child: Row(
        children: [
          Icon(
            esCaida ? Icons.warning_rounded : Icons.info_rounded,
            color: esCaida ? AppColors.peligro : AppColors.acentoAlerta,
            size: 18,
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(tipo.replaceAll('_', ' '), style: AppTextStyles.cuerpo.copyWith(fontSize: 13))),
        ],
      ),
    );
  }
}