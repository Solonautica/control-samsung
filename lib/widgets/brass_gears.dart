// brass_gears.dart
// Dibuja la carcasa de la skin LATÓN (steampunk): chapa de bronce oscuro
// con bandas de cobre, engranajes de latón en las esquinas, un caño de
// cobre al costado y tornillos.
// Usa siempre la misma "semilla", así el dibujo sale igual cada vez.
//
// Desarrollado by Edujgl (Tumba)

import 'dart:math';

import 'package:flutter/material.dart';

class BrassGearsPainter extends CustomPainter {
  const BrassGearsPainter({this.seed = 7});

  /// Cambiá este número para tener otras manchas.
  final int seed;

  static const _brass = Color(0xFFB08A4A);
  static const _brassDark = Color(0xFF6E5228);
  static const _copper = Color(0xFF9A5B36);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rnd = Random(seed);
    final w = size.width;
    final h = size.height;

    // 1. Chapa de bronce oscuro.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF4A3B2C), Color(0xFF3A2E23), Color(0xFF2C231B)],
        ).createShader(rect),
    );

    // 2. Manchas de pátina y uso.
    for (var i = 0; i < 26; i++) {
      final c = Offset(rnd.nextDouble() * w, rnd.nextDouble() * h);
      final r = 12 + rnd.nextDouble() * 40;
      final color = [
        const Color(0xFF7A5A34),
        const Color(0xFF1A140F),
        const Color(0xFF5E6B4A),
      ][rnd.nextInt(3)];
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..shader = RadialGradient(
            colors: [color.withAlpha(45), Colors.transparent],
          ).createShader(Rect.fromCircle(center: c, radius: r)),
      );
    }

    // 3. Engranajes de latón en las esquinas (algunos cortados por el borde).
    _gear(canvas, Offset(w * 0.9, h * 0.06), 34, 12, 0.2);
    _gear(canvas, Offset(w * 0.76, h * 0.03), 20, 9, 0.5);
    _gear(canvas, Offset(w * 0.02, h * 0.95), 40, 13, 0.1);
    _gear(canvas, Offset(w * 0.16, h * 0.985), 22, 10, 0.7);
    _gear(canvas, Offset(w * 1.0, h * 0.62), 30, 11, 0.3);

    // 4. Bandas de cobre arriba y abajo, con brillo.
    for (final y in [h * 0.135, h * 0.86]) {
      final band = Rect.fromLTWH(0, y, w, 7);
      canvas.drawRect(
        band,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.lerp(_copper, Colors.white, 0.35)!,
              _copper,
              Color.lerp(_copper, Colors.black, 0.5)!,
            ],
          ).createShader(band),
      );
    }

    // 5. Caño de cobre vertical a la izquierda, con dos uniones.
    final pipe = Rect.fromLTWH(w * 0.012, h * 0.2, 7, h * 0.58);
    canvas.drawRRect(
      RRect.fromRectAndRadius(pipe, const Radius.circular(3.5)),
      Paint()
        ..shader = LinearGradient(
          colors: [
            Color.lerp(_copper, Colors.black, 0.4)!,
            Color.lerp(_copper, Colors.white, 0.4)!,
            Color.lerp(_copper, Colors.black, 0.45)!,
          ],
        ).createShader(pipe),
    );
    for (final y in [h * 0.32, h * 0.66]) {
      final j = Rect.fromCenter(
        center: Offset(pipe.center.dx, y),
        width: 12,
        height: 10,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(j, const Radius.circular(2)),
        Paint()
          ..shader = const LinearGradient(
            colors: [_brassDark, Color(0xFFD9B873), _brassDark],
          ).createShader(j),
      );
    }

    // 6. Tornillos de cabeza ranurada en las esquinas.
    for (final c in [
      Offset(w * 0.06, h * 0.03),
      Offset(w * 0.94, h * 0.115),
      Offset(w * 0.06, h * 0.115),
      Offset(w * 0.94, h * 0.97),
      Offset(w * 0.5, h * 0.975),
      Offset(w * 0.94, h * 0.88),
      Offset(w * 0.06, h * 0.88),
    ]) {
      _screw(canvas, c, rnd.nextDouble() * pi);
    }

    // 7. Bordes oscuros, como metal viejo.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const RadialGradient(
          radius: 1.0,
          colors: [Color(0x00000000), Color(0x77000000)],
          stops: [0.6, 1.0],
        ).createShader(rect),
    );
  }

  /// Un engranaje: [teeth] dientes, radio [r], girado [turn] vueltas.
  void _gear(Canvas canvas, Offset c, double r, int teeth, double turn) {
    final path = Path();
    final inner = r * 0.8;
    final step = 2 * pi / teeth;
    final a0 = turn * 2 * pi;
    for (var i = 0; i < teeth; i++) {
      final a = a0 + i * step;
      final p = [
        Offset(cos(a) * inner, sin(a) * inner),
        Offset(cos(a + step * 0.15) * r, sin(a + step * 0.15) * r),
        Offset(cos(a + step * 0.45) * r, sin(a + step * 0.45) * r),
        Offset(cos(a + step * 0.6) * inner, sin(a + step * 0.6) * inner),
      ];
      if (i == 0) {
        path.moveTo(c.dx + p[0].dx, c.dy + p[0].dy);
      } else {
        path.lineTo(c.dx + p[0].dx, c.dy + p[0].dy);
      }
      for (final q in p.skip(1)) {
        path.lineTo(c.dx + q.dx, c.dy + q.dy);
      }
    }
    path.close();
    final bounds = Rect.fromCircle(center: c, radius: r);
    // Sombra.
    canvas.drawPath(
      path.shift(const Offset(2, 3)),
      Paint()..color = const Color(0x66000000),
    );
    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFD9B873), _brass, _brassDark],
        ).createShader(bounds),
    );
    // Agujero del centro y aro.
    canvas.drawCircle(
      c,
      r * 0.55,
      Paint()
        ..color = _brassDark
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    canvas.drawCircle(c, r * 0.22, Paint()..color = const Color(0xFF2A2018));
    // Rayos.
    final spoke = Paint()
      ..color = _brassDark
      ..strokeWidth = r * 0.08;
    for (var i = 0; i < 4; i++) {
      final a = a0 + i * pi / 2;
      canvas.drawLine(
        c + Offset(cos(a) * r * 0.22, sin(a) * r * 0.22),
        c + Offset(cos(a) * r * 0.55, sin(a) * r * 0.55),
        spoke,
      );
    }
  }

  void _screw(Canvas canvas, Offset c, double angle) {
    canvas.drawCircle(c, 4.2, Paint()..color = const Color(0xFF1E1711));
    canvas.drawCircle(
      c,
      3.4,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.4, -0.4),
          colors: [Color(0xFFE6C98A), _brassDark],
        ).createShader(Rect.fromCircle(center: c, radius: 3.4)),
    );
    final d = Offset(cos(angle) * 2.6, sin(angle) * 2.6);
    canvas.drawLine(
      c - d,
      c + d,
      Paint()
        ..color = const Color(0xFF3A2A18)
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(covariant BrassGearsPainter oldDelegate) =>
      oldDelegate.seed != seed;
}
