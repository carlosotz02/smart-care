// =====================================================================
// login_screen.dart - Pantalla 3: Login (Usuario)
// =====================================================================

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/smartcare_theme.dart';
import '../services/supabase_service.dart';
import '../widgets/placeholder_screen.dart';
import '../widgets/app_text_field.dart';
import '../widgets/soft_blob_background.dart';
import '../widgets/pressable_button.dart';
import 'main_shell_screen.dart';
import 'registro_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _correoController = TextEditingController();
  final _contrasenaController = TextEditingController();
  final _supabaseService = SupabaseService();

  bool _ocultarContrasena = true;
  bool _cargando = false;
  String? _errorGeneral;

  @override
  void dispose() {
    _correoController.dispose();
    _contrasenaController.dispose();
    super.dispose();
  }

  Future<void> _iniciarSesion() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _cargando = true;
      _errorGeneral = null;
    });

    final error = await _supabaseService.iniciarSesion(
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
      MaterialPageRoute(builder: (_) => const MainShellScreen()),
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
                  const SizedBox(height: 12),
                  IconButton(
                    padding: EdgeInsets.zero,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: AppColors.textoPrincipal),
                  ),
                  const SizedBox(height: 16),

                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppColors.acento.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Icon(Icons.favorite_rounded, color: AppColors.acento, size: 26),
                  ).animate().fadeIn(duration: 500.ms).scale(
                        begin: const Offset(0.85, 0.85),
                        end: const Offset(1, 1),
                        duration: 500.ms,
                        curve: Curves.easeOutBack,
                      ),

                  const SizedBox(height: 24),

                  Text('Bienvenido de nuevo', style: AppTextStyles.titulo.copyWith(fontSize: 28))
                      .animate()
                      .fadeIn(delay: 100.ms, duration: 500.ms)
                      .slideY(begin: 0.15, end: 0, delay: 100.ms, duration: 500.ms),

                  const SizedBox(height: 8),

                  Text('Inicia sesión para continuar', style: AppTextStyles.subtitulo)
                      .animate()
                      .fadeIn(delay: 150.ms, duration: 500.ms),

                  const SizedBox(height: 32),

                  _CamposAnimados(
                    delay: 250,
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

                  _CamposAnimados(
                    delay: 320,
                    child: AppTextField(
                      controller: _contrasenaController,
                      etiqueta: 'Contraseña',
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
                        if (valor == null || valor.isEmpty) return 'Ingresa tu contraseña';
                        return null;
                      },
                    ),
                  ),

                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const PlaceholderScreen(titulo: 'Recuperar contraseña'),
                          ),
                        );
                      },
                      child: Text(
                        '¿Olvidaste tu contraseña?',
                        style: AppTextStyles.cuerpo.copyWith(color: AppColors.acento, fontSize: 13),
                      ),
                    ),
                  ),

                  if (_errorGeneral != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      _errorGeneral!,
                      style: AppTextStyles.cuerpo.copyWith(color: AppColors.peligro, fontSize: 13),
                    ),
                  ],

                  const SizedBox(height: 12),

                  PressableButton(
                    onPressed: _cargando ? null : _iniciarSesion,
                    child: _cargando
                        ? const SizedBox(
                            width: 22, height: 22,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                          )
                        : Text('Iniciar sesión', style: AppTextStyles.botonPrimario),
                  ).animate().fadeIn(delay: 400.ms, duration: 500.ms),

                  const SizedBox(height: 20),

                  Center(
                    child: GestureDetector(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const RegistroScreen()),
                        );
                      },
                      child: RichText(
                        text: TextSpan(
                          style: AppTextStyles.cuerpo.copyWith(fontSize: 14, fontWeight: FontWeight.w400),
                          children: [
                            const TextSpan(text: '¿No tienes cuenta? '),
                            TextSpan(
                              text: 'Regístrate',
                              style: TextStyle(color: AppColors.acento, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ).animate().fadeIn(delay: 450.ms, duration: 500.ms),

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

class _CamposAnimados extends StatelessWidget {
  final Widget child;
  final int delay;
  const _CamposAnimados({required this.child, required this.delay});

  @override
  Widget build(BuildContext context) {
    return child
        .animate()
        .fadeIn(delay: Duration(milliseconds: delay), duration: 500.ms)
        .slideY(begin: 0.1, end: 0, delay: Duration(milliseconds: delay), duration: 500.ms);
  }
}