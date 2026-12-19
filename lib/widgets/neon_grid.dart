// neon_grid.dart
// Dibuja la carcasa de la skin NEÓN: azul marino muy oscuro con una
// cuadrícula fina, líneas de barrido, corchetes de neón celeste y violeta
// en las esquinas y algunas barritas tipo pantalla de datos.
//
// Desarrollado by Edujgl (Tumba)

import 'package:flutter/material.dart';

class NeonGridPainter extends CustomPainter {
  const NeonGridPainter();

  static const _cyan = Color(0xFF3FE0FF);
  static const _violet = Color(0xFFB14BFF);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final w = size.width;
    final h = size.height;

    // 1. Fondo azul marino que se va a violeta abajo.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0D1B2D), Color(0xFF0B1526), Color(0xFF170E2C)],
        ).createShader(rect),
    );

    // 2. Cuadrícula fina celeste.
    final grid = Paint()
      ..color = _cyan.withAlpha(18)
      ..strokeWidth = 0.8;
    for (var x = 0.0; x < w; x += 18) {
      canvas.drawLine(Offset(x, 0), Offset(x, h), grid);
    }
    for (var y = 0.0; y < h; y += 18) {
      canvas.drawLine(Offset(0, y), Offset(w, y), grid);
    }

    // 3. Líneas de barrido, muy suaves.
    final scan = Paint()..color = const Color(0x0AFFFFFF);
    for (var y = 0.0; y < h; y += 4) {
      canvas.drawRect(Rect.fromLTWH(0, y, w, 1), scan);
    }

    // 4. Corchetes de neón en las esquinas, con brillo.
    void neon(Path p, Color c) {
      canvas.drawPath(
        p,
        Paint()
          ..color = c.withAlpha(120)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
      );
      canvas.drawPath(
        p,
        Paint()
          ..color = c
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
    }

    const m = 10.0;
    const b = 34.0;
    neon(
      Path()
        ..moveTo(m, m + b)
        ..lineTo(m, m + 10)
        ..lineTo(m + 10, m)
        ..lineTo(m + b, m),
      _cyan,
    );
    neon(
      Path()
        ..moveTo(w - m - b, m)
        ..lineTo(w - m - 10, m)
        ..lineTo(w - m, m + 10)
        ..lineTo(w - m, m + b),
      _violet,
    );
    neon(
      Path()
        ..moveTo(m, h - m - b)
        ..lineTo(m, h - m - 10)
        ..lineTo(m + 10, h - m)
        ..lineTo(m + b, h - m),
      _violet,
    );
    neon(
      Path()
        ..moveTo(w - m - b, h - m)
        ..lineTo(w - m - 10, h - m)
        ..lineTo(w - m, h - m - 10)
        ..lineTo(w - m, h - m - b),
      _cyan,
    );

    // 5. Líneas finas a los costados, a media altura.
    final side = Paint()
      ..color = _cyan.withAlpha(90)
      ..strokeWidth = 1.2;
    canvas.drawLine(Offset(4, h * 0.3), Offset(4, h * 0.55), side);
    canvas.drawLine(Offset(w - 4, h * 0.45), Offset(w - 4, h * 0.7), side);

    // 6. Barritas tipo medidor, abajo a la derecha.
    for (var i = 0; i < 8; i++) {
      final bh = 4.0 + (i * 37 % 11);
      canvas.drawRect(
        Rect.fromLTWH(w * 0.7 + i * 6, h * 0.965 - bh, 3, bh),
        Paint()..color = (i.isEven ? _cyan : _violet).withAlpha(130),
      );
    }

    // 7. Resplandor violeta abajo.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, 1.2),
          radius: 0.9,
          colors: [_violet.withAlpha(50), Colors.transparent],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant NeonGridPainter oldDelegate) => false;
}
