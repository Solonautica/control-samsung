// rusty_plate.dart
// Dibuja la carcasa de chapa antideslizante oxidada (semilla de melón) de
// la skin FUNDICIÓN (CHAPA OXIDADA).
//
// Capas, de abajo hacia arriba: óxido marrón de base, manchas de óxido de
// varios tonos, el dibujo en relieve de la chapa (los "granos" en diagonal,
// cada uno con su brillo y su sombra), picaduras, chorreados de óxido,
// escamas sueltas y bordes más oscuros.
// Usa siempre la misma "semilla", así el dibujo sale igual cada vez.
//
// Desarrollado by Edujgl (Tumba)

import 'dart:math';

import 'package:flutter/material.dart';

class RustyPlatePainter extends CustomPainter {
  const RustyPlatePainter({this.seed = 5});

  /// Cambiá este número para tener otras manchas de óxido.
  final int seed;

  /// Distancia entre los granos de la chapa, en píxeles.
  static const double step = 24;

  static const _rusts = [
    Color(0xFFA0521F),
    Color(0xFF7A3B17),
    Color(0xFF3B1F10),
    Color(0xFF6E5E52), // donde todavía se ve el acero
    Color(0xFFC06A2A),
    Color(0xFF5A2C12),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rnd = Random(seed);
    final w = size.width;
    final h = size.height;

    // 1) Óxido de base.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF6B3A1E), Color(0xFF4A2614), Color(0xFF2E180D)],
          stops: [0, 0.5, 1],
        ).createShader(rect),
    );

    // 2) Manchas de óxido de distintos tonos, difusas y superpuestas.
    final blots = 30 + (w * h / 6000).round();
    for (var i = 0; i < blots; i++) {
      final rad = 10 + rnd.nextDouble() * 55;
      canvas.drawCircle(
        Offset(rnd.nextDouble() * w, rnd.nextDouble() * h),
        rad,
        Paint()
          ..color = _rusts[rnd.nextInt(_rusts.length)].withAlpha(
            60 + rnd.nextInt(90),
          )
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, rad * 0.45),
      );
    }

    // 3) Dibujo de la chapa: granos alargados en diagonal, alternando la
    //    inclinación como un tablero de ajedrez.
    final shadow = Paint()
      ..color = Colors.black.withAlpha(150)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.2);
    final shine = Paint()
      ..strokeWidth = 1
      ..strokeCap = StrokeCap.round;
    const bar = RRect.fromLTRBXY(-8, -2.6, 8, 2.6, 2.6, 2.6);
    for (var row = 0; row * step < h + step; row++) {
      for (var col = 0; col * step < w + step; col++) {
        final c = Offset(col * step + step / 2, row * step + step / 2);
        final angle = (row + col).isEven ? pi / 4 : -pi / 4;
        // Cada grano tiene su propio tono de óxido.
        final base = Color.lerp(
          const Color(0xFF8A4A22),
          _rusts[rnd.nextInt(_rusts.length)],
          rnd.nextDouble() * 0.7,
        )!;
        canvas.save();
        canvas.translate(c.dx, c.dy);
        canvas.rotate(angle);
        canvas.drawRRect(bar.shift(const Offset(1.4, 1.8)), shadow);
        canvas.drawRRect(bar, Paint()..color = base);
        // Brillo arriba: el relieve atrapa la luz.
        shine.color = const Color(0xFFE8A060).withAlpha(50 + rnd.nextInt(70));
        canvas.drawLine(
          const Offset(-6.5, -1.6),
          const Offset(6.5, -1.6),
          shine,
        );
        canvas.restore();
      }
    }

    // 4) Picaduras: puntitos oscuros por todos lados.
    final pit = Paint();
    final pits = (w * h / 90).round();
    for (var i = 0; i < pits; i++) {
      pit.color = const Color(0xFF1E0E06).withAlpha(40 + rnd.nextInt(110));
      canvas.drawCircle(
        Offset(rnd.nextDouble() * w, rnd.nextDouble() * h),
        0.4 + rnd.nextDouble() * 1.1,
        pit,
      );
    }

    // 5) Chorreados de óxido que bajan.
    final streaks = 10 + (w * h / 20000).round();
    for (var i = 0; i < streaks; i++) {
      final x = rnd.nextDouble() * w;
      final top = rnd.nextDouble() * h * 0.8;
      final len = 30 + rnd.nextDouble() * 140;
      final sw = 2 + rnd.nextDouble() * 6;
      final sr = Rect.fromLTWH(x - sw / 2, top, sw, len);
      canvas.drawRect(
        sr,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF2A1308).withAlpha(120),
              Colors.transparent,
            ],
          ).createShader(sr)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5),
      );
    }

    // 6) Escamas de óxido más vivo, sueltas.
    final flake = Paint();
    for (var i = 0; i < 40; i++) {
      final p = Offset(rnd.nextDouble() * w, rnd.nextDouble() * h);
      flake.color = const Color(0xFFD9772E).withAlpha(70 + rnd.nextInt(90));
      final path = Path()..moveTo(p.dx, p.dy);
      for (var k = 0; k < 5; k++) {
        final a = k * 2 * pi / 5 + rnd.nextDouble() * 0.6;
        final d = 1.5 + rnd.nextDouble() * 3.5;
        path.lineTo(p.dx + cos(a) * d, p.dy + sin(a) * d);
      }
      path.close();
      canvas.drawPath(path, flake);
    }

    // 7) Bordes más oscuros.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          radius: 0.85,
          colors: [Colors.transparent, Colors.black.withAlpha(170)],
          stops: const [0.5, 1],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant RustyPlatePainter oldDelegate) =>
      oldDelegate.seed != seed;
}
