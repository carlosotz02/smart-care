// =====================================================================
// pressable_button.dart
// Botón con micro-animación de "presión" al tocar (escala + sombra
// que se atenúa) - la interacción que hace sentir algo nativo de iOS.
// =====================================================================

import 'package:flutter/material.dart';
import '../theme/smartcare_theme.dart';

class PressableButton extends StatefulWidget {
  final VoidCallback? onPressed;
  final Widget child;
  final Color? color;
  final double height;

  const PressableButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.color,
    this.height = 56,
  });

  @override
  State<PressableButton> createState() => _PressableButtonState();
}

class _PressableButtonState extends State<PressableButton> {
  double _escala = 1.0;

  bool get _habilitado => widget.onPressed != null;

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? AppColors.acento;

    return GestureDetector(
      onTapDown: _habilitado ? (_) => setState(() => _escala = 0.96) : null,
      onTapUp: _habilitado ? (_) => setState(() => _escala = 1.0) : null,
      onTapCancel: _habilitado ? () => setState(() => _escala = 1.0) : null,
      onTap: widget.onPressed,
      child: AnimatedScale(
        scale: _escala,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: SizedBox(
          width: double.infinity,
          height: widget.height,
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: _habilitado ? color : color.withOpacity(0.35),
              borderRadius: BorderRadius.circular(AppRadius.boton),
              boxShadow: _habilitado
                  ? [
                      BoxShadow(
                        color: color.withOpacity(0.28),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ]
                  : [],
            ),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}