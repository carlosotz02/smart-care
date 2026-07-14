// =====================================================================
// registro_screen.dart - Pantalla 4: Registro (Usuario)
// =====================================================================

import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/smartcare_theme.dart';
import '../services/supabase_service.dart';
import '../widgets/app_text_field.dart';
import '../widgets/privacy_policy_sheet.dart';
import '../widgets/soft_blob_background.dart';
import '../widgets/pressable_button.dart';
import 'cuestionario_salud_screen.dart';

class RegistroScreen extends StatefulWidget {
  const RegistroScreen({super.key});

  @override
  State<RegistroScreen> createState() => _RegistroScreenState();
}

class _RegistroScreenState extends State<RegistroScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _correoController = TextEditingController();
  final _contrasenaController = TextEditingController();
  final _confirmarController = TextEditingController();
  final _supabaseService = SupabaseService();

  bool _ocultarContrasena = true;
  bool _aceptaPolitica = false;
  bool _cargando = false;
  String? _errorGeneral;

  @override
  void dispose() {
    _nombreController.dispose();
    _correoController.dispose();
    _contrasenaController.dispose();
    _confirmarController.dispose();
    super.dispose();
  }

  Future<void> _registrar() async {
    if (!_formKey.currentState!.validate()) return;

    if (!_aceptaPolitica) {
      setState(() => _errorGeneral = 'Debes aceptar la política de privacidad para continuar');
      return;
    }

    setState(() {
      _cargando = true;
      _errorGeneral = null;
    });

    final error = await _supabaseService.registrarUsuario(
      nombreCompleto: _nombreController.text.trim(),
      correo: _correoController.text.trim(),
      contrasena: _contrasenaController.text,
    );

    if (!mounted) return;
    setState(() => _cargando = false);

    if (error != null) {
      setState(() => _errorGeneral = error);
      return;
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const CuestionarioSaludScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Se mueve SoftBlobBackground aquí para que sea el fondo total de la ruta
    return SoftBlobBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  IconButton(
                    padding: EdgeInsets.zero,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: AppColors.textoPrincipal),
                  ),
                  const SizedBox(height: 12),

                  Text('Crear tu cuenta', style: AppTextStyles.titulo.copyWith(fontSize: 28))
                      .animate()
                      .fadeIn(duration: 500.ms)
                      .slideY(begin: 0.15, end: 0, duration: 500.ms),

                  const SizedBox(height: 8),

                  Text('Empecemos a cuidar tu salud', style: AppTextStyles.subtitulo)
                      .animate()
                      .fadeIn(delay: 100.ms, duration: 500.ms),

                  const SizedBox(height: 28),

                  _Animado(
                    delay: 200,
                    child: AppTextField(
                      controller: _nombreController,
                      etiqueta: 'Nombre completo',
                      icono: Icons.person_outline_rounded,
                      validador: (valor) {
                        if (valor == null || valor.trim().isEmpty) return 'Ingresa tu nombre';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(height: 16),

                  _Animado(
                    delay: 260,
                    child: AppTextField(
                      controller: _correoController,
                      etiqueta: 'Correo electrónico',
                      icono: Icons.mail_outline_rounded,
                      tipoTeclado: TextInputType.emailAddress,
                      validador: (valor) {
                        if (valor == null || valor.isEmpty) return 'Ingresa tu correo';
                        if (!valor.contains('@')) return 'Correo inválido';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(height: 16),

                  _Animado(
                    delay: 320,
                    child: AppTextField(
                      controller: _contrasenaController,
                      etiqueta: 'Contraseña (mínimo 8 caracteres)',
                      icono: Icons.lock_outline_rounded,
                      ocultarTexto: _ocultarContrasena,
                      iconoFinal: IconButton(
                        icon: Icon(
                          _ocultarContrasena ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                          color: AppColors.textoSecundario,
                        ),
                        onPressed: () => setState(() => _ocultarContrasena = !_ocultarContrasena),
                      ),
                      validador: (valor) {
                        if (valor == null || valor.isEmpty) return 'Ingresa una contraseña';
                        if (valor.length < 8) return 'Mínimo 8 caracteres';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(height: 16),

                  _Animado(
                    delay: 380,
                    child: AppTextField(
                      controller: _confirmarController,
                      etiqueta: 'Confirmar contraseña',
                      icono: Icons.lock_outline_rounded,
                      ocultarTexto: _ocultarContrasena,
                      validador: (valor) {
                        if (valor != _contrasenaController.text) return 'Las contraseñas no coinciden';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(height: 20),

                  _Animado(
                    delay: 440,
                    child: _CheckboxPolitica(
                      aceptado: _aceptaPolitica,
                      onCambio: (valor) => setState(() => _aceptaPolitica = valor),
                      onVerPolitica: () => mostrarPoliticaDePrivacidad(context),
                    ),
                  ),

                  if (_errorGeneral != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _errorGeneral!,
                      style: AppTextStyles.cuerpo.copyWith(color: AppColors.peligro, fontSize: 13),
                    ),
                  ],

                  const SizedBox(height: 20),

                  PressableButton(
                    onPressed: (_cargando || !_aceptaPolitica) ? null : _registrar,
                    child: _cargando
                        ? const SizedBox(
                            width: 22, height: 22,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                          )
                        : Text('Registrarse', style: AppTextStyles.botonPrimario),
                  ).animate().fadeIn(delay: 500.ms, duration: 500.ms),

                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Animado extends StatelessWidget {
  final Widget child;
  final int delay;
  const _Animado({required this.child, required this.delay});

  @override
  Widget build(BuildContext context) {
    return child
        .animate()
        .fadeIn(delay: Duration(milliseconds: delay), duration: 500.ms)
        .slideY(begin: 0.1, end: 0, delay: Duration(milliseconds: delay), duration: 500.ms);
  }
}

class _CheckboxPolitica extends StatelessWidget {
  final bool aceptado;
  final ValueChanged<bool> onCambio;
  final VoidCallback onVerPolitica;

  const _CheckboxPolitica({
    required this.aceptado,
    required this.onCambio,
    required this.onVerPolitica,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 24,
          height: 24,
          child: Checkbox(
            value: aceptado,
            activeColor: AppColors.acento,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
            onChanged: (valor) => onCambio(valor ?? false),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: GestureDetector(
            onTap: () => onCambio(!aceptado),
            child: RichText(
              text: TextSpan(
                style: AppTextStyles.cuerpo.copyWith(fontSize: 13, fontWeight: FontWeight.w400),
                children: [
                  const TextSpan(text: 'Acepto los '),
                  TextSpan(
                    text: 'Términos y la Política de Privacidad',
                    style: TextStyle(color: AppColors.acento, fontWeight: FontWeight.w600),
                    recognizer: (TapGestureRecognizer()..onTap = onVerPolitica),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}