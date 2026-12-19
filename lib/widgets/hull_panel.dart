// hull_panel.dart
// Dibuja la carcasa de la skin NAVE: chapa gris gastada de nave espacial,
// con paneles, remaches, rayones y marcas de pantalla (HUD) en azul.
//
// Capas, de abajo hacia arriba: gris de base, paneles con sus uniones,
// remaches en las esquinas de cada panel, rayones y manchas, líneas de
// medición azules a los costados y algunos símbolos sueltos.
// Los símbolos son inventados (no son ningún alfabeto de película).
// Usa siempre la misma "semilla", así el dibujo sale igual cada vez.
//
// Desarrollado by Edujgl (Tumba)

import 'dart:math';

import 'package:flutter/material.dart';

class HullPanelPainter extends CustomPainter {
  const HullPanelPainter({this.seed = 23});

  /// Cambiá este número para tener otros rayones.
  final int seed;

  static const _blue = Color(0xFF4FC3F7);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rnd = Random(seed);
    final w = size.width;
    final h = size.height;

    // 1. Base de chapa gris, más clara arriba.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF454B52), Color(0xFF353A40), Color(0xFF2B2F34)],
        ).createShader(rect),
    );

    // 2. Paneles: una franja arriba, el cuerpo y una franja abajo, con un
    //    marco angosto a los costados.
    final seam = Paint()
      ..color = const Color(0xCC15181B)
      ..strokeWidth = 2;
    final seamLight = Paint()
      ..color = const Color(0x22FFFFFF)
      ..strokeWidth = 1;
    final cuts = [h * 0.14, h * 0.83];
    for (final y in cuts) {
      canvas.drawLine(Offset(0, y), Offset(w, y), seam);
      canvas.drawLine(Offset(0, y + 2), Offset(w, y + 2), seamLight);
    }
    for (final x in [w * 0.05, w * 0.95]) {
      canvas.drawLine(Offset(x, cuts[0]), Offset(x, cuts[1]), seam);
      canvas.drawLine(
        Offset(x + 2, cuts[0]),
        Offset(x + 2, cuts[1]),
        seamLight,
      );
    }

    // 3. Remaches en las esquinas de los paneles y a lo largo del marco.
    void rivet(Offset c) {
      canvas.drawCircle(c, 3.2, Paint()..color = const Color(0xFF1C1F23));
      canvas.drawCircle(
        c.translate(-0.6, -0.6),
        2.2,
        Paint()
          ..shader = const RadialGradient(
            colors: [Color(0xFF9AA1A9), Color(0xFF4A5057)],
          ).createShader(Rect.fromCircle(center: c, radius: 2.4)),
      );
    }

    for (final y in [h * 0.03, cuts[0] + 10, cuts[1] - 10, h * 0.97]) {
      rivet(Offset(w * 0.025, y));
      rivet(Offset(w * 0.975, y));
    }
    for (var y = cuts[0] + 60; y < cuts[1] - 40; y += 90) {
      rivet(Offset(w * 0.025, y));
      rivet(Offset(w * 0.975, y));
    }

    // 4. Rayones finos y manchas de desgaste.
    final scratch = Paint()..strokeWidth = 0.7;
    for (var i = 0; i < 90; i++) {
      final x = rnd.nextDouble() * w;
      final y = rnd.nextDouble() * h;
      final ang = rnd.nextDouble() * pi;
      final len = 4 + rnd.nextDouble() * 22;
      scratch.color = (rnd.nextBool() ? Colors.white : Colors.black).withAlpha(
        18 + rnd.nextInt(30),
      );
      canvas.drawLine(
        Offset(x, y),
        Offset(x + cos(ang) * len, y + sin(ang) * len),
        scratch,
      );
    }
    for (var i = 0; i < 14; i++) {
      final c = Offset(rnd.nextDouble() * w, rnd.nextDouble() * h);
      final r = 10 + rnd.nextDouble() * 34;
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..shader = RadialGradient(
            colors: [
              (rnd.nextBool() ? const Color(0xFF6B4A2E) : Colors.black)
                  .withAlpha(40),
              Colors.transparent,
            ],
          ).createShader(Rect.fromCircle(center: c, radius: r)),
      );
    }

    // 5. Marcas de pantalla (HUD) azules: rayitas de medición a los
    //    costados y corchetes en las esquinas del cuerpo.
    final tick = Paint()
      ..color = _blue.withAlpha(110)
      ..strokeWidth = 1.2;
    for (var y = cuts[0] + 24; y < cuts[1] - 16; y += 9) {
      final long = ((y - cuts[0]).round() ~/ 9) % 5 == 0;
      final l = long ? 9.0 : 5.0;
      canvas.drawLine(Offset(w * 0.08, y), Offset(w * 0.08 + l, y), tick);
      canvas.drawLine(Offset(w * 0.92 - l, y), Offset(w * 0.92, y), tick);
    }
    final bracket = Paint()
      ..color = _blue.withAlpha(150)
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;
    const b = 18.0;
    final t = cuts[0] + 8;
    final bt = cuts[1] - 8;
    final l = w * 0.12;
    final r = w * 0.88;
    canvas.drawPath(
      Path()
        ..moveTo(l, t + b)
        ..lineTo(l, t)
        ..lineTo(l + b, t)
        ..moveTo(r - b, t)
        ..lineTo(r, t)
        ..lineTo(r, t + b)
        ..moveTo(l, bt - b)
        ..lineTo(l, bt)
        ..lineTo(l + b, bt)
        ..moveTo(r - b, bt)
        ..lineTo(r, bt)
        ..lineTo(r, bt - b),
      bracket,
    );

    // 6. Lucecitas en la franja de abajo: azul, rojo y violeta.
    final leds = [_blue, const Color(0xFFFF4D4D), const Color(0xFFB57BFF)];
    for (var i = 0; i < leds.length; i++) {
      final c = Offset(w * 0.12 + i * 14, h * 0.915);
      canvas.drawCircle(
        c,
        6,
        Paint()
          ..color = leds[i].withAlpha(70)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
      canvas.drawCircle(c, 2.6, Paint()..color = leds[i]);
    }

    // 7. Símbolos inventados, chiquitos, como códigos de la nave.
    _text(canvas, '◇ N-07 ◇', Offset(w * 0.62, h * 0.9), _blue.withAlpha(140));
    _text(
      canvas,
      '▮▯▮▮ ZK-4',
      Offset(w * 0.13, h * 0.165),
      _blue.withAlpha(120),
    );
    _text(canvas, '△ 41·88', Offset(w * 0.68, h * 0.165), _blue.withAlpha(120));

    // 8. Bordes más oscuros.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const RadialGradient(
          radius: 1.0,
          colors: [Color(0x00000000), Color(0x66000000)],
          stops: [0.6, 1.0],
        ).createShader(rect),
    );
  }

  void _text(Canvas canvas, String s, Offset at, Color color) {
    final tp = TextPainter(
      text: TextSpan(
        text: s,
        style: TextStyle(
          color: color,
          fontSize: 9,
          letterSpacing: 1.5,
          fontFamily: 'monospace',
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, at);
  }

  @override
  bool shouldRepaint(covariant HullPanelPainter oldDelegate) =>
      oldDelegate.seed != seed;
}
