// =====================================================================
// qr_scanner_screen.dart - Pantalla 11: Escáner QR (Familiar)
//
// Antes de llegar aquí, RoleSelectionScreen ya mostró la hoja rápida
// de nombre (nombre_rapido_sheet.dart), que crea una sesión anónima
// en Supabase - por eso vincular_familiar() ya tiene un auth.uid()
// válido para trabajar cuando se escanea el código.
// =====================================================================

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../theme/smartcare_theme.dart';
import '../services/supabase_service.dart';
import '../widgets/pressable_button.dart';
import 'familiar_shell_screen.dart';

class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({super.key});

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  final _supabaseService = SupabaseService();
  final MobileScannerController _controlador = MobileScannerController();

  bool _procesando = false;
  bool _linternaEncendida = false;

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  Future<void> _alDetectar(BarcodeCapture captura) async {
    if (_procesando) return; // evita procesar el mismo código varias veces seguidas

    final codigo = captura.barcodes.firstOrNull?.rawValue;
    if (codigo == null || codigo.isEmpty) return;

    setState(() => _procesando = true);
    await _controlador.stop();

    final resultado = await _supabaseService.vincularFamiliar(codigo);

    if (!mounted) return;

    if (resultado.error != null) {
      _mostrarError(resultado.error!);
      return;
    }

    _mostrarConfirmacion(resultado.nombre ?? 'esta persona');
  }

  void _mostrarError(String mensaje) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.superficie,
        title: Text('No se pudo vincular', style: AppTextStyles.tituloSeccion.copyWith(fontSize: 18)),
        content: Text(mensaje, style: AppTextStyles.cuerpo),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              setState(() => _procesando = false);
              _controlador.start();
            },
            child: Text('Reintentar', style: TextStyle(color: AppColors.acento)),
          ),
        ],
      ),
    );
  }

  void _mostrarConfirmacion(String nombre) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.superficie,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.tarjeta)),
        title: Column(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(color: AppColors.acentoSalud.withOpacity(0.12), shape: BoxShape.circle),
              child: Icon(Icons.favorite_rounded, color: AppColors.acentoSalud, size: 28),
            ),
            const SizedBox(height: 16),
            Text('¡Vinculado!', style: AppTextStyles.tituloSeccion.copyWith(fontSize: 20)),
          ],
        ),
        content: Text(
          'Ahora estás cuidando a $nombre. Vas a poder ver sus signos vitales y recibir alertas.',
          textAlign: TextAlign.center,
          style: AppTextStyles.cuerpo,
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: PressableButton(
              onPressed: () {
                Navigator.of(context).pop(); // cierra el diálogo
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const FamiliarShellScreen()),
                  (route) => false,
                );
              },
              child: Text('Continuar', style: AppTextStyles.botonPrimario),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          MobileScanner(
            controller: _controlador,
            onDetect: _alDetectar,
          ),

          // Overlay oscuro con un recuadro de guía en el centro
          IgnorePointer(
            child: Center(
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.white.withOpacity(0.8), width: 2),
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _BotonCircular(
                        icono: Icons.close_rounded,
                        onTap: () => Navigator.of(context).pop(),
                      ),
                      _BotonCircular(
                        icono: _linternaEncendida ? Icons.flash_on_rounded : Icons.flash_off_rounded,
                        onTap: () {
                          _controlador.toggleTorch();
                          setState(() => _linternaEncendida = !_linternaEncendida);
                        },
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    'Apunta al código QR que aparece\nen la app del usuario',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.cuerpo.copyWith(color: Colors.white, fontSize: 14),
                  ),
                  const SizedBox(height: 40),
                  if (_procesando)
                    const CircularProgressIndicator(color: Colors.white),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BotonCircular extends StatelessWidget {
  final IconData icono;
  final VoidCallback onTap;
  const _BotonCircular({required this.icono, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(color: Colors.black.withOpacity(0.4), shape: BoxShape.circle),
        child: Icon(icono, color: Colors.white, size: 20),
      ),
    );
  }
}

extension _FirstOrNull<T> on List<T> {
  T? get firstOrNull => isEmpty ? null : first;
}