// =====================================================================
// cuestionario_salud_screen.dart - Pantalla 5: Cuestionario de Salud
//
// IMPORTANTE: esta pantalla solo se muestra UNA VEZ, justo después del
// registro. Por eso:
//   - No hay flecha de regreso a Registro
//   - Se bloquea el gesto de "volver" del sistema (PopScope canPop: false)
//   - Solo hay navegación ADELANTE/ATRÁS entre los 5 pasos internos,
//     nunca hacia afuera del cuestionario
// =====================================================================

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/smartcare_theme.dart';
import '../services/supabase_service.dart';
import '../widgets/app_text_field.dart';
import '../widgets/soft_blob_background.dart';
import '../widgets/pressable_button.dart';
import '../widgets/step_progress_bar.dart';
import 'main_shell_screen.dart';

const _enfermedadesDisponibles = [
  'Diabetes',
  'Hipertensión',
  'Cardiopatía',
  'Respiratoria',
  'Ninguna',
];

const _motivosDeUso = [
  'Prevención',
  'Monitoreo post-operatorio',
  'Asistencia diaria',
  'Otro',
];

class CuestionarioSaludScreen extends StatefulWidget {
  const CuestionarioSaludScreen({super.key});

  @override
  State<CuestionarioSaludScreen> createState() => _CuestionarioSaludScreenState();
}

class _CuestionarioSaludScreenState extends State<CuestionarioSaludScreen> {
  final _supabaseService = SupabaseService();

  int _paso = 1;
  static const _totalPasos = 5;
  bool _guardando = false;
  String? _error;

  // --- Datos recolectados ---
  int _edad = 60;
  final _pesoController = TextEditingController();
  final _alturaController = TextEditingController();
  final Set<String> _enfermedades = {};
  final _enfermedadOtraController = TextEditingController();
  final _medicamentosController = TextEditingController();
  String? _motivoSeleccionado;

  @override
  void dispose() {
    _pesoController.dispose();
    _alturaController.dispose();
    _enfermedadOtraController.dispose();
    _medicamentosController.dispose();
    super.dispose();
  }

  bool get _pasoValido {
    switch (_paso) {
      case 1:
        return _edad >= 1 && _edad <= 120;
      case 2:
        return _pesoController.text.trim().isNotEmpty && _alturaController.text.trim().isNotEmpty;
      case 3:
        return _enfermedades.isNotEmpty;
      case 4:
        return true; // medicamentos es opcional
      case 5:
        return _motivoSeleccionado != null;
      default:
        return false;
    }
  }

  void _siguiente() {
    if (!_pasoValido) {
      setState(() => _error = 'Completa este paso para continuar');
      return;
    }
    setState(() => _error = null);

    if (_paso < _totalPasos) {
      setState(() => _paso++);
    } else {
      _finalizar();
    }
  }

  void _anterior() {
    if (_paso > 1) setState(() => _paso--);
  }

  Future<void> _finalizar() async {
    setState(() {
      _guardando = true;
      _error = null;
    });

    final error = await _supabaseService.guardarPerfilSalud(
      edad: _edad,
      pesoKg: double.tryParse(_pesoController.text.trim()) ?? 0,
      alturaCm: double.tryParse(_alturaController.text.trim()) ?? 0,
      enfermedadesCronicas: _enfermedades.toList(),
      enfermedadOtra: _enfermedadOtraController.text.trim().isEmpty
          ? null
          : _enfermedadOtraController.text.trim(),
      medicamentosHabituales: _medicamentosController.text.trim(),
      motivoUso: _motivoSeleccionado!,
    );

    if (!mounted) return;
    setState(() => _guardando = false);

    if (error != null) {
      setState(() => _error = error);
      return;
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const MainShellScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Bloqueado: no se puede salir del cuestionario con el back del sistema.
      canPop: false,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SoftBlobBackground(
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 24),
                  StepProgressBar(pasoActual: _paso, totalPasos: _totalPasos),
                  const SizedBox(height: 8),
                  Text(
                    'Paso $_paso de $_totalPasos',
                    style: AppTextStyles.subtitulo.copyWith(fontSize: 12),
                  ),
                  const SizedBox(height: 24),

                  Expanded(
                    child: SingleChildScrollView(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        transitionBuilder: (child, animation) => FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: Tween<Offset>(begin: const Offset(0.05, 0), end: Offset.zero)
                                .animate(animation),
                            child: child,
                          ),
                        ),
                        child: KeyedSubtree(
                          key: ValueKey(_paso),
                          child: _construirPaso(),
                        ),
                      ),
                    ),
                  ),

                  if (_error != null) ...[
                    Text(
                      _error!,
                      style: AppTextStyles.cuerpo.copyWith(color: AppColors.peligro, fontSize: 13),
                    ),
                    const SizedBox(height: 8),
                  ],

                  Row(
                    children: [
                      if (_paso > 1) ...[
                        Expanded(
                          child: SizedBox(
                            height: 54,
                            child: OutlinedButton(
                              onPressed: _guardando ? null : _anterior,
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: AppColors.bordeSutil),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(AppRadius.boton),
                                ),
                              ),
                              child: Text('Atrás', style: AppTextStyles.cuerpo.copyWith(fontWeight: FontWeight.w600)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        flex: 2,
                        child: PressableButton(
                          onPressed: _guardando ? null : _siguiente,
                          child: _guardando
                              ? const SizedBox(
                                  width: 22, height: 22,
                                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                                )
                              : Text(
                                  _paso == _totalPasos ? 'Finalizar' : 'Continuar',
                                  style: AppTextStyles.botonPrimario,
                                ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _construirPaso() {
    switch (_paso) {
      case 1:
        return _PasoEdad(
          edad: _edad,
          onCambio: (valor) => setState(() => _edad = valor),
        );
      case 2:
        return _PasoPesoAltura(
          pesoController: _pesoController,
          alturaController: _alturaController,
        );
      case 3:
        return _PasoEnfermedades(
          seleccionadas: _enfermedades,
          controllerOtra: _enfermedadOtraController,
          onCambio: (valor, activo) => setState(() {
            if (activo) {
              _enfermedades.add(valor);
            } else {
              _enfermedades.remove(valor);
            }
          }),
        );
      case 4:
        return _PasoMedicamentos(controller: _medicamentosController);
      case 5:
        return _PasoMotivo(
          seleccionado: _motivoSeleccionado,
          onSeleccionar: (valor) => setState(() => _motivoSeleccionado = valor),
        );
      default:
        return const SizedBox.shrink();
    }
  }
}

// =====================================================================
// PASO 1: Edad
// =====================================================================
class _PasoEdad extends StatelessWidget {
  final int edad;
  final ValueChanged<int> onCambio;

  const _PasoEdad({required this.edad, required this.onCambio});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('¿Cuál es tu edad?', style: AppTextStyles.titulo.copyWith(fontSize: 24)),
        const SizedBox(height: 8),
        Text('Nos ayuda a calibrar los rangos saludables para ti', style: AppTextStyles.subtitulo),
        const SizedBox(height: 40),
        Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _BotonCirculo(icono: Icons.remove_rounded, onTap: () => onCambio((edad - 1).clamp(1, 120))),
              const SizedBox(width: 28),
              Text('$edad', style: AppTextStyles.datoVital.copyWith(fontSize: 56)),
              const SizedBox(width: 28),
              _BotonCirculo(icono: Icons.add_rounded, onTap: () => onCambio((edad + 1).clamp(1, 120))),
            ],
          ),
        ),
      ],
    );
  }
}

class _BotonCirculo extends StatelessWidget {
  final IconData icono;
  final VoidCallback onTap;
  const _BotonCirculo({required this.icono, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.acento.withOpacity(0.08),
          shape: BoxShape.circle,
        ),
        child: Icon(icono, color: AppColors.acento),
      ),
    );
  }
}

// =====================================================================
// PASO 2: Peso y altura
// =====================================================================
class _PasoPesoAltura extends StatelessWidget {
  final TextEditingController pesoController;
  final TextEditingController alturaController;

  const _PasoPesoAltura({required this.pesoController, required this.alturaController});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Peso y altura', style: AppTextStyles.titulo.copyWith(fontSize: 24)),
        const SizedBox(height: 8),
        Text('Para calcular tus rangos de referencia', style: AppTextStyles.subtitulo),
        const SizedBox(height: 28),
        AppTextField(
          controller: pesoController,
          etiqueta: 'Peso (kg)',
          icono: Icons.monitor_weight_outlined,
          tipoTeclado: const TextInputType.numberWithOptions(decimal: true),
        ),
        const SizedBox(height: 16),
        AppTextField(
          controller: alturaController,
          etiqueta: 'Altura (cm)',
          icono: Icons.height_rounded,
          tipoTeclado: const TextInputType.numberWithOptions(decimal: true),
        ),
      ],
    );
  }
}

// =====================================================================
// PASO 3: Enfermedades crónicas
// =====================================================================
class _PasoEnfermedades extends StatelessWidget {
  final Set<String> seleccionadas;
  final TextEditingController controllerOtra;
  final void Function(String valor, bool activo) onCambio;

  const _PasoEnfermedades({
    required this.seleccionadas,
    required this.controllerOtra,
    required this.onCambio,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Condiciones crónicas', style: AppTextStyles.titulo.copyWith(fontSize: 24)),
        const SizedBox(height: 8),
        Text('Selecciona todas las que apliquen', style: AppTextStyles.subtitulo),
        const SizedBox(height: 20),
        ..._enfermedadesDisponibles.map((e) {
          final activo = seleccionadas.contains(e);
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _OpcionSeleccionable(
              texto: e,
              seleccionado: activo,
              onTap: () => onCambio(e, !activo),
            ),
          );
        }),
        const SizedBox(height: 6),
        AppTextField(
          controller: controllerOtra,
          etiqueta: 'Otra (opcional)',
          icono: Icons.edit_outlined,
        ),
      ],
    );
  }
}

// =====================================================================
// PASO 4: Medicamentos habituales
// =====================================================================
class _PasoMedicamentos extends StatelessWidget {
  final TextEditingController controller;
  const _PasoMedicamentos({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Medicamentos habituales', style: AppTextStyles.titulo.copyWith(fontSize: 24)),
        const SizedBox(height: 8),
        Text('Opcional, pero ayuda a tus familiares en caso de emergencia', style: AppTextStyles.subtitulo),
        const SizedBox(height: 28),
        TextField(
          controller: controller,
          maxLines: 4,
          style: AppTextStyles.cuerpo,
          decoration: InputDecoration(
            hintText: 'Ej: Metformina 850mg cada 12h',
            hintStyle: AppTextStyles.subtitulo.copyWith(fontSize: 14),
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
        ),
      ],
    );
  }
}

// =====================================================================
// PASO 5: Motivo de uso
// =====================================================================
class _PasoMotivo extends StatelessWidget {
  final String? seleccionado;
  final ValueChanged<String> onSeleccionar;

  const _PasoMotivo({required this.seleccionado, required this.onSeleccionar});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('¿Para qué usarás SmartCare?', style: AppTextStyles.titulo.copyWith(fontSize: 24)),
        const SizedBox(height: 8),
        Text('Nos ayuda a personalizar tus alertas', style: AppTextStyles.subtitulo),
        const SizedBox(height: 20),
        ..._motivosDeUso.map((m) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _OpcionSeleccionable(
              texto: m,
              seleccionado: seleccionado == m,
              onTap: () => onSeleccionar(m),
            ),
          );
        }),
      ],
    );
  }
}

// =====================================================================
// Opción seleccionable reutilizable (checkbox/radio con estilo propio)
// =====================================================================
class _OpcionSeleccionable extends StatelessWidget {
  final String texto;
  final bool seleccionado;
  final VoidCallback onTap;

  const _OpcionSeleccionable({
    required this.texto,
    required this.seleccionado,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          color: seleccionado ? AppColors.acento.withOpacity(0.08) : AppColors.superficie,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: seleccionado ? AppColors.acento : AppColors.bordeSutil,
            width: seleccionado ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              seleccionado ? Icons.check_circle_rounded : Icons.circle_outlined,
              color: seleccionado ? AppColors.acento : AppColors.textoSecundario.withOpacity(0.4),
              size: 20,
            ),
            const SizedBox(width: 12),
            Text(
              texto,
              style: AppTextStyles.cuerpo.copyWith(
                fontWeight: seleccionado ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}