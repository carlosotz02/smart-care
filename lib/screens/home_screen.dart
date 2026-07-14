// =====================================================================
// home_screen.dart - Contenido de la pestaña Home (Usuario - Dashboard)
//
// Este archivo YA NO tiene Scaffold, fondo, ni nav propios - vive
// dentro de MainShellScreen, que es quien mantiene el nav flotante
// persistente entre pestañas (así no se "recarga" al cambiar de tab).
// =====================================================================

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/smartcare_theme.dart';
import '../services/supabase_service.dart';
import '../widgets/floating_bottom_nav.dart';
import '../widgets/vital_card.dart';
import '../widgets/vitals_trend_chart.dart';
import '../widgets/skeleton_loader.dart';
import '../widgets/placeholder_screen.dart';

class HomeTabContent extends StatefulWidget {
  const HomeTabContent({super.key});

  @override
  State<HomeTabContent> createState() => _HomeTabContentState();
}

class _HomeTabContentState extends State<HomeTabContent> {
  final _supabaseService = SupabaseService();

  bool _cargando = true;
  Map<String, dynamic>? _perfil;
  Map<String, dynamic>? _ultimosVitales;
  List<Map<String, dynamic>> _historialVitales = [];
  Map<String, dynamic>? _proximoMedicamento;
  List<Map<String, dynamic>> _eventos = [];
  bool _confirmandoMedicamento = false;

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    final resultados = await Future.wait([
      _supabaseService.obtenerPerfil(),
      _supabaseService.obtenerUltimosVitales(),
      _supabaseService.obtenerHistorialVitales(limite: 12),
      _supabaseService.obtenerProximoMedicamento(),
      _supabaseService.obtenerUltimosEventos(limite: 2),
    ]);

    if (!mounted) return;
    setState(() {
      _perfil = resultados[0] as Map<String, dynamic>?;
      _ultimosVitales = resultados[1] as Map<String, dynamic>?;
      _historialVitales = resultados[2] as List<Map<String, dynamic>>;
      _proximoMedicamento = resultados[3] as Map<String, dynamic>?;
      _eventos = resultados[4] as List<Map<String, dynamic>>;
      _cargando = false;
    });
  }

  Future<void> _confirmarToma() async {
    if (_proximoMedicamento == null) return;
    setState(() => _confirmandoMedicamento = true);
    final ok = await _supabaseService.confirmarTomaMedicamento(_proximoMedicamento!['id']);
    if (!mounted) return;
    setState(() => _confirmandoMedicamento = false);
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Toma confirmada', style: AppTextStyles.cuerpo.copyWith(color: Colors.white))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_cargando) return const SkeletonHomeDashboard();

    final nombre = (_perfil?['nombre_completo'] as String?)?.split(' ').first ?? '';
    final fc = _ultimosVitales?['ritmo_cardiaco'];
    final spo2 = _ultimosVitales?['oxigenacion'];
    final temp = _ultimosVitales?['temperatura'];

    return Stack(
      children: [
        RefreshIndicator(
          color: AppColors.acento,
          onRefresh: _cargarDatos,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(24, 20, 24, FloatingBottomNav.alturaAproximada + 90),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Hola, $nombre', style: AppTextStyles.titulo.copyWith(fontSize: 26))
                    .animate().fadeIn(duration: 400.ms),
                const SizedBox(height: 4),
                Text(_fechaLegible(), style: AppTextStyles.subtitulo)
                    .animate().fadeIn(delay: 80.ms, duration: 400.ms),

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
                ).animate().fadeIn(delay: 150.ms, duration: 400.ms),

                const SizedBox(height: 24),
                Text('Tendencia de ritmo cardíaco', style: AppTextStyles.tituloSeccion.copyWith(fontSize: 15)),
                const SizedBox(height: 10),
                VitalsTrendChart(
                  valores: _historialVitales
                      .map((v) => (v['ritmo_cardiaco'] as num?)?.toDouble())
                      .whereType<double>()
                      .toList(),
                ).animate().fadeIn(delay: 220.ms, duration: 400.ms),

                const SizedBox(height: 24),
                _TarjetaMedicamento(
                  medicamento: _proximoMedicamento,
                  confirmando: _confirmandoMedicamento,
                  onConfirmar: _confirmarToma,
                ).animate().fadeIn(delay: 290.ms, duration: 400.ms),

                const SizedBox(height: 24),
                Text('Últimos eventos', style: AppTextStyles.tituloSeccion.copyWith(fontSize: 15)),
                const SizedBox(height: 10),
                if (_eventos.isEmpty)
                  _TarjetaVacia(texto: 'Sin eventos registrados todavía')
                else
                  ..._eventos.map((e) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _TarjetaEvento(evento: e),
                      )),
              ],
            ),
          ),
        ),

        // Botón SOS flotante, arriba del nav (el nav en sí ya no vive
        // aquí, vive en el shell persistente)
        Positioned(
          right: 20,
          bottom: FloatingBottomNav.alturaAproximada + 12,
          child: _BotonSOS(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const PlaceholderScreen(titulo: 'Alerta SOS')),
              );
            },
          ),
        ),
      ],
    );
  }

  String _fechaLegible() {
    const dias = ['Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes', 'Sábado', 'Domingo'];
    const meses = [
      'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio',
      'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre'
    ];
    final ahora = DateTime.now();
    return '${dias[ahora.weekday - 1]}, ${ahora.day} de ${meses[ahora.month - 1]}';
  }
}

// ---------------------------------------------------------------
// Tarjeta de próxima medicación
// ---------------------------------------------------------------
class _TarjetaMedicamento extends StatelessWidget {
  final Map<String, dynamic>? medicamento;
  final bool confirmando;
  final VoidCallback onConfirmar;

  const _TarjetaMedicamento({required this.medicamento, required this.confirmando, required this.onConfirmar});

  @override
  Widget build(BuildContext context) {
    if (medicamento == null) {
      return _TarjetaVacia(texto: 'No tienes medicamentos programados');
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.superficie,
        borderRadius: BorderRadius.circular(AppRadius.tarjeta),
        border: Border.all(color: AppColors.bordeSutil),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.acentoAlerta.withOpacity(0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.medication_rounded, color: AppColors.acentoAlerta, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(medicamento!['nombre'] ?? '', style: AppTextStyles.cuerpo.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(
                  '${medicamento!['dosis'] ?? ''} · ${_formatearHora(medicamento!['hora'])}',
                  style: AppTextStyles.subtitulo.copyWith(fontSize: 12.5),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: confirmando ? null : onConfirmar,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.acento,
                borderRadius: BorderRadius.circular(AppRadius.capsula),
              ),
              child: confirmando
                  ? const SizedBox(
                      width: 14, height: 14,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                    )
                  : Text('Confirmar', style: AppTextStyles.cuerpo.copyWith(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }

  String _formatearHora(String? hora) {
    if (hora == null || hora.length < 5) return '';
    return hora.substring(0, 5);
  }
}

// ---------------------------------------------------------------
// Tarjeta de evento reciente
// ---------------------------------------------------------------
class _TarjetaEvento extends StatelessWidget {
  final Map<String, dynamic> evento;
  const _TarjetaEvento({required this.evento});

  @override
  Widget build(BuildContext context) {
    final tipo = evento['tipo'] as String? ?? '';
    final esCaida = tipo.contains('caida');
    final descripcion = evento['descripcion'] as String? ?? _descripcionPorTipo(tipo);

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
          Expanded(child: Text(descripcion, style: AppTextStyles.cuerpo.copyWith(fontSize: 13))),
          Text(_tiempoRelativo(evento['creado_en']), style: AppTextStyles.subtitulo.copyWith(fontSize: 11)),
        ],
      ),
    );
  }

  String _descripcionPorTipo(String tipo) {
    switch (tipo) {
      case 'caida_confirmada':
        return 'Caída detectada';
      case 'caida_leve':
        return 'Impacto leve detectado';
      case 'sos_manual':
        return 'Alerta SOS activada';
      case 'fc_alta':
        return 'Frecuencia cardíaca alta';
      case 'fc_baja':
        return 'Frecuencia cardíaca baja';
      case 'spo2_baja':
        return 'Oxigenación baja';
      default:
        return 'Evento registrado';
    }
  }

  String _tiempoRelativo(String? iso) {
    if (iso == null) return '';
    final fecha = DateTime.tryParse(iso);
    if (fecha == null) return '';
    final diferencia = DateTime.now().difference(fecha);
    if (diferencia.inMinutes < 60) return 'hace ${diferencia.inMinutes}m';
    if (diferencia.inHours < 24) return 'hace ${diferencia.inHours}h';
    return 'hace ${diferencia.inDays}d';
  }
}

class _TarjetaVacia extends StatelessWidget {
  final String texto;
  const _TarjetaVacia({required this.texto});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.superficie,
        borderRadius: BorderRadius.circular(AppRadius.tarjeta),
        border: Border.all(color: AppColors.bordeSutil),
      ),
      child: Text(texto, style: AppTextStyles.subtitulo.copyWith(fontSize: 13)),
    );
  }
}

// ---------------------------------------------------------------
// Botón SOS flotante
// ---------------------------------------------------------------
class _BotonSOS extends StatefulWidget {
  final VoidCallback onTap;
  const _BotonSOS({required this.onTap});

  @override
  State<_BotonSOS> createState() => _BotonSOSState();
}

class _BotonSOSState extends State<_BotonSOS> {
  double _escala = 1.0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _escala = 0.92),
      onTapUp: (_) => setState(() => _escala = 1.0),
      onTapCancel: () => setState(() => _escala = 1.0),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _escala,
        duration: const Duration(milliseconds: 120),
        child: Container(
          width: 58,
          height: 58,
          decoration: BoxDecoration(
            color: AppColors.peligro,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(color: AppColors.peligro.withOpacity(0.35), blurRadius: 18, offset: const Offset(0, 6)),
            ],
          ),
          child: const Icon(Icons.sos_rounded, color: Colors.white, size: 26),
        ),
      ),
    );
  }
}