// remote_button.dart
// Un botón del control. Toma los colores de la skin activa.
// Si repeat es true, al dejarlo apretado repite la tecla (volumen, flechas).
//
// Desarrollado by Edujgl (Tumba)

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../skins.dart';

/// Qué colores usa el botón.
enum ButtonRole { normal, ok, power, highlight }

/// Forma del botón.
enum ButtonShape { circle, pill, rounded }

class RemoteButton extends StatefulWidget {
  const RemoteButton({
    super.key,
    this.icon,
    this.label,
    this.child,
    required this.onPressed,
    this.onLongPress,
    this.repeat = false,
    this.role = ButtonRole.normal,
    this.shape = ButtonShape.circle,
    this.width = 54,
    this.height = 54,
    this.background,
    this.foreground,
    this.iconSize = 24,
  });

  final IconData? icon;
  final String? label;

  /// Contenido propio (por ejemplo los botones de Netflix y YouTube).
  final Widget? child;
  final VoidCallback onPressed;
  final VoidCallback? onLongPress;
  final bool repeat;
  final ButtonRole role;
  final ButtonShape shape;
  final double width;
  final double height;

  /// Colores fijos que no dependen de la skin (colores de marca).
  final Color? background;
  final Color? foreground;
  final double iconSize;

  @override
  State<RemoteButton> createState() => _RemoteButtonState();
}

class _RemoteButtonState extends State<RemoteButton> {
  bool _pressed = false;
  Timer? _delay;
  Timer? _repeatTimer;

  void _fire() {
    HapticFeedback.lightImpact();
    widget.onPressed();
  }

  // Botones que repiten: arrancan al apoyar el dedo y paran al soltar.
  void _startRepeat() {
    setState(() => _pressed = true);
    _fire();
    _delay = Timer(const Duration(milliseconds: 450), () {
      _repeatTimer = Timer.periodic(
        const Duration(milliseconds: 140),
        (_) => widget.onPressed(),
      );
    });
  }

  void _up() {
    _delay?.cancel();
    _repeatTimer?.cancel();
    if (mounted) setState(() => _pressed = false);
  }

  @override
  void dispose() {
    _delay?.cancel();
    _repeatTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final skin = SkinScope.of(context);

    Color bg;
    Color fg;
    Color border = skin.buttonBorder;
    var glow = false;
    switch (widget.role) {
      case ButtonRole.ok:
        bg = skin.ok;
        fg = skin.okText;
        border = skin.okBorder;
        glow = true;
        break;
      case ButtonRole.power:
        bg = skin.power;
        fg = skin.powerIcon;
        glow = true;
        break;
      case ButtonRole.highlight:
        bg = skin.highlight;
        fg = skin.highlightText;
        glow = true;
        break;
      case ButtonRole.normal:
        bg = skin.button;
        fg = skin.buttonText;
        break;
    }
    if (widget.background != null) {
      bg = widget.background!;
      border = Colors.transparent;
      glow = false;
    }
    if (widget.foreground != null) fg = widget.foreground!;

    // Al apretar: en vidrio se ilumina, en las claras se oscurece un poco.
    if (_pressed) {
      bg = skin.light && widget.background == null
          ? Color.lerp(bg, Colors.black, 0.08)!
          : Color.alphaBlend(const Color(0x33FFFFFF), bg);
    }

    BorderRadius radius;
    switch (widget.shape) {
      case ButtonShape.circle:
      case ButtonShape.pill:
        radius = BorderRadius.circular(widget.height / 2);
        break;
      case ButtonShape.rounded:
        radius = BorderRadius.circular(14);
        break;
    }

    final shadows = <BoxShadow>[];
    if (skin.relief && widget.background == null) {
      final d = _pressed ? 1.5 : 4.0;
      shadows.add(
        BoxShadow(
          color: skin.reliefLight,
          offset: Offset(-d, -d),
          blurRadius: d * 2,
        ),
      );
      shadows.add(
        BoxShadow(
          color: skin.reliefDark,
          offset: Offset(d, d),
          blurRadius: d * 2.5,
        ),
      );
    } else if (widget.background != null) {
      shadows.add(
        const BoxShadow(
          color: Color(0x40000000),
          offset: Offset(0, 3),
          blurRadius: 8,
        ),
      );
    }
    if (glow && skin.glow != Colors.transparent) {
      shadows.add(
        BoxShadow(
          color: skin.glow,
          blurRadius: _pressed ? 22 : 14,
          spreadRadius: 1,
        ),
      );
    }

    final textStyle = TextStyle(
      color: fg,
      fontSize: 12,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.2,
      fontFamily: skin.fontFamily,
    );

    Widget content;
    if (widget.child != null) {
      content = widget.child!;
    } else if (widget.icon != null && widget.label != null) {
      // FittedBox: si no entra, achica el ícono y el texto en vez de cortarlos.
      content = FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(widget.icon, color: fg, size: widget.iconSize - 4),
            const SizedBox(height: 2),
            Text(widget.label!, style: textStyle.copyWith(fontSize: 9)),
          ],
        ),
      );
    } else if (widget.icon != null) {
      content = Icon(widget.icon, color: fg, size: widget.iconSize);
    } else {
      content = Text(widget.label ?? '', style: textStyle);
    }

    // Los textos de los botones van como impresos en el control: no crecen
    // aunque el celular tenga la letra grande, así nunca se salen del botón.
    content = MediaQuery.withNoTextScaling(child: content);

    final body = AnimatedContainer(
      duration: const Duration(milliseconds: 90),
      width: widget.width,
      height: widget.height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        // Brillo 3D: más claro arriba a la izquierda, más oscuro abajo.
        gradient: skin.gloss && widget.background == null
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color.lerp(bg, Colors.white, _pressed ? 0.06 : 0.22)!,
                  bg,
                  Color.lerp(bg, Colors.black, _pressed ? 0.2 : 0.45)!,
                ],
                stops: const [0, 0.45, 1],
              )
            : null,
        borderRadius: radius,
        border:
            border == Colors.transparent || border == const Color(0x00000000)
            ? null
            : Border.all(color: border, width: 1.2),
        boxShadow: shadows,
      ),
      child: AnimatedScale(
        scale: _pressed ? 0.94 : 1,
        duration: const Duration(milliseconds: 90),
        child: content,
      ),
    );

    if (widget.repeat) {
      return Listener(
        onPointerDown: (_) => _startRepeat(),
        onPointerUp: (_) => _up(),
        onPointerCancel: (_) => _up(),
        child: body,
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
      child: body,
    );
  }
}
