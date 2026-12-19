// themed_parts.dart
// Las partes del control con forma propia para las skins NAVE, LATÓN,
// CREMA, NEÓN y TITANIO: la cruz partida en gajos, los botones con marco, el
// volumen con su escala, el grupo de TV y los marcos de Netflix y YouTube.
//
// Todo se dibuja con código (CustomPainter), sin imágenes. Las skins de
// siempre (deck: DeckStyle.classic) no usan este archivo.
//
// Para tocar un color, buscá el nombre de la skin (nave, laton, crema,
// neon o titanio) en este archivo.
//
// Desarrollado by Edujgl (Tumba)

import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../skins.dart';

// ---------------------------------------------------------------------------
// Colores de cada estilo
// ---------------------------------------------------------------------------

const naveBlue = Color(0xFF4FC3F7);
const naveRed = Color(0xFFFF4D4D);
const naveOrange = Color(0xFFFF8A3D);
const naveViolet = Color(0xFFB07CFF);
const naveSteel = Color(0xFF9AA4AE);

const neonCyan = Color(0xFF3FE0FF);
const neonViolet = Color(0xFFC77DFF);
const neonPink = Color(0xFFFF5A7A);

const latonAmber = Color(0xFFFFB347);
const latonDark = Color(0xFF4A3418);

const cremaBlue = Color(0xFF3F6FB5);
const cremaCream = Color(0xFFF1DFC0);
const cremaSlate = Color(0xFF3A4550);
const cremaOrange = Color(0xFFE8612A);

const titanOrange = Color(0xFFFF8A1F);
const titanRed = Color(0xFFD8452A);
const titanText = Color(0xFFE4E4E4);

/// Disco de metal cepillado: un brillo que gira y rayitas en círculo.
void _brushDisc(Canvas canvas, Offset c, double r, {bool dark = false}) {
  final rect = Rect.fromCircle(center: c, radius: r);
  final k = dark ? 0.75 : 1.0;
  Color g(int v) {
    final x = (v * k).round().clamp(0, 250);
    return Color.fromARGB(255, x, x, x + 4);
  }

  canvas.drawCircle(
    c,
    r,
    Paint()
      ..shader = SweepGradient(
        center: Alignment.center,
        colors: [g(70), g(118), g(66), g(54), g(104), g(62), g(70)],
        stops: const [0, 0.13, 0.3, 0.5, 0.63, 0.8, 1],
      ).createShader(rect),
  );
  canvas.save();
  canvas.clipPath(Path()..addOval(rect));
  for (var i = 1; i < 60; i++) {
    canvas.drawCircle(
      c,
      r * i / 60,
      _stroke(
        i.isEven ? const Color(0x10FFFFFF) : const Color(0x14000000),
        0.7,
      ),
    );
  }
  canvas.restore();
}

/// Rectángulo de metal cepillado con rayitas horizontales.
void _brushRect(Canvas canvas, RRect rr, {bool dark = false}) {
  final rect = rr.outerRect;
  canvas.drawRRect(
    rr,
    _linear(
      rect,
      dark
          ? const [Color(0xFF3C3D42), Color(0xFF26272B), Color(0xFF34353A)]
          : const [Color(0xFF66686E), Color(0xFF3E3F44), Color(0xFF55575C)],
    ),
  );
  canvas.save();
  canvas.clipRRect(rr);
  var i = 0;
  for (var y = rect.top + 1.5; y < rect.bottom; y += 2.2) {
    canvas.drawLine(
      Offset(rect.left, y),
      Offset(rect.right, y),
      _stroke(
        i % 3 == 0 ? const Color(0x14FFFFFF) : const Color(0x10000000),
        0.7,
      ),
    );
    i++;
  }
  canvas.restore();
}

// ---------------------------------------------------------------------------
// Zona que se aprieta (igual que RemoteButton: vibra, y si repeat es true
// repite la tecla mientras el dedo sigue apoyado).
// ---------------------------------------------------------------------------

class PressArea extends StatefulWidget {
  const PressArea({
    super.key,
    required this.builder,
    required this.onPressed,
    this.onLongPress,
    this.repeat = false,
  });

  final Widget Function(bool pressed) builder;
  final VoidCallback onPressed;
  final VoidCallback? onLongPress;
  final bool repeat;

  @override
  State<PressArea> createState() => _PressAreaState();
}

class _PressAreaState extends State<PressArea> {
  bool _pressed = false;
  Timer? _delay;
  Timer? _repeat;

  void _fire() {
    HapticFeedback.lightImpact();
    widget.onPressed();
  }

  void _start() {
    setState(() => _pressed = true);
    _fire();
    _delay = Timer(const Duration(milliseconds: 450), () {
      _repeat = Timer.periodic(
        const Duration(milliseconds: 140),
        (_) => widget.onPressed(),
      );
    });
  }

  void _up() {
    _delay?.cancel();
    _repeat?.cancel();
    if (mounted) setState(() => _pressed = false);
  }

  @override
  void dispose() {
    _delay?.cancel();
    _repeat?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final child = MediaQuery.withNoTextScaling(child: widget.builder(_pressed));
    if (widget.repeat) {
      return Listener(
        onPointerDown: (_) => _start(),
        onPointerUp: (_) => _up(),
        onPointerCancel: (_) => _up(),
        child: child,
      );
    }
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        _fire();
        _up();
      },
      onTapCancel: _up,
      onLongPress: widget.onLongPress,
      child: child,
    );
  }
}

// ---------------------------------------------------------------------------
// Ayudas de dibujo
// ---------------------------------------------------------------------------

Paint _fill(Color c) => Paint()..color = c;

Paint _stroke(Color c, double w) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

Paint _glow(Color c, double w, double blur) =>
    _stroke(c, w)..maskFilter = MaskFilter.blur(BlurStyle.normal, blur);

Paint _glowFill(Color c, double blur) => Paint()
  ..color = c
  ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur);

Paint _linear(Rect r, List<Color> colors, {List<double>? stops}) => Paint()
  ..shader = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: colors,
    stops: stops,
  ).createShader(r);

Paint _vertical(Rect r, List<Color> colors) => Paint()
  ..shader = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: colors,
  ).createShader(r);

Paint _radial(
  Rect r,
  List<Color> colors, {
  List<double>? stops,
  Alignment center = Alignment.center,
}) => Paint()
  ..shader = RadialGradient(
    center: center,
    colors: colors,
    stops: stops,
  ).createShader(r);

Color _mix(Color a, Color b, double t) => Color.lerp(a, b, t)!;

/// Gajo de anillo: de r0 a r1, centrado en el ángulo mid, con ancho span.
Path _sector(Offset c, double r0, double r1, double mid, double span) {
  final a0 = mid - span / 2;
  return Path()
    ..arcTo(Rect.fromCircle(center: c, radius: r1), a0, span, true)
    ..arcTo(Rect.fromCircle(center: c, radius: r0), a0 + span, -span, false)
    ..close();
}

/// Engranaje: dientes alrededor de un círculo.
Path _gear(Offset c, double r, int teeth) {
  final path = Path();
  final n = teeth * 4;
  for (var i = 0; i <= n; i++) {
    final a = i / n * 2 * pi;
    final rr = (i % 4 < 2) ? r : r * 0.84;
    final p = c + Offset(cos(a), sin(a)) * rr;
    if (i == 0) {
      path.moveTo(p.dx, p.dy);
    } else {
      path.lineTo(p.dx, p.dy);
    }
  }
  return path..close();
}

/// Flechita (chevron) que apunta hacia el ángulo dado.
void _chevron(
  Canvas canvas,
  Offset m,
  double angle,
  double k,
  Color color,
  double width, {
  bool glow = false,
}) {
  final u = Offset(cos(angle), sin(angle));
  final v = Offset(-sin(angle), cos(angle));
  final tip = m + u * (k * 0.5);
  final a = m - u * (k * 0.5) + v * k;
  final b = m - u * (k * 0.5) - v * k;
  final p = Path()
    ..moveTo(a.dx, a.dy)
    ..lineTo(tip.dx, tip.dy)
    ..lineTo(b.dx, b.dy);
  if (glow) canvas.drawPath(p, _glow(color.withAlpha(170), width * 2.4, 4));
  canvas.drawPath(p, _stroke(color, width));
}

void _text(
  Canvas canvas,
  String t,
  Offset center,
  double size,
  Color color, {
  String? family,
  double rotate = 0,
  FontWeight weight = FontWeight.w800,
  List<Shadow>? shadows,
}) {
  final tp = TextPainter(
    text: TextSpan(
      text: t,
      style: TextStyle(
        color: color,
        fontSize: size,
        fontWeight: weight,
        fontFamily: family ?? 'Roboto',
        letterSpacing: 1,
        shadows: shadows,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  canvas.save();
  canvas.translate(center.dx, center.dy);
  canvas.rotate(rotate);
  tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
  canvas.restore();
}

/// Tornillo de cabeza ranurada (LATÓN y NAVE).
void _screw(Canvas canvas, Offset c, double r, {Color? color}) {
  canvas.drawCircle(c, r, _fill(color ?? const Color(0xFFC9A766)));
  canvas.drawCircle(c, r, _stroke(const Color(0x99000000), r * 0.25));
  canvas.drawLine(
    c + Offset(-r * 0.6, -r * 0.3),
    c + Offset(r * 0.6, r * 0.3),
    _stroke(const Color(0xAA2A1C0E), r * 0.3),
  );
}

// ---------------------------------------------------------------------------
// La cruz de flechas
// ---------------------------------------------------------------------------

class _Dir {
  const _Dir(this.key, this.angle, this.word);
  final String key;
  final double angle;
  final String word;
}

const _dirs = [
  _Dir('KEY_UP', -pi / 2, 'UP'),
  _Dir('KEY_RIGHT', 0, 'RIGHT'),
  _Dir('KEY_DOWN', pi / 2, 'DOWN'),
  _Dir('KEY_LEFT', pi, 'LEFT'),
];

/// Medidas de la cruz según el estilo (en proporción al tamaño).
class _Geo {
  _Geo(DeckStyle deck, double s) : half = s / 2 {
    switch (deck) {
      case DeckStyle.nave:
        rOut = s * 0.47;
        rIn = s * 0.255;
        span = 80 * pi / 180;
        okR = s * 0.165;
        break;
      case DeckStyle.neon:
        rOut = s * 0.435;
        rIn = s * 0.25;
        span = 58 * pi / 180;
        okR = s * 0.145;
        break;
      case DeckStyle.laton:
        rOut = s * 0.385;
        rIn = s * 0.205;
        span = 52 * pi / 180;
        okR = s * 0.125;
        break;
      case DeckStyle.titanio:
        rOut = s * 0.485;
        rIn = s * 0.185;
        span = 90 * pi / 180;
        okR = s * 0.13;
        btn = s * 0.24;
        dist = s * 0.335;
        break;
      case DeckStyle.crema:
      case DeckStyle.classic:
        rOut = s * 0.45;
        rIn = s * 0.25;
        span = 80 * pi / 180;
        okR = s * 0.15;
        btn = s * 0.235;
        dist = s * 0.33;
        break;
    }
  }

  final double half;
  late double rOut;
  late double rIn;
  late double span;
  late double okR;
  double btn = 0;
  double dist = 0;
}

/// La cruz de flechas con OK, con la forma de la skin.
/// onKey recibe el código de la tecla (KEY_UP, KEY_ENTER, ...).
class ThemedDpad extends StatelessWidget {
  const ThemedDpad({super.key, required this.size, required this.onKey});

  final double size;
  final void Function(String key) onKey;

  @override
  Widget build(BuildContext context) {
    final skin = SkinScope.of(context);
    final deck = skin.deck;
    final g = _Geo(deck, size);
    final c = Offset(size / 2, size / 2);
    final children = <Widget>[
      Positioned.fill(child: CustomPaint(painter: _DpadBackPainter(deck, g))),
    ];

    for (final d in _dirs) {
      if (deck == DeckStyle.crema) {
        final p = c + Offset(cos(d.angle), sin(d.angle)) * g.dist;
        children.add(
          Positioned(
            left: p.dx - g.btn / 2,
            top: p.dy - g.btn / 2,
            child: PressArea(
              repeat: true,
              onPressed: () => onKey(d.key),
              builder: (pressed) => CustomPaint(
                size: Size.square(g.btn),
                painter: _CremaArrowPainter(d.angle, pressed),
              ),
            ),
          ),
        );
      } else {
        children.add(
          Positioned.fill(
            child: PressArea(
              repeat: true,
              onPressed: () => onKey(d.key),
              builder: (pressed) => CustomPaint(
                painter: _SegmentPainter(
                  deck,
                  g,
                  d.angle,
                  d.word,
                  pressed,
                  skin.fontFamily,
                ),
              ),
            ),
          ),
        );
      }
    }

    final box = g.okR * 2.8;
    children.add(
      Positioned(
        left: c.dx - box / 2,
        top: c.dy - box / 2,
        child: PressArea(
          onPressed: () => onKey('KEY_ENTER'),
          builder: (pressed) => CustomPaint(
            size: Size.square(box),
            painter: _OkPainter(deck, g.okR, pressed, skin.fontFamily),
          ),
        ),
      ),
    );

    return SizedBox.square(
      dimension: size,
      child: Stack(clipBehavior: Clip.none, children: children),
    );
  }
}

class _DpadBackPainter extends CustomPainter {
  _DpadBackPainter(this.deck, this.g);

  final DeckStyle deck;
  final _Geo g;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final c = Offset(s / 2, s / 2);
    switch (deck) {
      case DeckStyle.nave:
        _nave(canvas, c, s);
        break;
      case DeckStyle.neon:
        _neon(canvas, c, s);
        break;
      case DeckStyle.laton:
        _laton(canvas, c, s);
        break;
      case DeckStyle.titanio:
        _titanio(canvas, c, s);
        break;
      case DeckStyle.crema:
      case DeckStyle.classic:
        _crema(canvas, c, s);
        break;
    }
  }

  void _titanio(Canvas canvas, Offset c, double s) {
    final r = s * 0.49;
    canvas.drawCircle(
      c + const Offset(0, 6),
      r,
      _glowFill(const Color(0xAA000000), 10),
    );
    // Borde oscuro y bisel.
    canvas.drawCircle(
      c,
      r,
      _linear(Rect.fromCircle(center: c, radius: r), const [
        Color(0xFF55575C),
        Color(0xFF141416),
      ]),
    );
    _brushDisc(canvas, c, r * 0.965);
    canvas.drawCircle(c, r * 0.965, _stroke(const Color(0xFF1A1B1E), 1.4));
    // Ranuras en diagonal que separan los cuatro gajos.
    for (var q = 0; q < 4; q++) {
      final a = pi / 4 + q * pi / 2;
      final u = Offset(cos(a), sin(a));
      final p0 = c + u * (s * 0.17);
      final p1 = c + u * (r * 0.96);
      canvas.drawLine(p0, p1, _stroke(const Color(0xFF0E0E10), s * 0.014));
      canvas.drawLine(
        p0 + const Offset(1.2, 1.2),
        p1 + const Offset(1.2, 1.2),
        _stroke(const Color(0x30FFFFFF), 1),
      );
    }
    // Hueco del OK.
    final h = s * 0.185;
    canvas.drawCircle(c, h, _fill(const Color(0xFF151618)));
    canvas.drawCircle(c, h, _stroke(const Color(0x40FFFFFF), 1));
  }

  void _nave(Canvas canvas, Offset c, double s) {
    // Anillo de mira con marcas.
    final hud = s * 0.497;
    canvas.drawCircle(c, hud, _stroke(naveBlue.withAlpha(90), 1));
    for (var i = 0; i < 72; i++) {
      final a = i * 5 * pi / 180;
      final u = Offset(cos(a), sin(a));
      final len = i % 6 == 0 ? s * 0.03 : s * 0.014;
      canvas.drawLine(
        c + u * hud,
        c + u * (hud - len),
        _stroke(naveBlue.withAlpha(i % 6 == 0 ? 150 : 80), 1),
      );
    }
    // Base de metal oscuro.
    final base = Rect.fromCircle(center: c, radius: g.rOut + s * 0.012);
    canvas.drawCircle(
      c,
      g.rOut + s * 0.012,
      _radial(base, const [Color(0xFF2E3338), Color(0xFF14171A)]),
    );
    canvas.drawCircle(
      c,
      g.rOut + s * 0.012,
      _stroke(const Color(0xFF7A8086), 1.6),
    );
    // Hueco del OK con marcas azules.
    canvas.drawCircle(c, g.rIn - s * 0.01, _fill(const Color(0xFF0E1114)));
    for (var i = 0; i < 24; i++) {
      final a = i * 15 * pi / 180;
      final u = Offset(cos(a), sin(a));
      canvas.drawLine(
        c + u * (g.rIn - s * 0.02),
        c + u * (g.rIn - s * 0.04),
        _stroke(naveBlue.withAlpha(140), 1.2),
      );
    }
  }

  void _neon(Canvas canvas, Offset c, double s) {
    // Arcos violetas de los costados, con puntos en las puntas.
    final rv = s * 0.49;
    final rect = Rect.fromCircle(center: c, radius: rv);
    for (final mid in [0.0, pi]) {
      final a0 = mid - 55 * pi / 180;
      const sw = 110 * pi / 180;
      canvas.drawArc(rect, a0, sw, false, _glow(neonViolet, 5, 5));
      canvas.drawArc(rect, a0, sw, false, _stroke(neonViolet, 2));
      for (final a in [a0, a0 + sw]) {
        final p = c + Offset(cos(a), sin(a)) * rv;
        canvas.drawCircle(p, 6, _glowFill(neonViolet, 4));
        canvas.drawCircle(p, 3.5, _fill(const Color(0xFFE9C8FF)));
      }
    }
    // Círculo celeste y miras.
    canvas.drawCircle(c, s * 0.455, _stroke(neonCyan.withAlpha(170), 1.2));
    for (final d in _dirs) {
      final u = Offset(cos(d.angle), sin(d.angle));
      canvas.drawLine(
        c + u * (s * 0.46),
        c + u * (s * 0.5),
        _stroke(neonCyan, 1.4),
      );
    }
    // Marcas en los huecos entre gajos.
    for (var q = 0; q < 4; q++) {
      final mid = pi / 4 + q * pi / 2;
      for (var k = -6; k <= 6; k++) {
        final a = mid + k * 2.6 * pi / 180;
        final u = Offset(cos(a), sin(a));
        canvas.drawLine(
          c + u * (s * 0.33),
          c + u * (s * (k % 3 == 0 ? 0.40 : 0.38)),
          _stroke(neonCyan.withAlpha(90), 1),
        );
      }
    }
    // Anillo violeta alrededor del OK.
    canvas.drawCircle(c, g.rIn - 2, _glow(neonViolet, 4, 4));
    canvas.drawCircle(c, g.rIn - 2, _stroke(neonViolet, 1.5));
  }

  void _laton(Canvas canvas, Offset c, double s) {
    // Engranajes chicos atrás, en las diagonales.
    for (var q = 0; q < 4; q++) {
      final a = pi / 4 + q * pi / 2;
      final gc = c + Offset(cos(a), sin(a)) * (s * 0.43);
      final gp = _gear(gc, s * 0.085, 11);
      final r = Rect.fromCircle(center: gc, radius: s * 0.085);
      canvas.drawPath(
        gp,
        _linear(r, const [Color(0xFFB8955A), Color(0xFF6E5228)]),
      );
      canvas.drawPath(gp, _stroke(latonDark, 1.2));
      canvas.drawCircle(gc, s * 0.022, _fill(const Color(0xFF2A1E12)));
    }
    // Rueda de bronce exterior.
    final outer = s * 0.47;
    final inner = s * 0.40;
    final ring = Path()
      ..fillType = PathFillType.evenOdd
      ..addOval(Rect.fromCircle(center: c, radius: outer))
      ..addOval(Rect.fromCircle(center: c, radius: inner));
    canvas.drawCircle(c, outer + 2, _glowFill(const Color(0x88000000), 6));
    canvas.drawPath(
      ring,
      _linear(Rect.fromCircle(center: c, radius: outer), const [
        Color(0xFFE8CB8A),
        Color(0xFFB08C50),
        Color(0xFF6E5228),
      ]),
    );
    canvas.drawCircle(c, outer, _stroke(latonDark, 1.6));
    canvas.drawCircle(c, inner, _stroke(latonDark, 1.6));
    for (var i = 0; i < 12; i++) {
      final a = (i * 30 + 15) * pi / 180;
      _screw(canvas, c + Offset(cos(a), sin(a)) * (s * 0.435), s * 0.012);
    }
    // Fondo oscuro y aro de cobre.
    canvas.drawCircle(c, inner, _fill(const Color(0xFF2A2018)));
    canvas.drawCircle(
      c,
      s * 0.392,
      _stroke(const Color(0xFFB06A44), s * 0.016),
    );
    // Ranuras ámbar que brillan, a los costados de cada rayo.
    for (final r in [s * 0.295, s * 0.35]) {
      final rect = Rect.fromCircle(center: c, radius: r);
      for (var q = 0; q < 4; q++) {
        final mid = pi / 4 + q * pi / 2;
        for (final side in [-1, 1]) {
          final a0 = mid + side * 22 * pi / 180 - 7 * pi / 180;
          canvas.drawArc(
            rect,
            a0,
            14 * pi / 180,
            false,
            _glow(latonAmber.withAlpha(200), s * 0.045, 5),
          );
          canvas.drawArc(
            rect,
            a0,
            14 * pi / 180,
            false,
            _stroke(const Color(0xFFFFD58A), s * 0.022),
          );
        }
      }
    }
    // Rayos de bronce en diagonal.
    for (var q = 0; q < 4; q++) {
      final a = pi / 4 + q * pi / 2;
      final u = Offset(cos(a), sin(a));
      final p0 = c + u * (s * 0.17);
      final p1 = c + u * (s * 0.40);
      canvas.drawLine(p0, p1, _stroke(latonDark, s * 0.05));
      canvas.drawLine(p0, p1, _stroke(const Color(0xFFC39C58), s * 0.036));
      _screw(canvas, c + u * (s * 0.385), s * 0.011);
    }
  }

  void _crema(Canvas canvas, Offset c, double s) {
    final r = s * 0.48;
    canvas.drawCircle(
      c + const Offset(0, 4),
      r,
      _glowFill(const Color(0x33000000), 8),
    );
    canvas.drawCircle(
      c,
      r,
      _linear(Rect.fromCircle(center: c, radius: r), const [
        Color(0xFFF6F2E9),
        Color(0xFFDFD7C6),
      ]),
    );
    canvas.drawCircle(c, r, _stroke(const Color(0xFFD0C7B4), 1.2));
    final r2 = s * 0.31;
    canvas.drawCircle(
      c,
      r2,
      _linear(Rect.fromCircle(center: c, radius: r2), const [
        Color(0xFFDCD4C3),
        Color(0xFFF2EDE3),
      ]),
    );
    canvas.drawCircle(c, r2, _stroke(const Color(0xFFD3CAB8), 1));
  }

  @override
  bool hitTest(Offset position) => false;

  @override
  bool shouldRepaint(covariant _DpadBackPainter old) =>
      old.deck != deck || old.g.rOut != g.rOut;
}

class _SegmentPainter extends CustomPainter {
  _SegmentPainter(
    this.deck,
    this.g,
    this.angle,
    this.word,
    this.pressed,
    this.family,
  );

  final DeckStyle deck;
  final _Geo g;
  final double angle;
  final String word;
  final bool pressed;
  final String? family;

  Path _path(Size size) =>
      _sector(size.center(Offset.zero), g.rIn, g.rOut, angle, g.span);

  @override
  bool hitTest(Offset position) {
    // El gajo se puede tocar un poco más allá de su borde.
    final c = Offset(g.half, g.half);
    final d = position - c;
    final dist = d.distance;
    var diff = (atan2(d.dy, d.dx) - angle) % (2 * pi);
    if (diff > pi) diff -= 2 * pi;
    return dist >= g.rIn - 2 && dist <= g.rOut + 10 && diff.abs() <= pi / 4;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final c = size.center(Offset.zero);
    final path = _path(size);
    final bounds = path.getBounds();
    final u = Offset(cos(angle), sin(angle));
    switch (deck) {
      case DeckStyle.nave:
        canvas.drawPath(
          path,
          _linear(
            bounds,
            pressed
                ? const [
                    Color(0xFF7C848C),
                    Color(0xFF4A5157),
                    Color(0xFF30353A),
                  ]
                : const [
                    Color(0xFF666D74),
                    Color(0xFF3A4046),
                    Color(0xFF23272B),
                  ],
          ),
        );
        canvas.save();
        canvas.clipPath(path);
        final grid = _stroke(naveBlue.withAlpha(pressed ? 90 : 45), 1);
        for (final k in [-0.25, 0.0, 0.25]) {
          final a = angle + k * g.span;
          final v = Offset(cos(a), sin(a));
          canvas.drawLine(c + v * g.rIn, c + v * g.rOut, grid);
        }
        for (final f in [0.35, 0.65]) {
          final r = g.rIn + (g.rOut - g.rIn) * f;
          canvas.drawArc(
            Rect.fromCircle(center: c, radius: r),
            angle - g.span / 2,
            g.span,
            false,
            grid,
          );
        }
        // Rayones.
        canvas.drawLine(
          c + u * (g.rOut * 0.8) + Offset(-u.dy, u.dx) * 12,
          c + u * (g.rOut * 0.72) + Offset(-u.dy, u.dx) * 30,
          _stroke(const Color(0x22FFFFFF), 1),
        );
        canvas.restore();
        // Borde de metal claro afuera.
        final rim = s * 0.024;
        canvas.drawArc(
          Rect.fromCircle(center: c, radius: g.rOut - rim / 2),
          angle - g.span / 2 + 0.02,
          g.span - 0.04,
          false,
          Paint()
            ..color = const Color(0xFFA3AAB1)
            ..style = PaintingStyle.stroke
            ..strokeWidth = rim,
        );
        canvas.drawPath(path, _stroke(const Color(0xFF101316), 1.4));
        _chevron(
          canvas,
          c + u * ((g.rIn + g.rOut) / 2 + s * 0.01),
          angle,
          s * 0.05,
          pressed ? Colors.white : const Color(0xFF8FE3FF),
          s * 0.013,
          glow: true,
        );
        break;
      case DeckStyle.neon:
        canvas.drawPath(
          path,
          _fill(pressed ? const Color(0x553FE0FF) : const Color(0x1A3FE0FF)),
        );
        canvas.drawPath(path, _glow(neonCyan.withAlpha(150), 4, 4));
        canvas.drawPath(path, _stroke(neonCyan, 1.6));
        canvas.drawArc(
          Rect.fromCircle(center: c, radius: g.rOut - 5),
          angle - g.span * 0.2,
          g.span * 0.4,
          false,
          _stroke(neonCyan, 4),
        );
        _chevron(
          canvas,
          c + u * ((g.rIn + g.rOut) / 2),
          angle,
          s * 0.045,
          pressed ? Colors.white : neonCyan,
          s * 0.012,
          glow: true,
        );
        break;
      case DeckStyle.laton:
        canvas.drawPath(
          path.shift(const Offset(2, 3)),
          _glowFill(const Color(0x99000000), 3),
        );
        canvas.drawPath(
          path,
          _linear(
            bounds,
            pressed
                ? const [
                    Color(0xFFC9AE72),
                    Color(0xFF9C7A42),
                    Color(0xFF6A4E26),
                  ]
                : const [
                    Color(0xFFE8CE90),
                    Color(0xFFB8955A),
                    Color(0xFF7E6032),
                  ],
          ),
        );
        canvas.drawPath(path, _stroke(latonDark, 1.6));
        for (final side in [-1, 1]) {
          final a = angle + side * g.span * 0.36;
          _screw(
            canvas,
            c + Offset(cos(a), sin(a)) * (g.rOut - s * 0.026),
            s * 0.011,
          );
        }
        _chevron(
          canvas,
          c + u * (g.rIn + (g.rOut - g.rIn) * 0.64),
          angle,
          s * 0.042,
          pressed ? Colors.white : latonAmber,
          s * 0.014,
          glow: true,
        );
        var rot = 0.0;
        if (word == 'RIGHT') rot = pi / 2;
        if (word == 'LEFT') rot = -pi / 2;
        _text(
          canvas,
          word,
          c + u * (g.rIn + (g.rOut - g.rIn) * 0.26),
          s * 0.034,
          const Color(0xFF3A2810),
          family: family,
          rotate: rot,
        );
        break;
      case DeckStyle.titanio:
        if (pressed) canvas.drawPath(path, _fill(const Color(0x33000000)));
        final bc = c + u * g.dist;
        final br = g.btn / 2;
        canvas.drawCircle(
          bc + const Offset(0, 4),
          br,
          _glowFill(const Color(0x99000000), 5),
        );
        canvas.drawCircle(
          bc,
          br,
          _linear(Rect.fromCircle(center: bc, radius: br), const [
            Color(0xFF6A6C72),
            Color(0xFF151618),
          ]),
        );
        _brushDisc(canvas, bc, br * 0.86, dark: pressed);
        canvas.drawCircle(bc, br * 0.86, _stroke(const Color(0xFF16171A), 1.2));
        canvas.drawArc(
          Rect.fromCircle(center: bc, radius: br * 0.74),
          pi * 1.1,
          pi * 0.8,
          false,
          _stroke(const Color(0x28FFFFFF), 1.6),
        );
        _chevron(canvas, bc, angle, br * 0.32, titanText, br * 0.12);
        break;
      case DeckStyle.crema:
      case DeckStyle.classic:
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _SegmentPainter old) =>
      old.pressed != pressed || old.deck != deck || old.g.rOut != g.rOut;
}

class _CremaArrowPainter extends CustomPainter {
  _CremaArrowPainter(this.angle, this.pressed);

  final double angle;
  final bool pressed;

  @override
  bool hitTest(Offset position) => true;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final c = size.center(Offset.zero);
    final r = w / 2;
    canvas.drawCircle(
      c + const Offset(0, 4),
      r * 0.96,
      _glowFill(const Color(0x55000000), 5),
    );
    final rect = Rect.fromCircle(center: c, radius: r);
    canvas.drawCircle(
      c,
      r,
      _radial(
        rect,
        pressed
            ? const [Color(0xFF3E4852), Color(0xFF262D34)]
            : const [Color(0xFF59646F), Color(0xFF2F373F)],
        center: const Alignment(-0.3, -0.4),
      ),
    );
    canvas.drawCircle(c, r - 0.8, _stroke(const Color(0xFF1E252B), 1.6));
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r * 0.82),
      pi * 1.1,
      pi * 0.8,
      false,
      _stroke(const Color(0x22FFFFFF), 2),
    );
    _chevron(canvas, c, angle, w * 0.15, const Color(0xFFEDE8DE), w * 0.06);
    final dot = c + Offset(cos(angle), sin(angle)) * (r * 0.66);
    canvas.drawCircle(dot, w * 0.07, _glowFill(const Color(0xAAFF7A2E), 3));
    canvas.drawCircle(dot, w * 0.045, _fill(const Color(0xFFFF7A2E)));
  }

  @override
  bool shouldRepaint(covariant _CremaArrowPainter old) =>
      old.pressed != pressed;
}

class _OkPainter extends CustomPainter {
  _OkPainter(this.deck, this.r, this.pressed, this.family);

  final DeckStyle deck;
  final double r;
  final bool pressed;
  final String? family;

  @override
  bool hitTest(Offset position) =>
      (position - Offset(r * 1.4, r * 1.4)).distance <= r * 1.05;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final rect = Rect.fromCircle(center: c, radius: r);
    final textShadow = const [
      Shadow(color: Color(0xAA000000), blurRadius: 4, offset: Offset(0, 1)),
    ];
    switch (deck) {
      case DeckStyle.nave:
        canvas.drawCircle(
          c,
          r,
          _linear(rect, const [
            Color(0xFF8A9096),
            Color(0xFF3A4046),
            Color(0xFF1C2024),
          ]),
        );
        canvas.drawCircle(
          c,
          r * 0.86,
          _glowFill(naveBlue.withAlpha(pressed ? 230 : 170), 10),
        );
        canvas.drawCircle(
          c,
          r * 0.8,
          _radial(
            rect,
            pressed
                ? const [
                    Colors.white,
                    Color(0xFF8FE3FF),
                    Color(0xFF1E88E5),
                    Color(0xFF0B3D66),
                  ]
                : const [
                    Color(0xFFE3FAFF),
                    Color(0xFF4FC3F7),
                    Color(0xFF0D4F86),
                    Color(0xFF07243D),
                  ],
            stops: const [0, 0.3, 0.65, 0.8],
          ),
        );
        for (final d in _dirs) {
          final u = Offset(cos(d.angle), sin(d.angle));
          canvas.drawLine(
            c + u * (r * 0.55),
            c + u * (r * 0.72),
            _stroke(const Color(0xAAE3FAFF), 1.4),
          );
        }
        canvas.drawCircle(c, r * 0.8, _stroke(const Color(0xFF8FE3FF), 1.2));
        _text(
          canvas,
          'OK',
          c,
          r * 0.42,
          Colors.white,
          family: family,
          shadows: textShadow,
        );
        break;
      case DeckStyle.neon:
        canvas.drawCircle(
          c,
          r * 1.05,
          _glowFill(neonCyan.withAlpha(pressed ? 220 : 160), 14),
        );
        canvas.drawCircle(
          c,
          r,
          _radial(
            rect,
            const [
              Color(0xFFF0FDFF),
              Color(0xFF7DF4FF),
              Color(0xFF1590C0),
              Color(0xFF0A2D4A),
            ],
            stops: const [0, 0.25, 0.7, 1],
            center: const Alignment(-0.3, -0.35),
          ),
        );
        for (final tilt in [-0.45, 0.45]) {
          canvas.save();
          canvas.translate(c.dx, c.dy);
          canvas.rotate(tilt);
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset.zero,
              width: r * 2.3,
              height: r * 0.8,
            ),
            _stroke(const Color(0x88BFF6FF), 1),
          );
          canvas.restore();
        }
        canvas.drawCircle(c, r, _stroke(const Color(0xFFBFF6FF), 1.2));
        _text(
          canvas,
          'OK',
          c,
          r * 0.46,
          Colors.white,
          family: family,
          shadows: textShadow,
        );
        break;
      case DeckStyle.laton:
        final gp = _gear(c, r * 1.33, 16);
        canvas.drawPath(
          gp.shift(const Offset(2, 3)),
          _glowFill(const Color(0x99000000), 3),
        );
        canvas.drawPath(
          gp,
          _linear(Rect.fromCircle(center: c, radius: r * 1.33), const [
            Color(0xFFE8CB8A),
            Color(0xFFB08C50),
            Color(0xFF6E5228),
          ]),
        );
        canvas.drawPath(gp, _stroke(latonDark, 1.2));
        canvas.drawCircle(c, r * 1.06, _fill(const Color(0xFF6E5228)));
        canvas.drawCircle(c, r * 1.06, _stroke(latonDark, 1.2));
        canvas.drawCircle(
          c,
          r * 1.05,
          _glowFill(latonAmber.withAlpha(pressed ? 255 : 170), 8),
        );
        canvas.drawCircle(
          c,
          r,
          _radial(
            rect,
            pressed
                ? const [
                    Color(0xFFFFF8D0),
                    Color(0xFFFFC860),
                    Color(0xFFE08A1E),
                    Color(0xFF7A3E05),
                  ]
                : const [
                    Color(0xFFFFF0B0),
                    Color(0xFFFFB340),
                    Color(0xFFD0720E),
                    Color(0xFF6A3304),
                  ],
            stops: const [0, 0.3, 0.75, 1],
            center: const Alignment(-0.3, -0.4),
          ),
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: c + Offset(-r * 0.3, -r * 0.45),
            width: r * 0.7,
            height: r * 0.35,
          ),
          _fill(const Color(0x88FFFFFF)),
        );
        _text(
          canvas,
          'OK',
          c,
          r * 0.5,
          const Color(0xFFFFF4D6),
          family: family,
          shadows: textShadow,
        );
        break;
      case DeckStyle.titanio:
        canvas.drawCircle(
          c,
          r * 1.3,
          _glowFill(titanOrange.withAlpha(pressed ? 80 : 140), 10),
        );
        canvas.drawCircle(
          c,
          r * 1.14,
          _linear(Rect.fromCircle(center: c, radius: r * 1.14), const [
            Color(0xFF5A5C61),
            Color(0xFF0F1011),
          ]),
        );
        canvas.drawCircle(c, r, _glow(titanOrange.withAlpha(200), r * 0.16, 4));
        canvas.drawCircle(
          c,
          r,
          _stroke(pressed ? const Color(0xFFCC6A14) : titanOrange, r * 0.09),
        );
        final face = Rect.fromCircle(center: c, radius: r * 0.94);
        canvas.drawCircle(
          c,
          r * 0.94,
          _radial(
            face,
            pressed
                ? const [Color(0xFF3E3128), Color(0xFF1A1512)]
                : const [Color(0xFF5E4A3A), Color(0xFF221B16)],
            center: const Alignment(-0.3, -0.4),
          ),
        );
        for (var i = 4; i < 30; i += 2) {
          canvas.drawCircle(
            c,
            r * 0.94 * i / 30,
            _stroke(const Color(0x0CFFFFFF), 0.7),
          );
        }
        _text(
          canvas,
          'OK',
          c,
          r * 0.5,
          const Color(0xFFFFA24A),
          family: family,
          shadows: const [
            Shadow(color: Color(0xDDFF7A00), blurRadius: 8),
            Shadow(
              color: Color(0xAA000000),
              blurRadius: 2,
              offset: Offset(0, 1),
            ),
          ],
        );
        break;
      case DeckStyle.crema:
      case DeckStyle.classic:
        canvas.drawCircle(
          c + const Offset(0, 4),
          r,
          _glowFill(const Color(0x44000000), 6),
        );
        canvas.drawCircle(
          c,
          r,
          _linear(
            rect,
            pressed
                ? const [Color(0xFFF2E6CE), Color(0xFFE6D2AE)]
                : const [Color(0xFFFFF7E8), Color(0xFFF0DEBE)],
          ),
        );
        canvas.drawCircle(
          c,
          r * 0.93,
          _stroke(const Color(0xFFE8892E), r * 0.12),
        );
        canvas.drawCircle(c, r, _stroke(const Color(0xFFD9C9A8), 1));
        _text(
          canvas,
          'OK',
          c,
          r * 0.48,
          const Color(0xFFD2561C),
          family: family,
        );
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _OkPainter old) =>
      old.pressed != pressed || old.deck != deck || old.r != r;
}

// ---------------------------------------------------------------------------
// Botones con la forma de la skin
// ---------------------------------------------------------------------------

/// Forma del botón:
/// square = cuadrado con marco; round = redondo; plain = solo el ícono
/// (para usar adentro de una barra); plate = chapa cuadrada de cobre (LATÓN).
enum KeyForm { square, round, plain, plate }

class ThemedKey extends StatelessWidget {
  const ThemedKey({
    super.key,
    this.icon,
    this.label,
    this.child,
    required this.onPressed,
    this.onLongPress,
    this.repeat = false,
    this.form = KeyForm.square,
    this.size = 56,
    this.width,
    this.iconSize = 24,
    this.accent,
    this.face,
    this.foreground,
    this.led = false,
    this.copper = false,
    this.gear = false,
  });

  final IconData? icon;
  final String? label;
  final Widget? child;
  final VoidCallback onPressed;
  final VoidCallback? onLongPress;
  final bool repeat;
  final KeyForm form;
  final double size;
  final double? width;
  final double iconSize;

  /// Color del borde que brilla (NAVE y NEÓN).
  final Color? accent;

  /// Color de la cara del botón (CREMA, o la piedra roja en LATÓN).
  final Color? face;
  final Color? foreground;

  /// Lucecita naranja arriba a la derecha (LATÓN).
  final bool led;

  /// Cobre con remaches en vez de bronce (LATÓN).
  final bool copper;

  /// Engranaje alrededor (LATÓN).
  final bool gear;

  @override
  Widget build(BuildContext context) {
    final skin = SkinScope.of(context);
    final deck = skin.deck;
    final w = width ?? size;
    final a = accent ?? _defaultAccent(deck);
    final fg = foreground ?? _defaultFg(deck, a);
    return PressArea(
      repeat: repeat,
      onPressed: onPressed,
      onLongPress: onLongPress,
      builder: (pressed) => CustomPaint(
        painter: _KeyPainter(deck, form, a, face, pressed, led, copper, gear),
        child: SizedBox(
          width: w,
          height: size,
          child: Center(
            child: AnimatedScale(
              scale: pressed ? 0.92 : 1,
              duration: const Duration(milliseconds: 90),
              child: _content(fg, skin),
            ),
          ),
        ),
      ),
    );
  }

  Color _defaultAccent(DeckStyle deck) {
    switch (deck) {
      case DeckStyle.nave:
        return naveBlue;
      case DeckStyle.neon:
        return neonCyan;
      case DeckStyle.laton:
        return latonAmber;
      case DeckStyle.titanio:
        return titanOrange;
      case DeckStyle.crema:
      case DeckStyle.classic:
        return cremaOrange;
    }
  }

  Color _defaultFg(DeckStyle deck, Color a) {
    switch (deck) {
      case DeckStyle.nave:
      case DeckStyle.neon:
        return _mix(a, Colors.white, 0.25);
      case DeckStyle.laton:
        if (face != null) return const Color(0xFFFFE6D0);
        return copper || form == KeyForm.plate
            ? const Color(0xFFFFE6D0)
            : const Color(0xFF3A2810);
      case DeckStyle.titanio:
        return face != null ? const Color(0xFFFFE4DA) : titanText;
      case DeckStyle.crema:
      case DeckStyle.classic:
        final f = face ?? const Color(0xFFF4EFE4);
        return f.computeLuminance() > 0.45
            ? const Color(0xFF2E3338)
            : Colors.white;
    }
  }

  Widget _content(Color fg, Skin skin) {
    if (child != null) return child!;
    if (icon != null && label != null) {
      return FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: fg, size: iconSize - 4),
            const SizedBox(height: 2),
            Text(
              label!,
              style: TextStyle(
                color: fg,
                fontSize: 9,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.1,
                fontFamily: skin.fontFamily,
              ),
            ),
          ],
        ),
      );
    }
    if (icon != null) return Icon(icon, color: fg, size: iconSize);
    return Text(
      label ?? '',
      style: TextStyle(
        color: fg,
        fontSize: 12,
        fontWeight: FontWeight.w700,
        fontFamily: skin.fontFamily,
      ),
    );
  }
}

class _KeyPainter extends CustomPainter {
  _KeyPainter(
    this.deck,
    this.form,
    this.accent,
    this.face,
    this.pressed,
    this.led,
    this.copper,
    this.gear,
  );

  final DeckStyle deck;
  final KeyForm form;
  final Color accent;
  final Color? face;
  final bool pressed;
  final bool led;
  final bool copper;
  final bool gear;

  bool get _hot => accent != naveBlue && accent != naveSteel;

  @override
  void paint(Canvas canvas, Size size) {
    switch (deck) {
      case DeckStyle.nave:
        _nave(canvas, size);
        break;
      case DeckStyle.neon:
        _neon(canvas, size);
        break;
      case DeckStyle.laton:
        _laton(canvas, size);
        break;
      case DeckStyle.titanio:
        _titanio(canvas, size);
        break;
      case DeckStyle.crema:
      case DeckStyle.classic:
        _crema(canvas, size);
        break;
    }
  }

  void _nave(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final c = rect.center;
    if (form == KeyForm.round) {
      final r = size.shortestSide / 2;
      canvas.drawCircle(
        c,
        r * 0.86,
        _glow(accent.withAlpha(pressed ? 230 : 150), 5, 5),
      );
      canvas.drawCircle(
        c,
        r * 0.82,
        _radial(
          rect,
          pressed
              ? const [Color(0xFF3A424C), Color(0xFF1C2228)]
              : const [Color(0xFF2A3038), Color(0xFF12161A)],
        ),
      );
      canvas.drawCircle(c, r * 0.82, _stroke(accent, 2.2));
      for (var i = 0; i < 12; i++) {
        final a = i * 30 * pi / 180;
        final u = Offset(cos(a), sin(a));
        final card = i % 3 == 0;
        canvas.drawLine(
          c + u * (r * 0.92),
          c + u * (r * (card ? 1.1 : 1.0)),
          _stroke(accent.withAlpha(card ? 200 : 110), card ? 1.6 : 1),
        );
      }
      return;
    }
    final rad = size.width * 0.2;
    final outer = RRect.fromRectAndRadius(rect, Radius.circular(rad));
    if (_hot) {
      canvas.drawRRect(
        outer,
        _glowFill(accent.withAlpha(pressed ? 200 : 120), 10),
      );
    }
    canvas.drawRRect(
      outer,
      _linear(rect, const [
        Color(0xFF747A80),
        Color(0xFF3A3F45),
        Color(0xFF1C2024),
      ]),
    );
    canvas.drawRRect(outer, _stroke(const Color(0xFF101316), 1.2));
    // Muescas en el medio de cada lado.
    final notch = _fill(const Color(0xFF15181B));
    final nw = size.width * 0.3;
    canvas.drawRect(
      Rect.fromCenter(center: Offset(c.dx, 2), width: nw, height: 3),
      notch,
    );
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(c.dx, size.height - 2),
        width: nw,
        height: 3,
      ),
      notch,
    );
    canvas.drawRect(
      Rect.fromCenter(center: Offset(2, c.dy), width: 3, height: nw),
      notch,
    );
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(size.width - 2, c.dy),
        width: 3,
        height: nw,
      ),
      notch,
    );
    final innerRect = rect.deflate(size.width * 0.13);
    final inner = RRect.fromRectAndRadius(
      innerRect,
      Radius.circular(rad * 0.55),
    );
    final base = const Color(0xFF262B30);
    canvas.drawRRect(
      inner,
      _vertical(innerRect, [
        _mix(
          base,
          accent,
          _hot ? (pressed ? 0.55 : 0.35) : (pressed ? 0.25 : 0.08),
        ),
        _mix(const Color(0xFF15181B), accent, _hot ? 0.2 : 0.04),
      ]),
    );
    if (_hot) canvas.drawRRect(inner, _glow(accent.withAlpha(180), 3, 3));
    canvas.drawRRect(inner, _stroke(accent.withAlpha(210), 1.3));
  }

  Path _notched(Size size, double inset) {
    final w = size.width;
    final h = size.height;
    final cut = w * 0.2;
    final i = inset;
    return Path()
      ..moveTo(i, i)
      ..lineTo(w - cut, i)
      ..lineTo(w - i, cut)
      ..lineTo(w - i, h - i)
      ..lineTo(cut, h - i)
      ..lineTo(i, h - cut)
      ..close();
  }

  void _neon(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    switch (form) {
      case KeyForm.plain:
        if (pressed) canvas.drawCircle(c, r * 0.8, _fill(accent.withAlpha(70)));
        return;
      case KeyForm.round:
        canvas.drawCircle(
          c,
          r * 0.84,
          _fill(accent.withAlpha(pressed ? 80 : 26)),
        );
        canvas.drawCircle(c, r * 0.84, _glow(accent.withAlpha(170), 4, 4));
        canvas.drawCircle(c, r * 0.84, _stroke(accent, 2));
        final rect = Rect.fromCircle(center: c, radius: r * 1.0);
        for (var i = 0; i < 16; i++) {
          canvas.drawArc(
            rect,
            i * pi / 8 + 0.05,
            pi / 8 - 0.2,
            false,
            _stroke(accent.withAlpha(140), 1.4),
          );
        }
        return;
      case KeyForm.square:
      case KeyForm.plate:
        final p = _notched(size, 1);
        canvas.drawPath(p, _fill(accent.withAlpha(pressed ? 90 : 30)));
        canvas.drawPath(p, _glow(accent.withAlpha(180), 4, 4));
        canvas.drawPath(p, _stroke(accent, 1.8));
        canvas.drawPath(_notched(size, 5), _stroke(accent.withAlpha(90), 1));
        return;
    }
  }

  void _laton(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final c = rect.center;
    final r = size.shortestSide / 2;
    if (form == KeyForm.plain) {
      if (pressed) {
        canvas.drawCircle(c, r * 0.8, _fill(const Color(0x33000000)));
      }
      return;
    }
    final colors = face != null
        ? [
            _mix(face!, Colors.white, 0.35),
            face!,
            _mix(face!, Colors.black, 0.55),
          ]
        : copper || form == KeyForm.plate
        ? const [Color(0xFFDA9670), Color(0xFFA35A35), Color(0xFF5E3018)]
        : const [Color(0xFFF2D99B), Color(0xFFC39C58), Color(0xFF7A5A2A)];
    final shown = pressed
        ? colors.map((x) => _mix(x, Colors.black, 0.15)).toList()
        : colors;
    if (form == KeyForm.plate) {
      final rr = RRect.fromRectAndRadius(
        rect.deflate(1),
        const Radius.circular(7),
      );
      canvas.drawRRect(
        rr.shift(const Offset(2, 3)),
        _glowFill(const Color(0x99000000), 3),
      );
      canvas.drawRRect(rr, _linear(rect, shown));
      canvas.drawRRect(rr, _stroke(const Color(0xFF3E2210), 1.6));
      canvas.drawRRect(rr.deflate(4), _stroke(const Color(0x55FFE0C8), 1));
      for (final p in [
        const Offset(6, 6),
        Offset(size.width - 6, 6),
        Offset(6, size.height - 6),
        Offset(size.width - 6, size.height - 6),
      ]) {
        _screw(canvas, p, 2.6, color: const Color(0xFFE0A27E));
      }
      return;
    }
    if (gear) {
      final gp = _gear(c, r * 1.12, 12);
      canvas.drawPath(
        gp,
        _linear(rect.inflate(r * 0.2), const [
          Color(0xFFB8955A),
          Color(0xFF6E5228),
        ]),
      );
      canvas.drawPath(gp, _stroke(latonDark, 1));
    }
    canvas.drawCircle(
      c + const Offset(2, 3),
      r * 0.92,
      _glowFill(const Color(0x99000000), 3),
    );
    canvas.drawCircle(c, r * 0.92, _linear(rect, shown));
    canvas.drawCircle(c, r * 0.92, _stroke(const Color(0xFF3E2A12), 2));
    canvas.drawCircle(c, r * 0.74, _stroke(const Color(0x66FFF3CC), 1));
    if (face != null) {
      canvas.drawOval(
        Rect.fromCenter(
          center: c + Offset(-r * 0.25, -r * 0.4),
          width: r * 0.6,
          height: r * 0.3,
        ),
        _fill(const Color(0x77FFFFFF)),
      );
    }
    if (copper) {
      for (var i = 0; i < 10; i++) {
        final a = i * 36 * pi / 180;
        canvas.drawCircle(
          c + Offset(cos(a), sin(a)) * (r * 0.83),
          r * 0.045,
          _fill(const Color(0xFFE6B08E)),
        );
      }
    }
    if (led) {
      final p = Offset(size.width + 2, -2);
      canvas.drawCircle(p, 6, _glowFill(latonAmber, 4));
      canvas.drawCircle(p, 3, _fill(const Color(0xFFFFD08A)));
    }
  }

  void _crema(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final c = rect.center;
    if (form == KeyForm.square) {
      final f = face ?? const Color(0xFFF1E8D6);
      final outer = RRect.fromRectAndRadius(
        rect,
        Radius.circular(size.width * 0.26),
      );
      canvas.drawRRect(
        outer.shift(const Offset(0, 3)),
        _glowFill(const Color(0x33000000), 5),
      );
      canvas.drawRRect(
        outer,
        _linear(rect, const [Color(0xFFF1EBDF), Color(0xFFDCD4C3)]),
      );
      final ir = rect.deflate(size.width * 0.1);
      final inner = RRect.fromRectAndRadius(
        ir,
        Radius.circular(size.width * 0.18),
      );
      canvas.drawRRect(
        inner.shift(const Offset(0, 2)),
        _glowFill(const Color(0x40000000), 3),
      );
      canvas.drawRRect(
        inner,
        _vertical(ir, [
          _mix(f, Colors.white, pressed ? 0.02 : 0.18),
          _mix(f, Colors.black, pressed ? 0.15 : 0.04),
        ]),
      );
      canvas.drawRRect(inner, _stroke(_mix(f, Colors.black, 0.25), 1));
      return;
    }
    final r = size.shortestSide / 2;
    if (form == KeyForm.plain) {
      if (pressed) {
        canvas.drawCircle(c, r * 0.8, _fill(const Color(0x22000000)));
      }
      return;
    }
    final f = face;
    canvas.drawCircle(
      c + const Offset(0, 3),
      r * 0.92,
      _glowFill(const Color(0x44000000), 5),
    );
    canvas.drawCircle(
      c,
      r * 0.92,
      _linear(
        rect,
        f != null
            ? [
                _mix(f, Colors.white, pressed ? 0 : 0.18),
                _mix(f, Colors.black, 0.08),
              ]
            : pressed
            ? const [Color(0xFFEDE6D8), Color(0xFFDAD2C2)]
            : const [Color(0xFFFDFBF6), Color(0xFFE4DDCE)],
      ),
    );
    canvas.drawCircle(c, r * 0.92, _stroke(const Color(0xFFCFC6B4), 1.2));
    canvas.drawCircle(c, r * 0.8, _stroke(const Color(0x14000000), 1));
  }

  void _titanio(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final c = rect.center;
    if (form == KeyForm.plain) {
      if (pressed) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect.deflate(3), const Radius.circular(8)),
          _fill(const Color(0x33000000)),
        );
      }
      return;
    }
    if (form == KeyForm.square || form == KeyForm.plate) {
      final outer = RRect.fromRectAndRadius(
        rect,
        Radius.circular(size.shortestSide * 0.18),
      );
      canvas.drawRRect(
        outer.shift(const Offset(0, 3)),
        _glowFill(const Color(0x99000000), 5),
      );
      canvas.drawRRect(
        outer,
        _linear(rect, const [Color(0xFF606268), Color(0xFF121315)]),
      );
      final ir = rect.deflate(size.shortestSide * 0.08);
      final inner = RRect.fromRectAndRadius(
        ir,
        Radius.circular(size.shortestSide * 0.12),
      );
      _brushRect(canvas, inner, dark: pressed);
      canvas.drawRRect(inner, _stroke(const Color(0xFF111214), 1.2));
      canvas.drawLine(
        Offset(ir.left + 6, ir.top + 1.5),
        Offset(ir.right - 6, ir.top + 1.5),
        _stroke(const Color(0x40FFFFFF), 1),
      );
      return;
    }
    final r = size.shortestSide / 2;
    canvas.drawCircle(
      c + const Offset(0, 4),
      r * 0.95,
      _glowFill(const Color(0xAA000000), 5),
    );
    canvas.drawCircle(
      c,
      r * 0.95,
      _linear(rect, const [Color(0xFF6A6C72), Color(0xFF121315)]),
    );
    final f = face;
    if (f != null) {
      canvas.drawCircle(c, r * 0.84, _glow(f.withAlpha(170), r * 0.1, 4));
      canvas.drawCircle(
        c,
        r * 0.82,
        _radial(Rect.fromCircle(center: c, radius: r * 0.82), [
          _mix(f, Colors.white, pressed ? 0.02 : 0.22),
          _mix(f, Colors.black, pressed ? 0.55 : 0.4),
        ], center: const Alignment(-0.3, -0.4)),
      );
      canvas.drawCircle(c, r * 0.82, _stroke(_mix(f, Colors.white, 0.3), 1.4));
    } else {
      _brushDisc(canvas, c, r * 0.8, dark: pressed);
      canvas.drawCircle(c, r * 0.8, _stroke(const Color(0xFF16171A), 1.2));
    }
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r * 0.7),
      pi * 1.1,
      pi * 0.8,
      false,
      _stroke(const Color(0x26FFFFFF), 1.6),
    );
    // Lucecita de arriba: naranja si está prendida, gris si no.
    if (f == null && size.shortestSide >= 54) {
      final dot = c + Offset(0, -r * 0.78);
      if (led) {
        canvas.drawCircle(
          dot,
          r * 0.15,
          _glowFill(titanOrange.withAlpha(200), 4),
        );
        canvas.drawCircle(dot, r * 0.075, _fill(const Color(0xFFFFB066)));
      } else {
        canvas.drawCircle(dot, r * 0.075, _fill(const Color(0xFF222326)));
        canvas.drawCircle(
          dot,
          r * 0.075,
          _stroke(const Color(0x50FFFFFF), 0.8),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _KeyPainter old) =>
      old.pressed != pressed ||
      old.deck != deck ||
      old.accent != accent ||
      old.face != face ||
      old.form != form;
}

// ---------------------------------------------------------------------------
// Volumen (barra vertical con escala)
// ---------------------------------------------------------------------------

class ThemedVolume extends StatelessWidget {
  const ThemedVolume({
    super.key,
    required this.onUp,
    required this.onDown,
    this.height = 168,
  });

  final VoidCallback onUp;
  final VoidCallback onDown;
  final double height;

  static const width = 100.0;

  @override
  Widget build(BuildContext context) {
    final skin = SkinScope.of(context);
    final deck = skin.deck;
    final form = switch (deck) {
      DeckStyle.nave => KeyForm.square,
      DeckStyle.neon => KeyForm.plain,
      DeckStyle.titanio => KeyForm.plain,
      _ => KeyForm.round,
    };
    final keySize = deck == DeckStyle.laton ? 42.0 : 44.0;
    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: CustomPaint(painter: _VolPainter(deck, skin.fontFamily)),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ThemedKey(
                icon: Icons.add,
                form: form,
                size: keySize,
                iconSize: 24,
                repeat: true,
                onPressed: onUp,
              ),
              SizedBox(height: height * 0.07),
              MediaQuery.withNoTextScaling(
                child: Text(
                  deck == DeckStyle.laton ? '' : 'VOL',
                  style: TextStyle(
                    color: skin.buttonText,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    fontFamily: skin.fontFamily,
                  ),
                ),
              ),
              SizedBox(height: height * 0.07),
              ThemedKey(
                icon: Icons.remove,
                form: form,
                size: keySize,
                iconSize: 24,
                repeat: true,
                onPressed: onDown,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _VolPainter extends CustomPainter {
  _VolPainter(this.deck, this.family);

  final DeckStyle deck;
  final String? family;

  @override
  bool hitTest(Offset position) => false;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h / 2;
    switch (deck) {
      case DeckStyle.nave:
        final body = Rect.fromCenter(
          center: Offset(cx, cy),
          width: 60,
          height: h - 8,
        );
        final rr = RRect.fromRectAndRadius(body, const Radius.circular(14));
        canvas.drawRRect(
          rr.shift(const Offset(0, 4)),
          _glowFill(const Color(0x88000000), 5),
        );
        canvas.drawRRect(
          rr,
          _linear(body, const [
            Color(0xFF6A7076),
            Color(0xFF33383E),
            Color(0xFF1A1E22),
          ]),
        );
        canvas.drawRRect(rr, _stroke(const Color(0xFF8A9096), 1.2));
        canvas.drawRRect(rr.deflate(5), _fill(const Color(0xFF181C20)));
        for (final y in [3.0, h - 3]) {
          final cap = Rect.fromCenter(
            center: Offset(cx, y),
            width: 70,
            height: 9,
          );
          canvas.drawRRect(
            RRect.fromRectAndRadius(cap, const Radius.circular(3)),
            _vertical(cap, const [Color(0xFF9AA0A6), Color(0xFF4A5056)]),
          );
        }
        // Perilla a la izquierda.
        final knob = Rect.fromLTWH(6, cy - 16, 12, 32);
        canvas.drawRRect(
          RRect.fromRectAndRadius(knob, const Radius.circular(4)),
          _linear(knob, const [Color(0xFF9AA0A6), Color(0xFF3A3F45)]),
        );
        // Marcas alrededor de VOL.
        for (final dy in [-15.0, -11.0, 11.0, 15.0]) {
          canvas.drawLine(
            Offset(cx - 16, cy + dy),
            Offset(cx + 16, cy + dy),
            _stroke(naveBlue.withAlpha(120), 1.4),
          );
        }
        // Medidor a la derecha.
        _bars(canvas, Rect.fromLTWH(w - 16, 24, 9, h - 48), 12, 7, naveBlue);
        break;
      case DeckStyle.laton:
        final rail = Rect.fromCenter(
          center: Offset(cx - 4, cy),
          width: 50,
          height: h - 20,
        );
        final rr = RRect.fromRectAndRadius(rail, const Radius.circular(10));
        canvas.drawRRect(
          rr.shift(const Offset(2, 3)),
          _glowFill(const Color(0x99000000), 4),
        );
        for (final y in [8.0, h - 8]) {
          final cap = Rect.fromCenter(
            center: Offset(cx - 4, y),
            width: 64,
            height: 18,
          );
          canvas.drawOval(
            cap,
            _linear(cap, const [Color(0xFFE8CB8A), Color(0xFF8A6A38)]),
          );
          canvas.drawOval(cap, _stroke(latonDark, 1.2));
          _screw(canvas, Offset(cx - 26, y), 3);
          _screw(canvas, Offset(cx + 18, y), 3);
        }
        canvas.drawRRect(
          rr,
          _linear(rail, const [
            Color(0xFFEAD08F),
            Color(0xFFB8955A),
            Color(0xFF7A5A2A),
          ]),
        );
        canvas.drawRRect(rr, _stroke(latonDark, 1.4));
        // Ranura y manija del medio.
        final slot = Rect.fromCenter(
          center: Offset(cx - 4, cy),
          width: 8,
          height: h - 70,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(slot, const Radius.circular(4)),
          _fill(const Color(0xFF2E2012)),
        );
        final handle = Rect.fromCenter(
          center: Offset(cx - 4, cy),
          width: 46,
          height: 11,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(handle, const Radius.circular(5)),
          _vertical(handle, const [Color(0xFFF2D99B), Color(0xFF8A6A38)]),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(handle, const Radius.circular(5)),
          _stroke(latonDark, 1),
        );
        // Escala a la izquierda.
        for (var i = 0; i <= 14; i++) {
          final y = 32 + i * (h - 64) / 14;
          final long = i % 7 == 0;
          canvas.drawLine(
            Offset(long ? 2 : 6, y),
            const Offset(12, 0) + Offset(0, y),
            _stroke(const Color(0xFFD9C08A), long ? 1.6 : 1),
          );
        }
        _text(
          canvas,
          '+',
          const Offset(6, 22),
          11,
          const Color(0xFFE6CFA0),
          family: family,
        );
        _text(
          canvas,
          '−',
          Offset(6, h - 22),
          11,
          const Color(0xFFE6CFA0),
          family: family,
        );
        // Reloj a la derecha.
        final gauge = Rect.fromLTWH(w - 22, cy - 22, 20, 44);
        canvas.drawRRect(
          RRect.fromRectAndRadius(gauge, const Radius.circular(4)),
          _fill(const Color(0xFFEFE5C9)),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(gauge, const Radius.circular(4)),
          _stroke(const Color(0xFF8A6A38), 2),
        );
        final gc = Offset(gauge.left + 2, cy);
        for (var i = -3; i <= 3; i++) {
          final a = i * 0.32;
          final u = Offset(cos(a), sin(a));
          canvas.drawLine(
            gc + u * 13,
            gc + u * 16,
            _stroke(const Color(0xFF3A2810), 0.9),
          );
        }
        canvas.drawLine(
          gc,
          gc + Offset(cos(-0.5), sin(-0.5)) * 15,
          _stroke(const Color(0xFFC0281C), 1.4),
        );
        break;
      case DeckStyle.titanio:
        final frame = Rect.fromCenter(
          center: Offset(cx, cy),
          width: 70,
          height: h - 4,
        );
        final fr = RRect.fromRectAndRadius(frame, const Radius.circular(16));
        canvas.drawRRect(fr, _fill(const Color(0xFF18191C)));
        canvas.drawRRect(fr, _stroke(const Color(0x30FFFFFF), 1));
        final body = Rect.fromCenter(
          center: Offset(cx, cy),
          width: 56,
          height: h - 18,
        );
        final br = RRect.fromRectAndRadius(body, const Radius.circular(12));
        canvas.drawRRect(
          br.shift(const Offset(0, 3)),
          _glowFill(const Color(0x99000000), 4),
        );
        _brushRect(canvas, br);
        canvas.drawRRect(br, _stroke(const Color(0xFF0F1012), 1.2));
        canvas.drawLine(
          Offset(body.left + 10, body.top + 1.5),
          Offset(body.right - 10, body.top + 1.5),
          _stroke(const Color(0x40FFFFFF), 1),
        );
        // Estrías arriba y abajo del VOL.
        for (final sign in [-1.0, 1.0]) {
          for (var i = 0; i < 4; i++) {
            final y = cy + sign * (13 + i * 3.6);
            canvas.drawLine(
              Offset(body.left + 9, y),
              Offset(body.right - 9, y),
              _stroke(const Color(0xFF151618), 1.4),
            );
            canvas.drawLine(
              Offset(body.left + 9, y + 1.2),
              Offset(body.right - 9, y + 1.2),
              _stroke(const Color(0x22FFFFFF), 0.8),
            );
          }
        }
        // Muescas del balancín.
        for (final x in [body.left, body.right]) {
          canvas.drawLine(
            Offset(x - 5, cy),
            Offset(x + 5, cy),
            _stroke(const Color(0xFF0F1012), 2.4),
          );
        }
        break;
      case DeckStyle.crema:
      case DeckStyle.classic:
        final body = Rect.fromCenter(
          center: Offset(cx + 6, cy),
          width: 60,
          height: h - 6,
        );
        final rr = RRect.fromRectAndRadius(body, const Radius.circular(30));
        canvas.drawRRect(
          rr,
          _vertical(body, const [Color(0xFFDCD4C3), Color(0xFFE8E1D3)]),
        );
        canvas.drawRRect(rr, _stroke(const Color(0xFFCFC6B4), 1.2));
        for (var i = 0; i <= 12; i++) {
          final y = 30 + i * (h - 60) / 12;
          final dark = i % 4 == 0;
          canvas.drawLine(
            Offset(dark ? 4 : 7, y),
            Offset(18, y),
            _stroke(
              dark ? const Color(0xFF6E6A60) : const Color(0xFFA9A396),
              dark ? 2 : 1.4,
            ),
          );
        }
        break;
      case DeckStyle.neon:
        final body = Rect.fromCenter(
          center: Offset(cx, cy),
          width: 56,
          height: h - 6,
        );
        final rr = RRect.fromRectAndRadius(body, const Radius.circular(28));
        canvas.drawRRect(rr, _fill(const Color(0x1A15B8E0)));
        canvas.drawRRect(rr, _glow(neonCyan.withAlpha(170), 4, 4));
        canvas.drawRRect(rr, _stroke(neonCyan, 1.8));
        canvas.drawRRect(rr.deflate(5), _stroke(neonCyan.withAlpha(80), 1));
        _bars(canvas, Rect.fromLTWH(2, 30, 10, h - 60), 11, 7, neonCyan);
        _bars(canvas, Rect.fromLTWH(w - 12, 30, 10, h - 60), 11, 6, neonViolet);
        for (final x in [7.0, w - 7]) {
          final col = x < cx ? neonCyan : neonViolet;
          _text(canvas, '+', Offset(x, 20), 11, col, family: family);
          _text(canvas, '−', Offset(x, h - 20), 11, col, family: family);
        }
        break;
    }
  }

  /// Rayitas de nivel: las de abajo prendidas.
  void _bars(Canvas canvas, Rect r, int n, int lit, Color color) {
    final step = r.height / n;
    for (var i = 0; i < n; i++) {
      final on = i >= n - lit;
      final bar = Rect.fromLTWH(
        r.left,
        r.top + i * step + 1,
        r.width,
        step - 2.4,
      );
      if (on) canvas.drawRect(bar, _glowFill(color.withAlpha(140), 3));
      canvas.drawRect(bar, _fill(on ? color : color.withAlpha(40)));
    }
  }

  @override
  bool shouldRepaint(covariant _VolPainter old) => old.deck != deck;
}

// ---------------------------------------------------------------------------
// Grupo TV: FUENTE y MENÚ
// ---------------------------------------------------------------------------

class ThemedTvGroup extends StatelessWidget {
  const ThemedTvGroup({
    super.key,
    required this.onSource,
    required this.onMenu,
    this.height = 168,
  });

  final VoidCallback onSource;
  final VoidCallback onMenu;
  final double height;

  static const width = 86.0;

  @override
  Widget build(BuildContext context) {
    final skin = SkinScope.of(context);
    final deck = skin.deck;
    late KeyForm form;
    var size = 54.0;
    double? keyWidth;
    Color? accent;
    switch (deck) {
      case DeckStyle.nave:
        form = KeyForm.round;
        accent = naveSteel;
        break;
      case DeckStyle.laton:
        form = KeyForm.plate;
        size = 56;
        keyWidth = 62;
        break;
      case DeckStyle.neon:
        form = KeyForm.plain;
        size = 50;
        keyWidth = 64;
        break;
      case DeckStyle.titanio:
        form = KeyForm.square;
        size = 54;
        keyWidth = 60;
        break;
      case DeckStyle.crema:
      case DeckStyle.classic:
        form = KeyForm.round;
        size = 52;
        break;
    }
    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(child: CustomPaint(painter: _TvPainter(deck))),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ThemedKey(
                icon: Icons.input,
                label: 'FUENTE',
                form: form,
                size: size,
                width: keyWidth,
                accent: accent,
                onPressed: onSource,
              ),
              SizedBox(height: height * 0.06),
              MediaQuery.withNoTextScaling(
                child: Text(
                  'TV',
                  style: TextStyle(
                    color: deck == DeckStyle.laton
                        ? skin.label
                        : skin.buttonText,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    fontFamily: skin.fontFamily,
                  ),
                ),
              ),
              SizedBox(height: height * 0.06),
              ThemedKey(
                icon: Icons.menu,
                label: 'MENÚ',
                form: form,
                size: size,
                width: keyWidth,
                accent: accent,
                onPressed: onMenu,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TvPainter extends CustomPainter {
  _TvPainter(this.deck);

  final DeckStyle deck;

  @override
  bool hitTest(Offset position) => false;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h / 2;
    switch (deck) {
      case DeckStyle.nave:
        final body = Rect.fromCenter(
          center: Offset(cx, cy),
          width: 76,
          height: h - 2,
        );
        final rr = RRect.fromRectAndRadius(body, const Radius.circular(38));
        canvas.drawRRect(
          rr.shift(const Offset(0, 4)),
          _glowFill(const Color(0x88000000), 5),
        );
        canvas.drawRRect(
          rr,
          _linear(body, const [
            Color(0xFF4A5056),
            Color(0xFF262A2F),
            Color(0xFF15181B),
          ]),
        );
        canvas.drawRRect(rr, _stroke(const Color(0xFF7A8086), 1.4));
        canvas.drawRRect(rr.deflate(4), _stroke(const Color(0xFF101316), 1));
        for (final x in [cx - 26, cx + 22]) {
          for (var i = 0; i < 3; i++) {
            canvas.drawLine(
              Offset(x + i * 2.0, cy - 7),
              Offset(x + i * 2.0, cy + 7),
              _stroke(const Color(0xFF8A9096), 1),
            );
          }
        }
        break;
      case DeckStyle.laton:
        // Caños de cobre que unen las dos chapas.
        final top = cy - 50;
        final bottom = cy + 50;
        for (final x in [4.0, w - 4]) {
          final pipe = Path()
            ..moveTo(x < cx ? 14 : w - 14, top)
            ..lineTo(x, top)
            ..lineTo(x, bottom)
            ..lineTo(x < cx ? 14 : w - 14, bottom);
          canvas.drawPath(pipe, _stroke(const Color(0xFF3E2210), 9));
          canvas.drawPath(pipe, _stroke(const Color(0xFFB06A44), 6.5));
          canvas.drawPath(pipe, _stroke(const Color(0x66FFD2B4), 1.6));
          for (final y in [top, cy, bottom]) {
            final ring = Rect.fromCenter(
              center: Offset(x, y),
              width: 12,
              height: 6,
            );
            canvas.drawRRect(
              RRect.fromRectAndRadius(ring, const Radius.circular(2)),
              _fill(const Color(0xFFC9845E)),
            );
            canvas.drawRRect(
              RRect.fromRectAndRadius(ring, const Radius.circular(2)),
              _stroke(const Color(0xFF3E2210), 1),
            );
          }
        }
        break;
      case DeckStyle.titanio:
        final fr = RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(cx, cy), width: w - 2, height: h - 2),
          const Radius.circular(16),
        );
        canvas.drawRRect(fr, _fill(const Color(0xFF18191C)));
        canvas.drawRRect(fr, _stroke(const Color(0x30FFFFFF), 1));
        canvas.drawRRect(fr.deflate(3), _stroke(const Color(0x66000000), 2));
        break;
      case DeckStyle.crema:
      case DeckStyle.classic:
        final box = Rect.fromCenter(
          center: Offset(cx, cy),
          width: 80,
          height: h - 2,
        );
        final line = _stroke(const Color(0xFFC6BDAA), 1.4);
        canvas.drawRRect(
          RRect.fromRectAndRadius(box, const Radius.circular(12)),
          line,
        );
        canvas.drawLine(Offset(box.left, cy), Offset(cx - 14, cy), line);
        canvas.drawLine(Offset(cx + 14, cy), Offset(box.right, cy), line);
        break;
      case DeckStyle.neon:
        final l = 6.0;
        final r = w - 4;
        final p = Path()
          ..moveTo(l, 1)
          ..lineTo(r - 14, 1)
          ..lineTo(r, 15)
          ..lineTo(r, h - 1)
          ..lineTo(l + 14, h - 1)
          ..lineTo(l, h - 15)
          ..close();
        canvas.drawPath(p, _fill(const Color(0x2215B8E0)));
        canvas.save();
        canvas.clipPath(p);
        for (var x = l; x < r; x += 10) {
          canvas.drawLine(
            Offset(x, 0),
            Offset(x, h),
            _stroke(const Color(0x1A3FE0FF), 1),
          );
        }
        for (var y = 0.0; y < h; y += 10) {
          canvas.drawLine(
            Offset(l, y),
            Offset(r, y),
            _stroke(const Color(0x1A3FE0FF), 1),
          );
        }
        canvas.restore();
        canvas.drawPath(p, _glow(neonCyan.withAlpha(170), 4, 4));
        canvas.drawPath(p, _stroke(neonCyan, 1.6));
        for (final y in [cy - 16, cy + 16]) {
          canvas.drawLine(
            Offset(l + 10, y),
            Offset(r - 10, y),
            _stroke(neonCyan.withAlpha(110), 1),
          );
        }
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _TvPainter old) => old.deck != deck;
}

// ---------------------------------------------------------------------------
// Marco para Netflix y YouTube
// ---------------------------------------------------------------------------

class ThemedAppFrame extends StatelessWidget {
  const ThemedAppFrame({super.key, required this.child, required this.accent});

  final Widget child;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final deck = SkinScope.of(context).deck;
    return CustomPaint(
      painter: _AppFramePainter(deck, accent),
      child: Padding(padding: const EdgeInsets.all(6), child: child),
    );
  }
}

class _AppFramePainter extends CustomPainter {
  _AppFramePainter(this.deck, this.accent);

  final DeckStyle deck;
  final Color accent;

  @override
  bool hitTest(Offset position) => false;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    switch (deck) {
      case DeckStyle.nave:
        final rr = RRect.fromRectAndRadius(rect, const Radius.circular(9));
        canvas.drawRRect(rr, _glowFill(accent.withAlpha(90), 8));
        canvas.drawRRect(
          rr,
          _linear(rect, const [
            Color(0xFF7A8086),
            Color(0xFF3A3F45),
            Color(0xFF1C2024),
          ]),
        );
        canvas.drawRRect(rr, _stroke(const Color(0xFF101316), 1.2));
        break;
      case DeckStyle.laton:
        for (final x in [-5.0, size.width + 5]) {
          final lug = Offset(x, size.height / 2);
          canvas.drawCircle(
            lug,
            8,
            _linear(Rect.fromCircle(center: lug, radius: 8), const [
              Color(0xFFE8CB8A),
              Color(0xFF7A5A2A),
            ]),
          );
          canvas.drawCircle(lug, 8, _stroke(latonDark, 1.2));
          _screw(canvas, lug, 3);
        }
        final rr = RRect.fromRectAndRadius(rect, const Radius.circular(10));
        canvas.drawRRect(
          rr.shift(const Offset(2, 3)),
          _glowFill(const Color(0x99000000), 3),
        );
        canvas.drawRRect(
          rr,
          _linear(rect, const [
            Color(0xFFEAD08F),
            Color(0xFFB8955A),
            Color(0xFF7A5A2A),
          ]),
        );
        canvas.drawRRect(rr, _stroke(latonDark, 1.4));
        break;
      case DeckStyle.titanio:
        final rr = RRect.fromRectAndRadius(rect, const Radius.circular(10));
        canvas.drawRRect(rr, _glowFill(accent.withAlpha(60), 6));
        canvas.drawRRect(
          rr,
          _linear(rect, const [Color(0xFF4A4C51), Color(0xFF151618)]),
        );
        canvas.drawRRect(rr, _stroke(const Color(0xFF0E0F11), 1.2));
        break;
      case DeckStyle.crema:
      case DeckStyle.classic:
        final rr = RRect.fromRectAndRadius(rect, const Radius.circular(24));
        canvas.drawRRect(
          rr.shift(const Offset(0, 3)),
          _glowFill(const Color(0x22000000), 4),
        );
        canvas.drawRRect(rr, _fill(const Color(0xFFE6DFD1)));
        canvas.drawRRect(rr, _stroke(const Color(0xFFD0C7B4), 1));
        break;
      case DeckStyle.neon:
        final w = size.width;
        final h = size.height;
        const cut = 10.0;
        final p = Path()
          ..moveTo(cut, 0)
          ..lineTo(w - cut, 0)
          ..lineTo(w, cut)
          ..lineTo(w, h - cut)
          ..lineTo(w - cut, h)
          ..lineTo(cut, h)
          ..lineTo(0, h - cut)
          ..lineTo(0, cut)
          ..close();
        canvas.drawPath(p, _fill(const Color(0xCC0B1424)));
        canvas.drawPath(p, _glow(accent.withAlpha(180), 4, 4));
        canvas.drawPath(p, _stroke(accent, 1.6));
        for (final x in [-14.0, w + 2]) {
          canvas.drawLine(
            Offset(x, h / 2),
            Offset(x + 12, h / 2),
            _stroke(accent.withAlpha(150), 1.2),
          );
          canvas.drawCircle(
            Offset(x < 0 ? x : x + 12, h / 2),
            2,
            _fill(accent),
          );
        }
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _AppFramePainter old) =>
      old.deck != deck || old.accent != accent;
}
