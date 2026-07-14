// =====================================================================
// familiar_shell_screen.dart
// Mismo patrón que MainShellScreen (usuario): un solo nav flotante
// persistente, IndexedStack para que cambiar de pestaña no recargue
// nada. Solo cambian las pantallas y las pestañas.
// =====================================================================

import 'package:flutter/material.dart';
import '../theme/smartcare_theme.dart';
import '../widgets/soft_blob_background.dart';
import '../widgets/floating_bottom_nav.dart';
import 'resumen_familiar_screen.dart';

class FamiliarShellScreen extends StatefulWidget {
  const FamiliarShellScreen({super.key});

  @override
  State<FamiliarShellScreen> createState() => _FamiliarShellScreenState();
}

class _FamiliarShellScreenState extends State<FamiliarShellScreen> {
  int _tabActivo = 0;

  static const _paginas = [
    ResumenFamiliarTabContent(),
    _ProximamenteTab(titulo: 'Historial'),
    _ProximamenteTab(titulo: 'Medicación'),
    _ProximamenteTab(titulo: 'Ajustes'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SoftBlobBackground(
        child: Stack(
          children: [
            SafeArea(
              child: IndexedStack(
                index: _tabActivo,
                children: _paginas,
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: FloatingBottomNav(
                indiceActivo: _tabActivo,
                items: FloatingBottomNav.itemsFamiliar,
                onCambiar: (i) => setState(() => _tabActivo = i),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProximamenteTab extends StatelessWidget {
  final String titulo;
  const _ProximamenteTab({required this.titulo});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(titulo, style: AppTextStyles.tituloSeccion),
          const SizedBox(height: 8),
          Text('Próximamente', style: AppTextStyles.subtitulo),
        ],
      ),
    );
  }
}