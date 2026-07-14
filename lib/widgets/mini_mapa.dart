// =====================================================================
// mini_mapa.dart
// Mapa pequeño con OpenStreetMap vía flutter_map - sin costo, sin
// API key, a diferencia de Google Maps. Muestra un marcador en la
// última ubicación conocida (por ahora, la del evento más reciente
// que tenga coordenadas - todavía no hay un GPS dedicado en la
// pulsera, así que la ubicación depende de que el teléfono la
// capture al momento de una alerta).
// =====================================================================

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../theme/smartcare_theme.dart';

class MiniMapa extends StatelessWidget {
  final double? latitud;
  final double? longitud;
  final double altura;

  const MiniMapa({super.key, this.latitud, this.longitud, this.altura = 160});

  @override
  Widget build(BuildContext context) {
    if (latitud == null || longitud == null) {
      return Container(
        height: altura,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.superficie,
          borderRadius: BorderRadius.circular(AppRadius.tarjeta),
          border: Border.all(color: AppColors.bordeSutil),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.location_off_rounded, color: AppColors.textoSecundario, size: 24),
            const SizedBox(height: 8),
            Text('Sin ubicación registrada aún', style: AppTextStyles.subtitulo.copyWith(fontSize: 12.5)),
          ],
        ),
      );
    }

    final punto = LatLng(latitud!, longitud!);

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.tarjeta),
      child: SizedBox(
        height: altura,
        width: double.infinity,
        child: Stack(
          children: [
            FlutterMap(
              options: MapOptions(
                initialCenter: punto,
                initialZoom: 15,
                interactionOptions: const InteractionOptions(flags: InteractiveFlag.none), // vista fija, no interactiva
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.smartcare.app',
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: punto,
                      width: 40,
                      height: 40,
                      child: Icon(Icons.location_on_rounded, color: AppColors.peligro, size: 36),
                    ),
                  ],
                ),
              ],
            ),
            // Borde sutil encima, consistente con el resto de tarjetas
            Positioned.fill(
              child: IgnorePointer(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadius.tarjeta),
                    border: Border.all(color: AppColors.bordeSutil),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}