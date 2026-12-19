// carbon_fiber.dart
// Dibuja la trama de fibra de carbono de la skin CARBON 3D.
//
// Son cuadraditos alternados: uno con el brillo de arriba hacia abajo y el
// de al lado de izquierda a derecha, como el tejido real. Encima va un
// reflejo diagonal suave.
//
// Desarrollado by Edujgl (Tumba)

import 'package:flutter/material.dart';

class CarbonFiberPainter extends CustomPainter {
  const CarbonFiberPainter({this.cell = 7});

  /// Tamaño de cada cuadradito del tejido, en píxeles.
  final double cell;

  static const _light = Color(0xFF2E3136);
  static const _mid = Color(0xFF1B1D21);
  static const _dark = Color(0xFF0B0C0E);

  @override
  void paint(Canvas canvas, Size size) {
    final vertical = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [_light, _mid, _dark],
      ).createShader(Rect.fromLTWH(0, 0, cell, cell));
    final horizontal = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [_dark, _mid, _light],
      ).createShader(Rect.fromLTWH(0, 0, cell, cell));

    final cols = (size.width / cell).ceil();
    final rows = (size.height / cell).ceil();
    for (var y = 0; y < rows; y++) {
      for (var x = 0; x < cols; x++) {
        canvas.save();
        canvas.translate(x * cell, y * cell);
        canvas.drawRect(
          Rect.fromLTWH(0, 0, cell, cell),
          (x + y).isEven ? vertical : horizontal,
        );
        canvas.restore();
      }
    }

    // Reflejo diagonal, para que se vea como una pieza curva con luz.
    final sheen = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0x26FFFFFF), Color(0x00FFFFFF), Color(0x14FFFFFF)],
        stops: [0, 0.55, 1],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, sheen);
  }

  @override
  bool shouldRepaint(CarbonFiberPainter oldDelegate) =>
      oldDelegate.cell != cell;
}
