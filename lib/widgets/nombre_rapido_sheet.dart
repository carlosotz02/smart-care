// =====================================================================
// nombre_rapido_sheet.dart
// Hoja mínima: solo pide el nombre, crea la cuenta anónima del
// familiar por detrás, y llama a onListo() cuando ya está lista la
// sesión. Nada de pantallas de correo/contraseña para este rol.
// =====================================================================

import 'package:flutter/material.dart';
import '../theme/smartcare_theme.dart';
import '../services/supabase_service.dart';
import 'app_text_field.dart';
import 'pressable_button.dart';

Future<void> mostrarHojaNombreRapido(BuildContext context, {required VoidCallback onListo}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _HojaNombreRapido(onListo: onListo),
  );
}

class _HojaNombreRapido extends StatefulWidget {
  final VoidCallback onListo;
  const _HojaNombreRapido({required this.onListo});

  @override
  State<_HojaNombreRapido> createState() => _HojaNombreRapidoState();
}

class _HojaNombreRapidoState extends State<_HojaNombreRapido> {
  final _supabaseService = SupabaseService();
  final _controller = TextEditingController();
  bool _cargando = false;
  String? _error;

  Future<void> _continuar() async {
    final nombre = _controller.text.trim();
    if (nombre.isEmpty) {
      setState(() => _error = 'Ingresa tu nombre');
      return;
    }

    setState(() {
      _cargando = true;
      _error = null;
    });

    final error = await _supabaseService.registrarFamiliarAnonimo(nombre);

    if (!mounted) return;
    setState(() => _cargando = false);

    if (error != null) {
      setState(() => _error = error);
      return;
    }

    Navigator.of(context).pop();
    widget.onListo();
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
            Text('¿Cómo te llamas?', style: AppTextStyles.tituloSeccion.copyWith(fontSize: 20)),
            const SizedBox(height: 6),
            Text(
              'Solo necesitamos tu nombre para que el usuario sepa quién lo está cuidando.',
              style: AppTextStyles.subtitulo.copyWith(fontSize: 13),
            ),
            const SizedBox(height: 20),

            AppTextField(
              controller: _controller,
              etiqueta: 'Tu nombre',
              icono: Icons.person_outline_rounded,
            ),

            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!, style: AppTextStyles.cuerpo.copyWith(color: AppColors.peligro, fontSize: 13)),
            ],

            const SizedBox(height: 20),

            PressableButton(
              onPressed: _cargando ? null : _continuar,
              child: _cargando
                  ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                  : Text('Continuar', style: AppTextStyles.botonPrimario),
            ),
          ],
        ),
      ),
    );
  }
}