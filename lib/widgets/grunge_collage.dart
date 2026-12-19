// grunge_collage.dart
// Dibuja la carcasa de collage grunge de la skin FORJA (GRUNGE).
//
// Capas, de abajo hacia arriba: papel gastado, recortes de papel pegados
// encima, palabras sueltas tipo esténcil, trazos de tinta negra, manchas y
// salpicaduras de aerosol rojo oscuro con sus chorreados, rayones y bordes
// sucios. Las palabras son inventadas y genéricas.
// Usa siempre la misma "semilla", así el dibujo sale igual cada vez.
//
// Desarrollado by Edujgl (Tumba)

import 'dart:math';

import 'package:flutter/material.dart';

class GrungeCollagePainter extends CustomPainter {
  const GrungeCollagePainter({this.seed = 21});

  /// Cambiá este número para tener otro collage.
  final int seed;

  /// Palabras sueltas del collage. Podés cambiarlas por las que quieras.
  static const words = [
    'RUIDO',
    'SEÑAL',
    'ECO',
    'ESTÁTICA',
    'VOLTAJE',
    'EN VIVO',
    'CANAL 7',
    'FRECUENCIA',
    'GRITO',
    '0451',
  ];

  static const _red = Color(0xFF8E1B1B);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rnd = Random(seed);
    final w = size.width;
    final h = size.height;

    // 1) Papel gastado: gris claro, un poco más oscuro abajo.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFEAE7E1), Color(0xFFDAD6CE), Color(0xFFC9C4BA)],
          stops: [0, 0.55, 1],
        ).createShader(rect),
    );

    // 2) Recortes de papel pegados, un poco torcidos, con su sombra.
    const papers = [
      Color(0xFFF5F2EC),
      Color(0xFFD2CDC3),
      Color(0xFFBFB9AE),
      Color(0xFFE4DFD5),
    ];
    final scraps = 9 + (w * h / 40000).round();
    for (var i = 0; i < scraps; i++) {
      final pw = w * (0.25 + rnd.nextDouble() * 0.45);
      final ph = h * (0.06 + rnd.nextDouble() * 0.14);
      final c = Offset(rnd.nextDouble() * w, rnd.nextDouble() * h);
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(-0.18 + rnd.nextDouble() * 0.36);
      final r = Rect.fromCenter(center: Offset.zero, width: pw, height: ph);
      canvas.drawRect(
        r.shift(const Offset(2, 3)),
        Paint()
          ..color = Colors.black.withAlpha(28)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      );
      canvas.drawRect(
        r,
        Paint()..color = papers[rnd.nextInt(papers.length)].withAlpha(235),
      );
      // Algunos recortes llevan renglones finos, como de hoja impresa.
      if (rnd.nextBool()) {
        final ruled = Paint()
          ..color = Colors.black.withAlpha(22)
          ..strokeWidth = 1;
        for (var y = r.top + 6; y < r.bottom - 4; y += 6) {
          canvas.drawLine(
            Offset(r.left + 6, y),
            Offset(r.right - 6 - rnd.nextDouble() * pw * 0.3, y),
            ruled,
          );
        }
      }
      // Cinta adhesiva en una punta.
      if (rnd.nextDouble() < 0.4) {
        canvas.save();
        canvas.translate(r.left + 10, r.top);
        canvas.rotate(-0.6);
        canvas.drawRect(
          const Rect.fromLTWH(-14, -5, 28, 10),
          Paint()..color = const Color(0x66F2E8C8),
        );
        canvas.restore();
      }
      canvas.restore();
    }

    // 3) Palabras sueltas tipo esténcil, grandes y desteñidas.
    for (var i = 0; i < 7; i++) {
      final word = words[rnd.nextInt(words.length)];
      final big = rnd.nextDouble() < 0.35;
      final tp = TextPainter(
        text: TextSpan(
          text: word,
          style: TextStyle(
            color: (rnd.nextDouble() < 0.25 ? _red : Colors.black).withAlpha(
              40 + rnd.nextInt(60),
            ),
            fontSize: big
                ? 44 + rnd.nextDouble() * 20
                : 16 + rnd.nextDouble() * 14,
            fontWeight: FontWeight.w900,
            letterSpacing: big ? 6 : 3,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      canvas.save();
      canvas.translate(rnd.nextDouble() * w, rnd.nextDouble() * h);
      canvas.rotate(-0.25 + rnd.nextDouble() * 0.5);
      tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
      canvas.restore();
    }

    // 4) Trazos de tinta negra, como de pincel seco.
    for (var i = 0; i < 4; i++) {
      final start = Offset(rnd.nextDouble() * w, rnd.nextDouble() * h);
      final end =
          start +
          Offset(
            -w * 0.4 + rnd.nextDouble() * w * 0.8,
            -h * 0.15 + rnd.nextDouble() * h * 0.3,
          );
      final ctrl =
          Offset.lerp(start, end, 0.5)! +
          Offset(-60 + rnd.nextDouble() * 120, -60 + rnd.nextDouble() * 120);
      final path = Path()
        ..moveTo(start.dx, start.dy)
        ..quadraticBezierTo(ctrl.dx, ctrl.dy, end.dx, end.dy);
      final width = 4 + rnd.nextDouble() * 10;
      // Varias pasadas finas desparejas dan el efecto de pincel seco.
      for (var k = 0; k < 5; k++) {
        canvas.drawPath(
          path.shift(Offset(0, (k - 2) * width / 4)),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeWidth = width / 3
            ..color = Colors.black.withAlpha(60 + rnd.nextInt(90)),
        );
      }
    }

    // 5) Aerosol rojo oscuro: mancha difusa, salpicaduras y chorreados.
    final sprays = 3 + (w * h / 90000).round();
    for (var i = 0; i < sprays; i++) {
      final c = Offset(rnd.nextDouble() * w, rnd.nextDouble() * h * 0.8);
      final rad = 18 + rnd.nextDouble() * 38;
      canvas.drawCircle(
        c,
        rad,
        Paint()
          ..color = _red.withAlpha(90 + rnd.nextInt(70))
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, rad * 0.5),
      );
      final dot = Paint()..color = _red.withAlpha(200);
      for (var k = 0; k < 45; k++) {
        final a = rnd.nextDouble() * pi * 2;
        final d = rad * (0.6 + rnd.nextDouble() * 1.6);
        canvas.drawCircle(
          c + Offset(cos(a) * d, sin(a) * d),
          0.5 + rnd.nextDouble() * 1.8,
          dot,
        );
      }
      // Chorreados que bajan desde la mancha.
      final drips = 2 + rnd.nextInt(4);
      for (var k = 0; k < drips; k++) {
        final x = c.dx - rad * 0.6 + rnd.nextDouble() * rad * 1.2;
        final top = c.dy + rad * 0.2;
        final len = 20 + rnd.nextDouble() * 90;
        final dw = 1.5 + rnd.nextDouble() * 2.5;
        canvas.drawLine(
          Offset(x, top),
          Offset(x, top + len),
          Paint()
            ..color = _red.withAlpha(190)
            ..strokeWidth = dw
            ..strokeCap = StrokeCap.round,
        );
        canvas.drawCircle(Offset(x, top + len), dw * 0.9, dot);
      }
    }

    // 6) Rayones y marcas sueltas en negro.
    final mark = Paint()
      ..color = Colors.black.withAlpha(110)
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 10; i++) {
      final p = Offset(rnd.nextDouble() * w, rnd.nextDouble() * h);
      if (rnd.nextBool()) {
        // Una cruz chica.
        canvas.drawLine(p + const Offset(-5, -5), p + const Offset(5, 5), mark);
        canvas.drawLine(p + const Offset(5, -5), p + const Offset(-5, 5), mark);
      } else {
        // Un garabato en zigzag.
        final path = Path()..moveTo(p.dx, p.dy);
        for (var k = 1; k < 7; k++) {
          path.lineTo(p.dx + k * 6, p.dy + (k.isOdd ? -6 : 6));
        }
        canvas.drawPath(path, mark..style = PaintingStyle.stroke);
      }
    }

    // 7) Grano de papel y polvo.
    final grain = Paint();
    final specks = (w * h / 120).round();
    for (var i = 0; i < specks; i++) {
      grain.color = Colors.black.withAlpha(8 + rnd.nextInt(22));
      canvas.drawCircle(
        Offset(rnd.nextDouble() * w, rnd.nextDouble() * h),
        0.4 + rnd.nextDouble() * 0.7,
        grain,
      );
    }

    // 8) Bordes sucios.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          radius: 0.9,
          colors: [Colors.transparent, const Color(0xFF3A342C).withAlpha(110)],
          stops: const [0.6, 1],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant GrungeCollagePainter oldDelegate) =>
      oldDelegate.seed != seed;
}
