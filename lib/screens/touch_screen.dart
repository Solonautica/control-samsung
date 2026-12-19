// touch_screen.dart
// Segunda página: el touchpad. Está al lado del control: deslizá hacia el
// costado (fuera del touchpad) o tocá TOUCHPAD en la barra de abajo.
//
// Touchpad: deslizar el dedo manda flechas (mientras arrastrás, sigue
// mandando), tocar es OK y mantener apretado es Volver. Anda en todo el TV.
// Adentro del touchpad los deslizamientos son solo flechas: no cambian de
// página.
//
// Touchpad reducido: pellizcá (juntando dos dedos), igual que en el
// control, y quedan solo el touchpad, Volver y el volumen. Separando los
// dedos vuelve el touchpad completo. Se achican y se agrandan juntos: el
// control y el touchpad quedan siempre del mismo modo.
//
// Arriba hay un botón que abre YouTube en el TV. Para buscar, entrás a la
// lupa de YouTube con el touchpad y elegís las letras en el teclado del TV:
// YouTube del TV no deja que otra app escriba en su buscador.
//
// Desarrollado by Edujgl (Tumba)

import 'dart:async';
import 'dart:ui' show ImageFilter;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../samsung_tv.dart';
import '../skins.dart';
import '../widgets/remote_button.dart';
import '../widgets/skin_texture.dart';
import 'remote_screen.dart' show youtubeIds;

class TouchPadPage extends StatefulWidget {
  const TouchPadPage({
    super.key,
    required this.tv,
    required this.skin,
    required this.mini,
    required this.onMini,
  });

  final SamsungTv tv;
  final Skin skin;

  /// true = touchpad reducido (touchpad, Volver y volumen).
  final bool mini;

  /// Para achicar (true) o agrandar (false) con los botones.
  final ValueChanged<bool> onMini;

  @override
  State<TouchPadPage> createState() => _TouchPadPageState();
}

class _TouchPadPageState extends State<TouchPadPage> {
  SamsungTv get tv => widget.tv;
  Skin get skin => widget.skin;

  // Flechas: cuánto hay que deslizar (en píxeles) para mandar una flecha.
  static const _step = 42.0;

  // Cuánto se puede mover el dedo y que igual cuente como toque.
  static const _tapSlop = 12.0;

  // Cuánto hay que mantener apretado para que sea Volver.
  static const _holdTime = Duration(milliseconds: 550);

  // Dedos apoyados en el touchpad y el que se está siguiendo.
  final Set<int> _onPad = {};
  int? _padPointer;
  Offset _drag = Offset.zero;
  bool _moved = false;
  bool _held = false;
  // Con dos dedos es un pellizco: el touchpad no manda nada hasta soltar.
  bool _twoFingers = false;
  Timer? _holdTimer;

  // Para que el touchpad muestre un instante qué mandó.
  String _lastAction = '';

  @override
  void dispose() {
    _holdTimer?.cancel();
    super.dispose();
  }

  // ---------------------------------------------------------------------
  // Touchpad
  // ---------------------------------------------------------------------

  void _flash(String what) {
    if (mounted) setState(() => _lastAction = what);
  }

  void _padDown(PointerDownEvent e) {
    _onPad.add(e.pointer);
    if (_onPad.length > 1) {
      _twoFingers = true;
      _holdTimer?.cancel();
      return;
    }
    _padPointer = e.pointer;
    _drag = Offset.zero;
    _moved = false;
    _held = false;
    _holdTimer?.cancel();
    _holdTimer = Timer(_holdTime, () {
      if (!_moved && !_twoFingers && _padPointer != null) {
        _held = true;
        tv.sendKey('KEY_RETURN');
        _flash('VOLVER');
      }
    });
  }

  void _padMove(PointerMoveEvent e) {
    if (e.pointer != _padPointer || _twoFingers || _held) return;
    _drag += e.delta;
    if (!_moved) {
      if (_drag.distance < _tapSlop) return;
      _moved = true;
      _holdTimer?.cancel();
    }
    // Mientras sigas arrastrando, manda una flecha cada _step píxeles.
    while (_drag.dx.abs() >= _step || _drag.dy.abs() >= _step) {
      if (_drag.dx.abs() >= _drag.dy.abs()) {
        final right = _drag.dx > 0;
        tv.sendKey(right ? 'KEY_RIGHT' : 'KEY_LEFT');
        _flash(right ? '→' : '←');
        _drag = Offset(_drag.dx - (right ? _step : -_step), 0);
      } else {
        final down = _drag.dy > 0;
        tv.sendKey(down ? 'KEY_DOWN' : 'KEY_UP');
        _flash(down ? '↓' : '↑');
        _drag = Offset(0, _drag.dy - (down ? _step : -_step));
      }
    }
  }

  void _padUp(PointerEvent e) {
    _onPad.remove(e.pointer);
    if (e.pointer == _padPointer) {
      _holdTimer?.cancel();
      // Toque corto, sin moverse: OK.
      if (e is PointerUpEvent && !_moved && !_held && !_twoFingers) {
        tv.sendKey('KEY_ENTER');
        _flash('OK');
      }
      _padPointer = null;
    }
    if (_onPad.isEmpty) _twoFingers = false;
  }

  void _openYoutube() {
    tv.launchApp('YouTube', youtubeIds);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Abriendo YouTube en el TV. Para buscar, andá a la lupa con el '
          'touchpad y elegí las letras en el teclado del TV.',
        ),
        duration: Duration(seconds: 5),
      ),
    );
  }

  // ---------------------------------------------------------------------
  // Pantalla
  // ---------------------------------------------------------------------

  TextStyle _labelStyle({double size = 11}) => TextStyle(
    color: skin.label,
    fontSize: size,
    fontWeight: FontWeight.w700,
    letterSpacing: 2,
    fontFamily: skin.fontFamily,
  );

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          // El touchpad ocupa todo el alto que sobra de la pantalla.
          child: LayoutBuilder(
            builder: (context, box) => SingleChildScrollView(
              child: AnimatedBuilder(
                animation: tv,
                builder: (context, _) => AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: widget.mini
                      ? KeyedSubtree(
                          key: const ValueKey('mini'),
                          child: _miniContent(box.maxHeight),
                        )
                      : KeyedSubtree(
                          key: const ValueKey('full'),
                          child: _fullContent(box.maxHeight),
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Touchpad completo. Los 220 son lo que ocupan el título, el botón de
  // YouTube y los botones de abajo; el resto es touchpad (mínimo 150).
  Widget _fullContent(double available) {
    final padHeight = (available - 220).clamp(150.0, 900.0).toDouble();
    return Column(
      children: [
        _top(
          button: RemoteButton(
            icon: Icons.close_fullscreen,
            width: 42,
            height: 42,
            iconSize: 20,
            onPressed: () => widget.onMini(true),
          ),
        ),
        const SizedBox(height: 10),
        _youtubeButton(),
        const SizedBox(height: 12),
        SizedBox(height: padHeight, child: _pad()),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            RemoteButton(
              icon: Icons.undo,
              label: 'VOLVER',
              onPressed: () => tv.sendKey('KEY_RETURN'),
            ),
            RemoteButton(
              icon: Icons.home_outlined,
              label: 'INICIO',
              onPressed: () => tv.sendKey('KEY_HOME'),
            ),
          ],
        ),
      ],
    );
  }

  // Touchpad reducido: más touchpad, con Volver y el volumen abajo.
  // Los 180 son lo que ocupan el título, los botones y el aviso.
  // Touchpad reducido: igual que el control reducido, toda la pantalla se
  // achica a una carcasa chica en el medio, con el touchpad, Volver y el
  // volumen.
  Widget _miniContent(double available) {
    final labelColor = skin.light ? skin.buttonText : skin.label;
    final card = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 330),
      child: _shell(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: tv.isReady
                        ? const Color(0xFF00E676)
                        : const Color(0xFF9E9E9E),
                  ),
                ),
                Expanded(
                  child: Text(
                    'TOUCHPAD',
                    textAlign: TextAlign.center,
                    style: _labelStyle(size: 13).copyWith(color: labelColor),
                  ),
                ),
                RemoteButton(
                  icon: Icons.open_in_full,
                  width: 42,
                  height: 42,
                  iconSize: 20,
                  onPressed: () => widget.onMini(false),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(height: 210, child: _pad()),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                RemoteButton(
                  icon: Icons.undo,
                  label: 'VOLVER',
                  width: 58,
                  height: 58,
                  onPressed: () => tv.sendKey('KEY_RETURN'),
                ),
                _volume(),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              'Separá dos dedos para agrandarlo',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: skin.label,
                fontSize: 11,
                fontFamily: skin.fontFamily,
              ),
            ),
          ],
        ),
      ),
    );
    return SizedBox(
      height: (available - 4).clamp(420.0, 3000.0).toDouble(),
      child: Center(child: card),
    );
  }

  // La carcasa del touchpad reducido: la misma que la del control.
  Widget _shell(Widget content) {
    const radius = BorderRadius.all(Radius.circular(34));
    final shadow = skin.relief
        ? const [
            BoxShadow(
              color: Color(0x66000000),
              blurRadius: 30,
              offset: Offset(0, 12),
            ),
          ]
        : null;
    Widget body;
    if (skinTexture(skin) != null) {
      body = DecoratedBox(
        decoration: BoxDecoration(
          color: skin.body,
          borderRadius: radius,
          boxShadow: shadow,
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: RepaintBoundary(
            child: CustomPaint(
              painter: skinTexture(skin),
              child: Container(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 18),
                decoration: BoxDecoration(
                  borderRadius: radius,
                  border: Border.all(color: skin.bodyBorder, width: 1.2),
                ),
                child: content,
              ),
            ),
          ),
        ),
      );
    } else {
      body = Container(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 18),
        decoration: BoxDecoration(
          color: skin.body,
          borderRadius: radius,
          border: Border.all(color: skin.bodyBorder, width: 1.2),
          boxShadow: shadow,
        ),
        child: content,
      );
    }
    // Efecto vidrio: desenfoca el fondo detrás de la carcasa.
    if (skin.glass) {
      body = ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: body,
        ),
      );
    }
    return body;
  }

  Widget _volume() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: skin.dpadPlate,
        borderRadius: BorderRadius.circular(32),
        border: skin.relief ? null : Border.all(color: skin.buttonBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          RemoteButton(
            icon: Icons.remove,
            width: 52,
            height: 52,
            repeat: true,
            onPressed: () => tv.sendKey('KEY_VOLDOWN'),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              'VOL',
              style: _labelStyle(size: 10).copyWith(color: skin.label),
            ),
          ),
          RemoteButton(
            icon: Icons.add,
            width: 52,
            height: 52,
            repeat: true,
            onPressed: () => tv.sendKey('KEY_VOLUP'),
          ),
        ],
      ),
    );
  }

  // Arriba: luz de conexión, el título y el botón para achicar o agrandar.
  Widget _top({required Widget button}) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          margin: const EdgeInsets.symmetric(horizontal: 15),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: tv.isReady
                ? const Color(0xFF00E676)
                : const Color(0xFF9E9E9E),
          ),
        ),
        Expanded(
          child: Text(
            'TOUCHPAD',
            textAlign: TextAlign.center,
            // El fondo de todas las skins es oscuro: título en blanco.
            style: _labelStyle(size: 14).copyWith(color: Colors.white),
          ),
        ),
        button,
      ],
    );
  }

  Widget _pad() {
    const hint = 'Deslizá = flechas\nTocá = OK\nMantené = Volver';
    // El touchpad se queda con todos los toques que empiezan adentro, así
    // deslizar acá manda flechas y no cambia de página. Los toques se leen
    // directo de la pantalla (Listener) para separar toque, deslizar,
    // mantener y pellizco.
    return RawGestureDetector(
      behavior: HitTestBehavior.opaque,
      gestures: {
        EagerGestureRecognizer:
            GestureRecognizerFactoryWithHandlers<EagerGestureRecognizer>(
              EagerGestureRecognizer.new,
              (_) {},
            ),
      },
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: _padDown,
        onPointerMove: _padMove,
        onPointerUp: _padUp,
        onPointerCancel: _padUp,
        child: _carbonBehind(
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: skin.dpadPlate,
              borderRadius: BorderRadius.circular(28),
              // Si la skin no tiene borde de OK, usa el del relieve.
              border: Border.all(
                color: skin.okBorder.alpha > 0
                    ? skin.okBorder
                    : (skin.relief ? skin.reliefLight : skin.bodyBorder),
                width: 1.4,
              ),
              boxShadow: skin.glass
                  ? [BoxShadow(color: skin.glow, blurRadius: 18)]
                  : null,
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Text(
                  hint,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: skin.label,
                    fontSize: 13,
                    height: 1.6,
                    fontFamily: skin.fontFamily,
                  ),
                ),
                Positioned(
                  bottom: 14,
                  child: Text(
                    _lastAction,
                    style: TextStyle(
                      color: skin.light ? skin.highlight : skin.okBorder,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // En las skins de fibra de carbono, de collage grunge y de chapa oxidada,
  // el touchpad también lleva la textura.
  Widget _carbonBehind(Widget child) {
    if (skinTexture(skin) == null) return child;
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: CustomPaint(painter: skinTexture(skin), child: child),
    );
  }

  // Botón con los colores de YouTube que abre la app en el TV.
  Widget _youtubeButton() {
    // TV de la pieza (infrarrojo): en vez de YouTube, abre Smart Hub.
    if (tv.irMode) {
      return SizedBox(
        width: double.infinity,
        height: 48,
        child: FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF1428A0),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
          ),
          onPressed: () => tv.sendKey('KEY_HOME'),
          icon: const Icon(Icons.apps),
          label: const Text(
            'SMART HUB',
            style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.5),
          ),
        ),
      );
    }
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: FilledButton.icon(
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xFFFF0000),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
        onPressed: _openYoutube,
        icon: const Icon(Icons.play_circle_fill),
        label: const Text(
          'ABRIR YOUTUBE EN EL TV',
          style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.5),
        ),
      ),
    );
  }
}
