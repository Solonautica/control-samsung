// retro_panel.dart
// Dibuja la carcasa de la skin CREMA: plástico color crema, mate, con
// algunas uniones finas y dos tapitas rectangulares, como un aparato de
// los años 70.
//
// Desarrollado by Edujgl (Tumba)

import 'package:flutter/material.dart';

class RetroPanelPainter extends CustomPainter {
  const RetroPanelPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final w = size.width;
    final h = size.height;

    // 1. Crema con una luz suave arriba.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF3EEE3), Color(0xFFEAE3D5), Color(0xFFE1D9C9)],
        ).createShader(rect),
    );

    // 2. Uniones finas: una línea hundida (oscura) con su borde claro.
    final dark = Paint()
      ..color = const Color(0x33806F50)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;
    final light = Paint()
      ..color = const Color(0xCCFFFFFF)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    void groove(Path p) {
      canvas.drawPath(p, dark);
      canvas.drawPath(p.shift(const Offset(0, 1.2)), light);
    }

    groove(
      Path()
        ..moveTo(w * 0.08, h * 0.135)
        ..lineTo(w * 0.92, h * 0.135),
    );
    groove(
      Path()
        ..moveTo(w * 0.08, h * 0.845)
        ..lineTo(w * 0.92, h * 0.845),
    );
    // Línea con quiebre a la derecha, como en los aparatos viejos.
    groove(
      Path()
        ..moveTo(w * 0.78, h * 0.2)
        ..lineTo(w * 0.84, h * 0.17)
        ..lineTo(w, h * 0.17),
    );
    groove(
      Path()
        ..moveTo(0, h * 0.42)
        ..lineTo(w * 0.12, h * 0.42)
        ..lineTo(w * 0.18, h * 0.39),
    );

    // 3. Dos tapitas rectangulares hundidas.
    for (final r in [
      Rect.fromLTWH(w * 0.08, h * 0.17, w * 0.12, 10),
      Rect.fromLTWH(w * 0.84, h * 0.4, w * 0.08, 22),
    ]) {
      final rr = RRect.fromRectAndRadius(r, const Radius.circular(3));
      canvas.drawRRect(rr, Paint()..color = const Color(0xFFDCD3C1));
      canvas.drawRRect(rr, dark);
    }
  }

  @override
  bool shouldRepaint(covariant RetroPanelPainter oldDelegate) => false;
}
