// =====================================================================
// salud_screen.dart - Contenido de la pestaña Salud (Gráficos Detallados)
//
// Igual que Home: ya no tiene Scaffold/fondo/nav propios, vive dentro
// de MainShellScreen.
// =====================================================================

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/smartcare_theme.dart';
import '../services/supabase_service.dart';
import '../widgets/floating_bottom_nav.dart';
import '../widgets/segmented_control.dart';
import '../widgets/vitals_trend_chart.dart';
import '../widgets/skeleton_loader.dart';

enum _Parametro { fc, spo2, temp }

class _InfoParametro {
  final String etiqueta;
  final String campo; // nombre de la columna en signos_vitales
  final String unidad;
  final Color color;
  final String rangoSaludable;

  const _InfoParametro(this.etiqueta, this.campo, this.unidad, this.color, this.rangoSaludable);
}

const _infoParametros = {
  _Parametro.fc: _InfoParametro('FC', 'ritmo_cardiaco', 'BPM', AppColors.peligro, '60-100 BPM'),
  _Parametro.spo2: _InfoParametro('SpO2', 'oxigenacion', '%', AppColors.acentoSalud, '95-100%'),
  _Parametro.temp: _InfoParametro('Temp', 'temperatura', '°C', AppColors.acentoAlerta, '36.1-37.2°C'),
};

class SaludTabContent extends StatefulWidget {
  const SaludTabContent({super.key});

  @override
  State<SaludTabContent> createState() => _SaludTabContentState();
}

class _SaludTabContentState extends State<SaludTabContent> {
  final _supabaseService = SupabaseService();

  bool _cargando = true;
  int _periodoIndex = 0; // 0=Hoy, 1=Semana, 2=Mes
  _Parametro _parametro = _Parametro.fc;
  List<Map<String, dynamic>> _datos = [];

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  DateTime _fechaDesde() {
    final ahora = DateTime.now();
    switch (_periodoIndex) {
      case 0:
        return DateTime(ahora.year, ahora.month, ahora.day); // hoy desde medianoche
      case 1:
        return ahora.subtract(const Duration(days: 7));
      default:
        return ahora.subtract(const Duration(days: 30));
    }
  }

  Future<void> _cargarDatos() async {
    setState(() => _cargando = true);
    final datos = await _supabaseService.obtenerVitalesEnRango(_fechaDesde());
    if (!mounted) return;
    setState(() {
      _datos = datos;
      _cargando = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_cargando) return const SkeletonSaludScreen();

    final info = _infoParametros[_parametro]!;
    final valores = _datos
        .map((d) => (d[info.campo] as num?)?.toDouble())
        .whereType<double>()
        .toList();

    final promedio = valores.isEmpty ? null : valores.reduce((a, b) => a + b) / valores.length;
    final maximo = valores.isEmpty ? null : valores.reduce((a, b) => a > b ? a : b);
    final minimo = valores.isEmpty ? null : valores.reduce((a, b) => a < b ? a : b);

    return RefreshIndicator(
      color: AppColors.acento,
      onRefresh: _cargarDatos,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(24, 20, 24, FloatingBottomNav.alturaAproximada + 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tus signos vitales', style: AppTextStyles.titulo.copyWith(fontSize: 24))
                .animate().fadeIn(duration: 400.ms),
            const SizedBox(height: 20),

            SegmentedControl(
              opciones: const ['Hoy', 'Semana', 'Mes'],
              indiceSeleccionado: _periodoIndex,
              onCambiar: (i) {
                setState(() => _periodoIndex = i);
                _cargarDatos();
              },
            ).animate().fadeIn(delay: 80.ms, duration: 400.ms),

            const SizedBox(height: 16),

            SizedBox(
              height: 36,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: _Parametro.values.map((p) {
                  final i = _infoParametros[p]!;
                  final activo = p == _parametro;
                  return Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: GestureDetector(
                      onTap: () => setState(() => _parametro = p),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: activo ? i.color.withOpacity(0.12) : AppColors.superficie,
                          borderRadius: BorderRadius.circular(AppRadius.capsula),
                          border: Border.all(
                            color: activo ? i.color : AppColors.bordeSutil,
                            width: activo ? 1.5 : 1,
                          ),
                        ),
                        child: Text(
                          i.etiqueta,
                          style: AppTextStyles.cuerpo.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: activo ? i.color : AppColors.textoSecundario,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ).animate().fadeIn(delay: 140.ms, duration: 400.ms),

            const SizedBox(height: 20),

            VitalsTrendChart(valores: valores, color: info.color)
                .animate().fadeIn(delay: 200.ms, duration: 400.ms),

            const SizedBox(height: 20),

            Row(
              children: [
                Expanded(child: _TarjetaEstadistica(etiqueta: 'Promedio', valor: promedio, unidad: info.unidad)),
                const SizedBox(width: 10),
                Expanded(child: _TarjetaEstadistica(etiqueta: 'Máximo', valor: maximo, unidad: info.unidad)),
                const SizedBox(width: 10),
                Expanded(child: _TarjetaEstadistica(etiqueta: 'Mínimo', valor: minimo, unidad: info.unidad)),
              ],
            ).animate().fadeIn(delay: 260.ms, duration: 400.ms),

            const SizedBox(height: 12),
            Text(
              'Rango de referencia general: ${info.rangoSaludable}. Consulta a tu médico para tu caso particular.',
              style: AppTextStyles.subtitulo.copyWith(fontSize: 11.5),
            ),

            const SizedBox(height: 28),
            Text('Mediciones recientes', style: AppTextStyles.tituloSeccion.copyWith(fontSize: 15)),
            const SizedBox(height: 12),

            if (_datos.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.superficie,
                  borderRadius: BorderRadius.circular(AppRadius.tarjeta),
                  border: Border.all(color: AppColors.bordeSutil),
                ),
                child: Text(
                  'Sin mediciones en este período',
                  style: AppTextStyles.subtitulo.copyWith(fontSize: 13),
                ),
              )
            else
              ..._datos.reversed.take(15).map((d) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _FilaMedicion(dato: d, info: info),
                  )),
          ],
        ),
      ),
    );
  }
}

class _TarjetaEstadistica extends StatelessWidget {
  final String etiqueta;
  final double? valor;
  final String unidad;

  const _TarjetaEstadistica({required this.etiqueta, required this.valor, required this.unidad});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: AppColors.superficie,
        borderRadius: BorderRadius.circular(AppRadius.tarjeta),
        border: Border.all(color: AppColors.bordeSutil),
      ),
      child: Column(
        children: [
          Text(
            valor != null ? valor!.toStringAsFixed(1) : '--',
            style: AppTextStyles.tituloSeccion.copyWith(fontSize: 18),
          ),
          const SizedBox(height: 2),
          Text(unidad, style: AppTextStyles.subtitulo.copyWith(fontSize: 10.5)),
          const SizedBox(height: 4),
          Text(etiqueta, style: AppTextStyles.subtitulo.copyWith(fontSize: 11)),
        ],
      ),
    );
  }
}

class _FilaMedicion extends StatelessWidget {
  final Map<String, dynamic> dato;
  final _InfoParametro info;

  const _FilaMedicion({required this.dato, required this.info});

  @override
  Widget build(BuildContext context) {
    final valor = (dato[info.campo] as num?)?.toDouble();
    final fecha = DateTime.tryParse(dato['registrado_en'] ?? '');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.superficie,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.bordeSutil),
      ),
      child: Row(
        children: [
          Container(
            width: 6, height: 6,
            decoration: BoxDecoration(color: info.color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              fecha != null ? _formatearFechaHora(fecha) : '--',
              style: AppTextStyles.cuerpo.copyWith(fontSize: 13),
            ),
          ),
          Text(
            valor != null ? '${valor.toStringAsFixed(1)} ${info.unidad}' : '--',
            style: AppTextStyles.cuerpo.copyWith(fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  String _formatearFechaHora(DateTime f) {
    final hora = f.hour.toString().padLeft(2, '0');
    final min = f.minute.toString().padLeft(2, '0');
    return '${f.day}/${f.month} · $hora:$min';
  }
}