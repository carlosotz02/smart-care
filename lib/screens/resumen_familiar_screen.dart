// =====================================================================
// resumen_familiar_screen.dart - Pantalla 12: Home Familiar (Resumen)
//
// Contenido de pestaña (sin Scaffold propio, vive en FamiliarShellScreen).
// =====================================================================

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/smartcare_theme.dart';
import '../services/supabase_service.dart';
import '../widgets/floating_bottom_nav.dart';
import '../widgets/vital_card.dart';
import '../widgets/mini_mapa.dart';
import '../widgets/pressable_button.dart';

class ResumenFamiliarTabContent extends StatefulWidget {
  const ResumenFamiliarTabContent({super.key});

  @override
  State<ResumenFamiliarTabContent> createState() => _ResumenFamiliarTabContentState();
}

class _ResumenFamiliarTabContentState extends State<ResumenFamiliarTabContent> {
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

  Future<void> _llamar(String numero) async {
    final uri = Uri(scheme: 'tel', path: numero);
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  Future<void> _abrirEmergencia() async {
    final usuarioId = _datos?['usuario_id'] as String?;
    List<Map<String, dynamic>> contactos = [];
    if (usuarioId != null) {
      contactos = await _supabaseService.obtenerContactosEmergenciaDe(usuarioId);
    }
    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: AppColors.fondo,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(color: AppColors.bordeSutil, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 16),
            Text('¿A quién quieres llamar?', style: AppTextStyles.tituloSeccion.copyWith(fontSize: 18)),
            const SizedBox(height: 16),

            ...contactos.map((c) => _OpcionLlamada(
                  titulo: c['nombre'] ?? '',
                  subtitulo: '${c['relacion'] ?? 'Contacto'} · ${c['telefono'] ?? ''}',
                  icono: Icons.person_rounded,
                  onTap: () => _llamar(c['telefono']),
                )),

            if (contactos.isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  'El usuario no tiene contactos de emergencia registrados.',
                  style: AppTextStyles.subtitulo.copyWith(fontSize: 12.5),
                ),
              ),

            _OpcionLlamada(
              titulo: 'Servicios de emergencia',
              subtitulo: '911',
              icono: Icons.local_hospital_rounded,
              destacado: true,
              onTap: () => _llamar('911'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_cargando) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_datos == null) {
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
            ],
          ),
        ),
      );
    }

    final nombre = _datos!['nombre_completo'] ?? 'tu familiar';
    final conectado = _datos!['conectado'] as bool? ?? false;
    final vitales = _datos!['ultimos_vitales'] as Map<String, dynamic>?;
    final eventos = List<Map<String, dynamic>>.from(_datos!['eventos'] ?? []);
    final eventoUbicacion = _datos!['evento_con_ubicacion'] as Map<String, dynamic>?;
    final medicamento = _datos!['proximo_medicamento'] as Map<String, dynamic>?;

    final fc = vitales?['ritmo_cardiaco'];
    final spo2 = vitales?['oxigenacion'];
    final temp = vitales?['temperatura'];

    return RefreshIndicator(
      color: AppColors.acento,
      onRefresh: _cargarDatos,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(24, 20, 24, FloatingBottomNav.alturaAproximada + 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Header: nombre + indicador de conexión ---
            Row(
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
                Row(
                  children: [
                    Container(
                      width: 8, height: 8,
                      decoration: BoxDecoration(
                        color: conectado ? AppColors.acentoSalud : AppColors.textoSecundario.withOpacity(0.4),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      conectado ? 'Conectado' : 'Sin conexión',
                      style: AppTextStyles.subtitulo.copyWith(fontSize: 11.5),
                    ),
                  ],
                ),
              ],
            ).animate().fadeIn(duration: 400.ms),

            const SizedBox(height: 24),

            // --- Vitales, solo lectura ---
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
            ).animate().fadeIn(delay: 100.ms, duration: 400.ms),

            const SizedBox(height: 24),

            // --- Mapa de última ubicación conocida ---
            Text('Última ubicación', style: AppTextStyles.tituloSeccion.copyWith(fontSize: 15)),
            const SizedBox(height: 10),
            MiniMapa(
              latitud: (eventoUbicacion?['latitud'] as num?)?.toDouble(),
              longitud: (eventoUbicacion?['longitud'] as num?)?.toDouble(),
            ).animate().fadeIn(delay: 160.ms, duration: 400.ms),

            const SizedBox(height: 24),

            // --- Medicación del usuario ---
            Text('Medicación', style: AppTextStyles.tituloSeccion.copyWith(fontSize: 15)),
            const SizedBox(height: 10),
            _TarjetaMedicacion(medicamento: medicamento).animate().fadeIn(delay: 220.ms, duration: 400.ms),

            const SizedBox(height: 24),

            // --- Eventos recientes ---
            Text('Eventos recientes', style: AppTextStyles.tituloSeccion.copyWith(fontSize: 15)),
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
              ...eventos.take(3).map((e) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _FilaEvento(evento: e),
                  )),

            const SizedBox(height: 32),

            // --- Botón de emergencia ---
            PressableButton(
              color: AppColors.peligro,
              onPressed: _abrirEmergencia,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.sos_rounded, color: Colors.white, size: 20),
                  const SizedBox(width: 8),
                  Text('Emergencia', style: AppTextStyles.botonPrimario),
                ],
              ),
            ).animate().fadeIn(delay: 280.ms, duration: 400.ms),
          ],
        ),
      ),
    );
  }
}

class _TarjetaMedicacion extends StatelessWidget {
  final Map<String, dynamic>? medicamento;
  const _TarjetaMedicacion({required this.medicamento});

  @override
  Widget build(BuildContext context) {
    if (medicamento == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.superficie,
          borderRadius: BorderRadius.circular(AppRadius.tarjeta),
          border: Border.all(color: AppColors.bordeSutil),
        ),
        child: Text('Sin medicamentos programados', style: AppTextStyles.subtitulo.copyWith(fontSize: 13)),
      );
    }

    final hora = (medicamento!['hora'] as String?)?.substring(0, 5) ?? '';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.superficie,
        borderRadius: BorderRadius.circular(AppRadius.tarjeta),
        border: Border.all(color: AppColors.bordeSutil),
      ),
      child: Row(
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(color: AppColors.acentoAlerta.withOpacity(0.10), borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.medication_rounded, color: AppColors.acentoAlerta, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(medicamento!['nombre'] ?? '', style: AppTextStyles.cuerpo.copyWith(fontWeight: FontWeight.w600)),
                Text('${medicamento!['dosis'] ?? ''} · $hora', style: AppTextStyles.subtitulo.copyWith(fontSize: 12)),
              ],
            ),
          ),
          GestureDetector(
            onTap: () {
              // TODO: enviar notificación push real al usuario cuando
              // exista el sistema de notificaciones push (ver TODO
              // similar en el firmware para BLE/WIFI).
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Recordatorio enviado (simulado)', style: AppTextStyles.cuerpo.copyWith(color: Colors.white))),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(color: AppColors.acento.withOpacity(0.10), borderRadius: BorderRadius.circular(AppRadius.capsula)),
              child: Text('Recordar', style: AppTextStyles.cuerpo.copyWith(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.acento)),
            ),
          ),
        ],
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
    final tieneUbicacion = evento['latitud'] != null;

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
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tipo.replaceAll('_', ' '), style: AppTextStyles.cuerpo.copyWith(fontSize: 13)),
                Text(_tiempoRelativo(evento['creado_en']), style: AppTextStyles.subtitulo.copyWith(fontSize: 11)),
              ],
            ),
          ),
          if (tieneUbicacion) Icon(Icons.location_on_rounded, size: 16, color: AppColors.textoSecundario),
        ],
      ),
    );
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

class _OpcionLlamada extends StatelessWidget {
  final String titulo;
  final String subtitulo;
  final IconData icono;
  final VoidCallback onTap;
  final bool destacado;

  const _OpcionLlamada({
    required this.titulo,
    required this.subtitulo,
    required this.icono,
    required this.onTap,
    this.destacado = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: destacado ? AppColors.peligro.withOpacity(0.08) : AppColors.superficie,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: destacado ? AppColors.peligro.withOpacity(0.3) : AppColors.bordeSutil),
          ),
          child: Row(
            children: [
              Icon(icono, size: 20, color: destacado ? AppColors.peligro : AppColors.acento),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(titulo, style: AppTextStyles.cuerpo.copyWith(fontWeight: FontWeight.w600, fontSize: 13.5)),
                    Text(subtitulo, style: AppTextStyles.subtitulo.copyWith(fontSize: 11.5)),
                  ],
                ),
              ),
              Icon(Icons.call_rounded, size: 18, color: destacado ? AppColors.peligro : AppColors.textoSecundario),
            ],
          ),
        ),
      ),
    );
  }
}