// brushed_metal.dart
// Dibuja la carcasa de metal oscuro cepillado de la skin TITANIO.
//
// Capas, de abajo hacia arriba: gris grafito de base, cientos de rayitas
// finas horizontales (el cepillado), un brillo suave en diagonal y bordes
// un poco más oscuros.
// Usa siempre la misma "semilla", así el dibujo sale igual cada vez.
//
// Desarrollado by Edujgl (Tumba)

import 'dart:math';

import 'package:flutter/material.dart';

class BrushedMetalPainter extends CustomPainter {
  const BrushedMetalPainter({this.seed = 11});

  /// Cambiá este número para tener otro cepillado.
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rnd = Random(seed);
    final w = size.width;
    final h = size.height;

    // 1. Base gris grafito, un poco más clara arriba.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF3A3B3E), Color(0xFF2A2B2E), Color(0xFF232427)],
        ).createShader(rect),
    );

    // 2. El cepillado: rayitas finas horizontales, claras y oscuras.
    final line = Paint()..strokeWidth = 0.8;
    for (var y = 0.0; y < h; y += 1.6) {
      final light = rnd.nextBool();
      final a = 6 + rnd.nextInt(16);
      line.color = (light ? Colors.white : Colors.black).withAlpha(a);
      final x0 = rnd.nextDouble() * w * 0.3 - w * 0.1;
      final len = w * (0.5 + rnd.nextDouble() * 0.7);
      canvas.drawLine(Offset(x0, y), Offset(x0 + len, y), line);
    }

    // 3. Brillo suave en diagonal, como luz sobre el metal.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment(-1, -1),
          end: Alignment(1, 1),
          colors: [
            Color(0x00FFFFFF),
            Color(0x14FFFFFF),
            Color(0x00FFFFFF),
            Color(0x0AFFFFFF),
            Color(0x00FFFFFF),
          ],
          stops: [0.0, 0.3, 0.5, 0.75, 1.0],
        ).createShader(rect),
    );

    // 4. Bordes más oscuros.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          radius: 1.0,
          colors: const [Color(0x00000000), Color(0x55000000)],
          stops: const [0.65, 1.0],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant BrushedMetalPainter oldDelegate) =>
      oldDelegate.seed != seed;
}
