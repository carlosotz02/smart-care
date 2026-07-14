// =====================================================================
// medicacion_screen.dart - Pantalla 8: Medicación (Lista y Programación)
//
// Contenido de pestaña (sin Scaffold propio, vive en MainShellScreen).
// =====================================================================

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/smartcare_theme.dart';
import '../services/supabase_service.dart';
import '../widgets/floating_bottom_nav.dart';
import '../widgets/app_text_field.dart';
import '../widgets/pressable_button.dart';
import '../widgets/skeleton_loader.dart';

const _opcionesFrecuencia = ['diario', 'dias_alternos', 'semanal'];
const _etiquetasFrecuencia = {
  'diario': 'Diario',
  'dias_alternos': 'Días alternos',
  'semanal': 'Semanal',
};

class MedicacionTabContent extends StatefulWidget {
  const MedicacionTabContent({super.key});

  @override
  State<MedicacionTabContent> createState() => _MedicacionTabContentState();
}

class _MedicacionTabContentState extends State<MedicacionTabContent> {
  final _supabaseService = SupabaseService();

  bool _cargando = true;
  List<Map<String, dynamic>> _medicamentos = [];
  Set<String> _idsTomadosHoy = {};

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    setState(() => _cargando = true);
    final resultados = await Future.wait([
      _supabaseService.obtenerMedicamentos(),
      _supabaseService.obtenerIdsTomadosHoy(),
    ]);
    if (!mounted) return;
    setState(() {
      _medicamentos = resultados[0] as List<Map<String, dynamic>>;
      _idsTomadosHoy = resultados[1] as Set<String>;
      _cargando = false;
    });
  }

  Future<void> _confirmarToma(String medicamentoId) async {
    final ok = await _supabaseService.confirmarTomaMedicamento(medicamentoId);
    if (ok) {
      setState(() => _idsTomadosHoy.add(medicamentoId));
    }
  }

  void _abrirFormulario({Map<String, dynamic>? medicamentoExistente}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _FormularioMedicamento(
        medicamentoExistente: medicamentoExistente,
        onGuardado: _cargarDatos,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_cargando) return const SkeletonMedicacionScreen();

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
                Text('Mis medicamentos', style: AppTextStyles.titulo.copyWith(fontSize: 24))
                    .animate().fadeIn(duration: 400.ms),
                const SizedBox(height: 20),

                if (_medicamentos.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.superficie,
                      borderRadius: BorderRadius.circular(AppRadius.tarjeta),
                      border: Border.all(color: AppColors.bordeSutil),
                    ),
                    child: Column(
                      children: [
                        Icon(Icons.medication_outlined, color: AppColors.textoSecundario, size: 32),
                        const SizedBox(height: 12),
                        Text(
                          'Aún no tienes medicamentos registrados',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.subtitulo.copyWith(fontSize: 13),
                        ),
                      ],
                    ),
                  )
                else
                  ...List.generate(_medicamentos.length, (i) {
                    final med = _medicamentos[i];
                    final tomado = _idsTomadosHoy.contains(med['id']);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _TarjetaMedicamento(
                        medicamento: med,
                        tomado: tomado,
                        onConfirmar: () => _confirmarToma(med['id']),
                        onEditar: () => _abrirFormulario(medicamentoExistente: med),
                      ),
                    ).animate().fadeIn(delay: (i * 60).ms, duration: 350.ms);
                  }),
              ],
            ),
          ),
        ),

        // Botón flotante "+ Agregar medicamento", arriba del nav
        Positioned(
          right: 20,
          bottom: FloatingBottomNav.alturaAproximada + 12,
          child: GestureDetector(
            onTap: () => _abrirFormulario(),
            child: Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: AppColors.acento,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: AppColors.acento.withOpacity(0.30), blurRadius: 16, offset: const Offset(0, 6)),
                ],
              ),
              child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------
// Tarjeta de medicamento con estado tomado/pendiente
// ---------------------------------------------------------------
class _TarjetaMedicamento extends StatelessWidget {
  final Map<String, dynamic> medicamento;
  final bool tomado;
  final VoidCallback onConfirmar;
  final VoidCallback onEditar;

  const _TarjetaMedicamento({
    required this.medicamento,
    required this.tomado,
    required this.onConfirmar,
    required this.onEditar,
  });

  @override
  Widget build(BuildContext context) {
    final hora = (medicamento['hora'] as String?)?.substring(0, 5) ?? '';
    final frecuencia = _etiquetasFrecuencia[medicamento['frecuencia']] ?? medicamento['frecuencia'] ?? '';

    return GestureDetector(
      onTap: onEditar,
      child: Container(
        padding: const EdgeInsets.all(16),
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
                  Text(
                    medicamento['nombre'] ?? '',
                    style: AppTextStyles.cuerpo.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${medicamento['dosis'] ?? ''} · $hora · $frecuencia',
                    style: AppTextStyles.subtitulo.copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: tomado ? null : onConfirmar,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: tomado ? AppColors.acentoSalud.withOpacity(0.12) : AppColors.acento.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(AppRadius.capsula),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      tomado ? Icons.check_circle_rounded : Icons.access_time_rounded,
                      size: 14,
                      color: tomado ? AppColors.acentoSalud : AppColors.acento,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      tomado ? 'Tomado' : 'Pendiente',
                      style: AppTextStyles.cuerpo.copyWith(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: tomado ? AppColors.acentoSalud : AppColors.acento,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------
// Formulario de agregar/editar medicamento (bottom sheet)
// ---------------------------------------------------------------
class _FormularioMedicamento extends StatefulWidget {
  final Map<String, dynamic>? medicamentoExistente;
  final VoidCallback onGuardado;

  const _FormularioMedicamento({this.medicamentoExistente, required this.onGuardado});

  @override
  State<_FormularioMedicamento> createState() => _FormularioMedicamentoState();
}

class _FormularioMedicamentoState extends State<_FormularioMedicamento> {
  final _supabaseService = SupabaseService();
  final _formKey = GlobalKey<FormState>();
  late final _nombreController = TextEditingController(text: widget.medicamentoExistente?['nombre'] ?? '');
  late final _dosisController = TextEditingController(text: widget.medicamentoExistente?['dosis'] ?? '');
  late final _notasController = TextEditingController(text: widget.medicamentoExistente?['notas'] ?? '');

  late TimeOfDay _hora = _parsearHoraExistente();
  late String _frecuencia = widget.medicamentoExistente?['frecuencia'] ?? 'diario';
  bool _guardando = false;
  String? _error;

  bool get _esEdicion => widget.medicamentoExistente != null;

  TimeOfDay _parsearHoraExistente() {
    final horaTexto = widget.medicamentoExistente?['hora'] as String?;
    if (horaTexto == null || horaTexto.length < 5) return TimeOfDay.now();
    final partes = horaTexto.split(':');
    return TimeOfDay(hour: int.parse(partes[0]), minute: int.parse(partes[1]));
  }

  Future<void> _elegirHora() async {
    final elegida = await showTimePicker(context: context, initialTime: _hora);
    if (elegida != null) setState(() => _hora = elegida);
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _guardando = true;
      _error = null;
    });

    final horaTexto = '${_hora.hour.toString().padLeft(2, '0')}:${_hora.minute.toString().padLeft(2, '0')}:00';

    final error = _esEdicion
        ? await _supabaseService.actualizarMedicamento(
            id: widget.medicamentoExistente!['id'],
            nombre: _nombreController.text.trim(),
            dosis: _dosisController.text.trim(),
            hora: horaTexto,
            frecuencia: _frecuencia,
            notas: _notasController.text.trim().isEmpty ? null : _notasController.text.trim(),
          )
        : await _supabaseService.crearMedicamento(
            nombre: _nombreController.text.trim(),
            dosis: _dosisController.text.trim(),
            hora: horaTexto,
            frecuencia: _frecuencia,
            notas: _notasController.text.trim().isEmpty ? null : _notasController.text.trim(),
          );

    if (!mounted) return;
    setState(() => _guardando = false);

    if (error != null) {
      setState(() => _error = error);
      return;
    }

    widget.onGuardado();
    Navigator.of(context).pop();
  }

  Future<void> _eliminar() async {
    setState(() => _guardando = true);
    final ok = await _supabaseService.eliminarMedicamento(widget.medicamentoExistente!['id']);
    if (!mounted) return;
    setState(() => _guardando = false);
    if (ok) {
      widget.onGuardado();
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.fondo,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        child: Form(
          key: _formKey,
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
              Text(
                _esEdicion ? 'Editar medicamento' : 'Nuevo medicamento',
                style: AppTextStyles.tituloSeccion.copyWith(fontSize: 20),
              ),
              const SizedBox(height: 20),

              AppTextField(
                controller: _nombreController,
                etiqueta: 'Nombre',
                icono: Icons.medication_outlined,
                validador: (v) => (v == null || v.trim().isEmpty) ? 'Ingresa el nombre' : null,
              ),
              const SizedBox(height: 14),
              AppTextField(
                controller: _dosisController,
                etiqueta: 'Dosis (ej: 50mg)',
                icono: Icons.science_outlined,
                validador: (v) => (v == null || v.trim().isEmpty) ? 'Ingresa la dosis' : null,
              ),
              const SizedBox(height: 14),

              GestureDetector(
                onTap: _elegirHora,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.superficie,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.bordeSutil),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.access_time_rounded, color: AppColors.textoSecundario, size: 20),
                      const SizedBox(width: 12),
                      Text(_hora.format(context), style: AppTextStyles.cuerpo),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              Wrap(
                spacing: 8,
                children: _opcionesFrecuencia.map((f) {
                  final activo = f == _frecuencia;
                  return GestureDetector(
                    onTap: () => setState(() => _frecuencia = f),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: activo ? AppColors.acento : AppColors.superficie,
                        borderRadius: BorderRadius.circular(AppRadius.capsula),
                        border: Border.all(color: activo ? AppColors.acento : AppColors.bordeSutil),
                      ),
                      child: Text(
                        _etiquetasFrecuencia[f]!,
                        style: AppTextStyles.cuerpo.copyWith(
                          fontSize: 12.5,
                          color: activo ? Colors.white : AppColors.textoSecundario,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),

              AppTextField(
                controller: _notasController,
                etiqueta: 'Notas (opcional)',
                icono: Icons.notes_rounded,
              ),

              if (_error != null) ...[
                const SizedBox(height: 10),
                Text(_error!, style: AppTextStyles.cuerpo.copyWith(color: AppColors.peligro, fontSize: 13)),
              ],

              const SizedBox(height: 20),

              PressableButton(
                onPressed: _guardando ? null : _guardar,
                child: _guardando
                    ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                    : Text(_esEdicion ? 'Guardar cambios' : 'Agregar medicamento', style: AppTextStyles.botonPrimario),
              ),

              if (_esEdicion) ...[
                const SizedBox(height: 12),
                Center(
                  child: TextButton(
                    onPressed: _guardando ? null : _eliminar,
                    child: Text('Eliminar medicamento', style: AppTextStyles.cuerpo.copyWith(color: AppColors.peligro, fontSize: 13)),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}