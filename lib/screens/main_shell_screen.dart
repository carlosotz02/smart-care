// =====================================================================
// main_shell_screen.dart
// El "cascarón" persistente de la app. Contiene UNA sola instancia
// de FloatingBottomNav que vive todo el tiempo que la app esté en
// las pestañas principales - nunca se destruye ni se recrea al
// cambiar de pestaña, por eso:
//   1) El indicador activo se ve DESLIZAR con animación (AnimatedContainer
//      dentro de FloatingBottomNav interpola el cambio porque es el
//      MISMO widget, no uno nuevo).
//   2) Cambiar de pestaña es instantáneo, sin "recargar" - IndexedStack
//      mantiene las 4 pestañas construidas en memoria, solo cambia
//      cuál se muestra (Offstage internamente).
// =====================================================================

import 'package:flutter/material.dart';
import '../widgets/soft_blob_background.dart';
import '../widgets/floating_bottom_nav.dart';
import 'home_screen.dart';
import 'salud_screen.dart';
import 'medicacion_screen.dart';
import 'ajustes_screen.dart';

class MainShellScreen extends StatefulWidget {
  final int tabInicial;
  const MainShellScreen({super.key, this.tabInicial = 0});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  late int _tabActivo = widget.tabInicial;

  static const _paginas = [
    HomeTabContent(),
    SaludTabContent(),
    MedicacionTabContent(),
    AjustesTabContent(),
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

            // Nav flotante ÚNICO - nunca se reconstruye al cambiar de tab
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: FloatingBottomNav(
                indiceActivo: _tabActivo,
                items: FloatingBottomNav.itemsUsuario,
                onCambiar: (i) => setState(() => _tabActivo = i),
              ),
            ),
          ],
        ),
      ),
    );
  }
}