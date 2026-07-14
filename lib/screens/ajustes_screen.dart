// =====================================================================
// ajustes_screen.dart - Pantalla 9: Ajustes (Usuario)
// Contenido de pestaña (sin Scaffold propio, vive en MainShellScreen).
// =====================================================================

import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/smartcare_theme.dart';
import '../services/supabase_service.dart';
import '../widgets/floating_bottom_nav.dart';
import '../widgets/app_text_field.dart';
import '../widgets/pressable_button.dart';
import '../widgets/skeleton_loader.dart';
import '../screens/welcome_screen.dart';

class AjustesTabContent extends StatefulWidget {
  const AjustesTabContent({super.key});

  @override
  State<AjustesTabContent> createState() => _AjustesTabContentState();
}

class _AjustesTabContentState extends State<AjustesTabContent> {
  final _supabaseService = SupabaseService();

  bool _cargando = true;
  Map<String, dynamic>? _perfil;
  List<Map<String, dynamic>> _familiares = [];
  List<Map<String, dynamic>> _contactos = [];
  List<Map<String, dynamic>> _dispositivos = [];

  bool _notifAlarmas = true;
  bool _notifRecordatorios = true;
  bool _notifAlertasSalud = true;

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    setState(() => _cargando = true);
    final resultados = await Future.wait([
      _supabaseService.obtenerPerfil(),
      _supabaseService.obtenerFamiliaresVinculados(),
      _supabaseService.obtenerContactosEmergencia(),
      _supabaseService.obtenerDispositivos(),
    ]);
    if (!mounted) return;
    setState(() {
      _perfil = resultados[0] as Map<String, dynamic>?;
      _familiares = resultados[1] as List<Map<String, dynamic>>;
      _contactos = resultados[2] as List<Map<String, dynamic>>;
      _dispositivos = resultados[3] as List<Map<String, dynamic>>;
      _cargando = false;
    });
  }

  void _editarNombre() {
    final controller = TextEditingController(text: _perfil?['nombre_completo'] ?? '');
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _HojaSimple(
        titulo: 'Editar nombre',
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppTextField(controller: controller, etiqueta: 'Nombre completo', icono: Icons.person_outline_rounded),
            const SizedBox(height: 20),
            PressableButton(
              onPressed: () async {
                await _supabaseService.actualizarNombre(controller.text.trim());
                if (context.mounted) Navigator.of(context).pop();
                _cargarDatos();
              },
              child: Text('Guardar', style: AppTextStyles.botonPrimario),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _agregarFamiliar() async {
    final codigo = await _supabaseService.generarCodigoInvitacion();
    if (!mounted) return;
    if (codigo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo generar el código', style: AppTextStyles.cuerpo.copyWith(color: Colors.white))),
      );
      return;
    }
    if (!mounted) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _HojaSimple(
        titulo: 'Agregar familiar',
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Pide a tu familiar que escanee este código desde su app. Vence en 7 días.',
              style: AppTextStyles.subtitulo.copyWith(fontSize: 13),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppRadius.tarjeta),
                border: Border.all(color: AppColors.bordeSutil),
              ),
              child: Center(
                child: QrImageView(
                  data: codigo,
                  size: 200,
                  backgroundColor: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: Text(
                codigo,
                style: AppTextStyles.subtitulo.copyWith(fontSize: 12, letterSpacing: 1),
              ),
            ),
            const SizedBox(height: 16),

            // Regenerar en vez de copiar: cada vez que se genera un
            // código nuevo, el anterior queda invalidado automáticamente
            // (lo hace la función generar_codigo_invitacion en Supabase),
            // así nunca queda un código "para toda la vida" dando vueltas.
            PressableButton(
              onPressed: () {
                Navigator.of(context).pop();
                _agregarFamiliar();
              },
              child: Text('Generar nuevo código QR', style: AppTextStyles.botonPrimario),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _eliminarFamiliar(String linkId) async {
    final ok = await _supabaseService.eliminarVinculoFamiliar(linkId);
    if (ok) _cargarDatos();
  }

  void _agregarContacto() {
    final nombreController = TextEditingController();
    final telefonoController = TextEditingController();
    final relacionController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
        builder: (context, setSheetState) {
          bool guardando = false;
          return _HojaSimple(
            titulo: 'Nuevo contacto de emergencia',
            child: StatefulBuilder(
              builder: (context, setInnerState) => Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppTextField(controller: nombreController, etiqueta: 'Nombre', icono: Icons.person_outline_rounded),
                  const SizedBox(height: 14),
                  AppTextField(
                    controller: telefonoController,
                    etiqueta: 'Teléfono',
                    icono: Icons.phone_outlined,
                    tipoTeclado: TextInputType.phone,
                  ),
                  const SizedBox(height: 14),
                  AppTextField(controller: relacionController, etiqueta: 'Relación (ej: Hijo)', icono: Icons.diversity_1_outlined),
                  const SizedBox(height: 20),
                  PressableButton(
                    onPressed: guardando
                        ? null
                        : () async {
                            setInnerState(() => guardando = true);
                            await _supabaseService.crearContactoEmergencia(
                              nombre: nombreController.text.trim(),
                              telefono: telefonoController.text.trim(),
                              relacion: relacionController.text.trim().isEmpty ? null : relacionController.text.trim(),
                            );
                            if (context.mounted) Navigator.of(context).pop();
                            _cargarDatos();
                          },
                    child: Text('Guardar contacto', style: AppTextStyles.botonPrimario),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _eliminarContacto(String id) async {
    final ok = await _supabaseService.eliminarContactoEmergencia(id);
    if (ok) _cargarDatos();
  }

  Future<void> _cerrarSesion() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.superficie,
        title: Text('¿Cerrar sesión?', style: AppTextStyles.tituloSeccion.copyWith(fontSize: 18)),
        content: Text('Vas a salir de tu cuenta.', style: AppTextStyles.cuerpo),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancelar')),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text('Cerrar sesión', style: TextStyle(color: AppColors.peligro)),
          ),
        ],
      ),
    );
    if (confirmar != true) return;
    await _supabaseService.cerrarSesion();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const WelcomeScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_cargando) return const SkeletonAjustesScreen();

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(24, 20, 24, FloatingBottomNav.alturaAproximada + 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // --- Perfil ---
          GestureDetector(
            onTap: _editarNombre,
            child: Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(color: AppColors.acento.withOpacity(0.12), shape: BoxShape.circle),
                  child: Center(
                    child: Text(
                      _iniciales(_perfil?['nombre_completo']),
                      style: AppTextStyles.tituloSeccion.copyWith(color: AppColors.acento, fontSize: 22),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_perfil?['nombre_completo'] ?? '', style: AppTextStyles.tituloSeccion.copyWith(fontSize: 17)),
                      const SizedBox(height: 2),
                      Text(_perfil?['correo'] ?? '', style: AppTextStyles.subtitulo.copyWith(fontSize: 13)),
                    ],
                  ),
                ),
                Icon(Icons.edit_outlined, color: AppColors.textoSecundario, size: 18),
              ],
            ),
          ).animate().fadeIn(duration: 400.ms),

          const SizedBox(height: 28),

          // --- Familiares vinculados ---
          _SeccionAjustes(
            titulo: 'Familiares vinculados',
            accion: _AccionSeccion(texto: 'Agregar', onTap: _agregarFamiliar),
            child: _familiares.isEmpty
                ? _filaVacia('Sin familiares vinculados aún')
                : Column(
                    children: _familiares.map((f) {
                      final perfilFamiliar = f['perfiles'] as Map<String, dynamic>?;
                      return _FilaConEliminar(
                        titulo: perfilFamiliar?['nombre_completo'] ?? 'Familiar',
                        subtitulo: perfilFamiliar?['correo'] ?? '',
                        icono: Icons.people_alt_rounded,
                        onEliminar: () => _eliminarFamiliar(f['id']),
                      );
                    }).toList(),
                  ),
          ).animate().fadeIn(delay: 80.ms, duration: 400.ms),

          const SizedBox(height: 20),

          // --- Contactos de emergencia ---
          _SeccionAjustes(
            titulo: 'Contactos de emergencia',
            accion: _AccionSeccion(texto: 'Agregar', onTap: _agregarContacto),
            child: _contactos.isEmpty
                ? _filaVacia('Sin contactos de emergencia')
                : Column(
                    children: _contactos.map((c) {
                      return _FilaConEliminar(
                        titulo: c['nombre'] ?? '',
                        subtitulo: '${c['telefono'] ?? ''}${c['relacion'] != null ? ' · ${c['relacion']}' : ''}',
                        icono: Icons.contact_phone_rounded,
                        onEliminar: () => _eliminarContacto(c['id']),
                      );
                    }).toList(),
                  ),
          ).animate().fadeIn(delay: 140.ms, duration: 400.ms),

          const SizedBox(height: 20),

          // --- Dispositivos ---
          _SeccionAjustes(
            titulo: 'Dispositivos',
            child: _dispositivos.isEmpty
                ? _filaVacia('Sin pulsera vinculada todavía')
                : Column(
                    children: _dispositivos.map((d) {
                      final bateria = d['bateria_porcentaje'];
                      return _FilaSimple(
                        titulo: d['nombre'] ?? 'Pulsera SmartCare',
                        subtitulo: bateria != null ? 'Batería: $bateria%' : 'Sin datos de batería',
                        icono: Icons.watch_rounded,
                      );
                    }).toList(),
                  ),
          ).animate().fadeIn(delay: 200.ms, duration: 400.ms),

          const SizedBox(height: 20),

          // --- Notificaciones ---
          _SeccionAjustes(
            titulo: 'Notificaciones',
            child: Column(
              children: [
                _FilaToggle(
                  titulo: 'Alarmas de caída',
                  valor: _notifAlarmas,
                  onCambio: (v) => setState(() => _notifAlarmas = v),
                ),
                _FilaToggle(
                  titulo: 'Recordatorios de medicamento',
                  valor: _notifRecordatorios,
                  onCambio: (v) => setState(() => _notifRecordatorios = v),
                ),
                _FilaToggle(
                  titulo: 'Alertas de signos vitales',
                  valor: _notifAlertasSalud,
                  onCambio: (v) => setState(() => _notifAlertasSalud = v),
                ),
              ],
            ),
          ).animate().fadeIn(delay: 260.ms, duration: 400.ms),

          const SizedBox(height: 32),

          Center(
            child: TextButton(
              onPressed: _cerrarSesion,
              child: Text(
                'Cerrar sesión',
                style: AppTextStyles.cuerpo.copyWith(color: AppColors.peligro, fontWeight: FontWeight.w600),
              ),
            ),
          ).animate().fadeIn(delay: 320.ms, duration: 400.ms),
        ],
      ),
    );
  }

  Widget _filaVacia(String texto) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(texto, style: AppTextStyles.subtitulo.copyWith(fontSize: 12.5)),
      );

  String _iniciales(String? nombre) {
    if (nombre == null || nombre.trim().isEmpty) return '?';
    final partes = nombre.trim().split(' ');
    if (partes.length == 1) return partes[0][0].toUpperCase();
    return (partes[0][0] + partes[1][0]).toUpperCase();
  }
}

// ---------------------------------------------------------------
// Widgets reutilizables de esta pantalla
// ---------------------------------------------------------------
class _SeccionAjustes extends StatelessWidget {
  final String titulo;
  final Widget child;
  final Widget? accion;

  const _SeccionAjustes({required this.titulo, required this.child, this.accion});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.superficie,
        borderRadius: BorderRadius.circular(AppRadius.tarjeta),
        border: Border.all(color: AppColors.bordeSutil),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(titulo, style: AppTextStyles.cuerpo.copyWith(fontWeight: FontWeight.w600, fontSize: 14)),
              if (accion != null) accion!,
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _AccionSeccion extends StatelessWidget {
  final String texto;
  final VoidCallback onTap;
  const _AccionSeccion({required this.texto, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Text(texto, style: AppTextStyles.cuerpo.copyWith(color: AppColors.acento, fontSize: 13, fontWeight: FontWeight.w600)),
    );
  }
}

class _FilaSimple extends StatelessWidget {
  final String titulo;
  final String subtitulo;
  final IconData icono;

  const _FilaSimple({required this.titulo, required this.subtitulo, required this.icono});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icono, size: 18, color: AppColors.textoSecundario),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titulo, style: AppTextStyles.cuerpo.copyWith(fontSize: 13.5)),
                Text(subtitulo, style: AppTextStyles.subtitulo.copyWith(fontSize: 11.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FilaConEliminar extends StatelessWidget {
  final String titulo;
  final String subtitulo;
  final IconData icono;
  final VoidCallback onEliminar;

  const _FilaConEliminar({
    required this.titulo,
    required this.subtitulo,
    required this.icono,
    required this.onEliminar,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icono, size: 18, color: AppColors.textoSecundario),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titulo, style: AppTextStyles.cuerpo.copyWith(fontSize: 13.5)),
                if (subtitulo.isNotEmpty) Text(subtitulo, style: AppTextStyles.subtitulo.copyWith(fontSize: 11.5)),
              ],
            ),
          ),
          GestureDetector(
            onTap: onEliminar,
            child: Icon(Icons.close_rounded, size: 18, color: AppColors.textoSecundario.withOpacity(0.5)),
          ),
        ],
      ),
    );
  }
}

class _FilaToggle extends StatelessWidget {
  final String titulo;
  final bool valor;
  final ValueChanged<bool> onCambio;

  const _FilaToggle({required this.titulo, required this.valor, required this.onCambio});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(titulo, style: AppTextStyles.cuerpo.copyWith(fontSize: 13.5))),
          Switch(
            value: valor,
            onChanged: onCambio,
            activeColor: AppColors.acento,
          ),
        ],
      ),
    );
  }
}

class _HojaSimple extends StatelessWidget {
  final String titulo;
  final Widget child;
  const _HojaSimple({required this.titulo, required this.child});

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
            Text(titulo, style: AppTextStyles.tituloSeccion.copyWith(fontSize: 20)),
            const SizedBox(height: 20),
            child,
          ],
        ),
      ),
    );
  }
}