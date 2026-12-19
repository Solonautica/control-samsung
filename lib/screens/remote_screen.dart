// remote_screen.dart
// La pantalla principal: el control remoto.
//
// Los códigos de las teclas (KEY_...) son los que entiende el TV Samsung.
// Para agregar un botón nuevo, copiá uno existente y cambiale el código.
//
// Control reducido: pellizcá la pantalla (juntando dos dedos) y queda solo
// lo de YouTube: flechas con OK, Volver y volumen. Separando los dedos
// vuelve el control completo. También se cambia con el botón de arriba.
//
// Páginas: al lado del control está el touchpad. Deslizá hacia el costado
// (en el touchpad, desde afuera del recuadro) o tocá CONTROL / TOUCHPAD en
// la barra de abajo. El botón PAD también lleva al touchpad. El pellizco
// achica o agranda las dos páginas juntas.
//
// Desarrollado by Edujgl (Tumba)

import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../samsung_tv.dart';
import '../skins.dart';
import '../widgets/remote_button.dart';
import '../widgets/skin_texture.dart';
import '../widgets/themed_parts.dart';
import 'setup_screen.dart';
import 'touch_screen.dart';

/// Códigos de apps en TVs Samsung (Tizen). Si el TV pasa su lista de apps,
/// se usa la del TV primero; estos quedan de respaldo.
const netflixIds = ['3201907018807', '11101200001'];
const youtubeIds = ['111299001912'];

class RemoteScreen extends StatefulWidget {
  const RemoteScreen({
    super.key,
    required this.tv,
    required this.skin,
    required this.onSkinChanged,
  });

  final SamsungTv tv;
  final Skin skin;
  final ValueChanged<Skin> onSkinChanged;

  @override
  State<RemoteScreen> createState() => _RemoteScreenState();
}

class _RemoteScreenState extends State<RemoteScreen>
    with WidgetsBindingObserver {
  SamsungTv get tv => widget.tv;
  Skin get skin => widget.skin;

  /// true en las skins con forma propia (NAVE, LATÓN, CREMA y NEÓN).
  bool get _themed => skin.deck != DeckStyle.classic;

  // Control reducido (solo flechas, OK, Volver y volumen).
  bool _mini = false;
  static const _miniPref = 'control_reducido';

  // Para reconocer el pellizco: dónde está cada dedo y la distancia
  // entre los dos al empezar.
  final Map<int, Offset> _fingers = {};
  double? _pinchStart;

  // Páginas: 0 = control, 1 = touchpad.
  final PageController _pages = PageController();
  int _page = 0;
  // Mientras hay dos dedos apoyados (pellizco) no se cambia de página.
  bool _pinching = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Se acuerda si la última vez lo dejaste reducido.
    SharedPreferences.getInstance().then((prefs) {
      final mini = prefs.getBool(_miniPref) ?? false;
      if (mounted && mini != _mini) setState(() => _mini = mini);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!tv.irMode && tv.store.tvIp.isEmpty) {
        _openSetup();
      } else {
        tv.connect(); // conexión automática al abrir la app
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pages.dispose();
    super.dispose();
  }

  // Cuando volvés a la app desde otra, reconecta si hace falta.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        !tv.irMode &&
        tv.store.tvIp.isNotEmpty &&
        !tv.isReady) {
      tv.connect();
    }
  }

  Future<void> _openSetup() async {
    final changed = await Navigator.of(context)
        .push<bool>(MaterialPageRoute(builder: (_) => SetupScreen(tv: tv)));
    if (changed == true && !tv.irMode) {
      await tv.disconnect();
      tv.connect();
    }
    if (mounted) setState(() {});
  }

  // Elegir qué TV maneja la app: el Crystal (Wi-Fi) o el de la pieza
  // (infrarrojo).
  Future<void> _chooseTv() async {
    final ir = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                '¿Qué TV querés manejar?',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.wifi),
              title: const Text('TV Crystal (Wi-Fi)'),
              subtitle: Text(tv.store.tvName),
              trailing: tv.irMode ? null : const Icon(Icons.check),
              onTap: () => Navigator.pop(context, false),
            ),
            ListTile(
              leading: const Icon(Icons.settings_remote),
              title: const Text('TV de la pieza (infrarrojo)'),
              subtitle: const Text(
                'Samsung serie J. Apuntá el celular al TV, como un control.',
              ),
              trailing: tv.irMode ? const Icon(Icons.check) : null,
              onTap: () => Navigator.pop(context, true),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (ir == null) return;
    await tv.setIrMode(ir);
    if (mounted) setState(() {});
  }

  void _key(String key) => tv.sendKey(key);

  // ---------------------------------------------------------------------
  // Control reducido y pellizco
  // ---------------------------------------------------------------------

  void _setMini(bool mini) {
    if (mini == _mini) return;
    setState(() => _mini = mini);
    SharedPreferences.getInstance().then((p) => p.setBool(_miniPref, mini));
  }

  double _fingerDistance() {
    final points = _fingers.values.toList();
    return (points[0] - points[1]).distance;
  }

  void _fingerDown(PointerDownEvent e) {
    _fingers[e.pointer] = e.position;
    _pinchStart = _fingers.length == 2 ? _fingerDistance() : null;
    if (_fingers.length >= 2 && !_pinching) setState(() => _pinching = true);
  }

  void _fingerMove(PointerMoveEvent e) {
    if (!_fingers.containsKey(e.pointer)) return;
    _fingers[e.pointer] = e.position;
    final start = _pinchStart;
    if (_fingers.length != 2 || start == null || start < 1) return;
    final ratio = _fingerDistance() / start;
    // Juntar los dedos achica, separarlos agranda.
    if (ratio < 0.75) {
      _pinchStart = null;
      _setMini(true);
    } else if (ratio > 1.33) {
      _pinchStart = null;
      _setMini(false);
    }
  }

  void _fingerUp(PointerEvent e) {
    _fingers.remove(e.pointer);
    if (_fingers.length != 2) _pinchStart = null;
    if (_fingers.isEmpty && _pinching) setState(() => _pinching = false);
  }

  // Pasa a la página del control (0) o del touchpad (1).
  void _goTo(int page) {
    _pages.animateToPage(
      page,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  void _openTouch() => _goTo(1);

  TextStyle _labelStyle({double size = 11}) => TextStyle(
    color: skin.label,
    fontSize: size,
    fontWeight: FontWeight.w700,
    letterSpacing: 2,
    fontFamily: skin.fontFamily,
  );

  Color get _lineColor => skin.relief ? skin.reliefDark : skin.buttonBorder;

  // ---------------------------------------------------------------------
  // Ventanas de abajo: lista de skins y teclado numérico
  // ---------------------------------------------------------------------

  void _showSkinList() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: skin.light ? skin.body : const Color(0xFF241B30),
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final s in skins)
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: s.background.length > 1
                      ? s.background[1]
                      : s.body,
                  child: CircleAvatar(radius: 8, backgroundColor: s.power),
                ),
                title: Text(
                  '${s.title} ${s.subtitle}'.trim(),
                  style: TextStyle(
                    color: skin.light ? skin.buttonText : Colors.white,
                    fontFamily: s.fontFamily,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                trailing: s.id == skin.id
                    ? Icon(
                        Icons.check,
                        color: skin.light ? skin.highlight : skin.okBorder,
                      )
                    : null,
                onTap: () {
                  widget.onSkinChanged(s);
                  Navigator.pop(ctx);
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _row(List<Widget> children) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: children,
    ),
  );

  Color _statusColor(TvState s) {
    switch (s) {
      case TvState.conectado:
        return const Color(0xFF00E676);
      case TvState.conectando:
      case TvState.esperandoPermiso:
      case TvState.despertando:
        return const Color(0xFFFFC107);
      case TvState.error:
        return const Color(0xFFFF5252);
      case TvState.infrarrojo:
        return const Color(0xFFFF6E40);
      case TvState.desconectado:
      case TvState.sinConfigurar:
        return const Color(0xFF9E9E9E);
    }
  }

  // ---------------------------------------------------------------------
  // Pantalla
  // ---------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final colors = skin.background.length > 1
        ? skin.background
        : [skin.background.first, skin.background.first];
    // Con el botón Atrás del celular, desde el touchpad vuelve al control.
    return PopScope(
      canPop: _page == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goTo(0);
      },
      child: SkinScope(
        skin: skin,
        child: Scaffold(
          body: Container(
            constraints: const BoxConstraints.expand(),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: colors,
              ),
            ),
            child: Listener(
              // El pellizco se mira acá, sin molestar a los botones, y vale
              // para las dos páginas.
              behavior: HitTestBehavior.translucent,
              onPointerDown: _fingerDown,
              onPointerMove: _fingerMove,
              onPointerUp: _fingerUp,
              onPointerCancel: _fingerUp,
              child: SafeArea(
                child: Column(
                  children: [
                    Expanded(
                      child: PageView(
                        controller: _pages,
                        physics: _pinching
                            ? const NeverScrollableScrollPhysics()
                            : const PageScrollPhysics(),
                        onPageChanged: (i) => setState(() => _page = i),
                        children: [
                          _remotePage(),
                          TouchPadPage(
                            tv: tv,
                            skin: skin,
                            mini: _mini,
                            onMini: _setMini,
                          ),
                        ],
                      ),
                    ),
                    _pageBar(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Página del control. Queda centrado en la pantalla: en los celulares
  // largos (Redmi Note 10 Pro, Poco X6 Pro) no queda pegado arriba.
  Widget _remotePage() {
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(12, 6, 12, 4),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: (box.maxHeight - 10).clamp(0.0, 4000.0),
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: AnimatedBuilder(
                animation: tv,
                builder: (context, _) => _remoteBody(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Barra de abajo: muestra en qué página estás y cambia al tocarla.
  Widget _pageBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _pageTab(0, Icons.settings_remote, 'CONTROL'),
          const SizedBox(width: 10),
          _pageTab(1, Icons.touch_app, 'TOUCHPAD'),
        ],
      ),
    );
  }

  Widget _pageTab(int page, IconData icon, String label) {
    final active = _page == page;
    final color = active ? skin.highlightText : Colors.white70;
    return GestureDetector(
      onTap: () => _goTo(page),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: active ? skin.highlight : const Color(0x1AFFFFFF),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _remoteBody() {
    final content = AnimatedSize(
      duration: const Duration(milliseconds: 250),
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: _mini
            ? KeyedSubtree(key: const ValueKey('mini'), child: _miniContent())
            : KeyedSubtree(key: const ValueKey('full'), child: _fullContent()),
      ),
    );
    return _shell(content);
  }

  // Control reducido para YouTube: flechas con OK, Volver y volumen.
  Widget _miniContent() {
    return Column(
      children: [
        Row(
          children: [
            const SizedBox(width: 42),
            Expanded(
              child: Text(
                'YOUTUBE',
                textAlign: TextAlign.center,
                style: _labelStyle(size: 13)
                    .copyWith(color: skin.light ? skin.buttonText : skin.label),
              ),
            ),
            RemoteButton(
              icon: Icons.open_in_full,
              width: 42,
              height: 42,
              iconSize: 20,
              onPressed: () => _setMini(false),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _status(),
        const SizedBox(height: 18),
        // En el control reducido la cruz es más grande: usa todo el ancho.
        _dpad(size: _miniDpadSize()),
        const SizedBox(height: 22),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _themed
                ? ThemedKey(
                    icon: Icons.undo,
                    label: 'VOLVER',
                    form: KeyForm.round,
                    size: 64,
                    led: skin.deck == DeckStyle.laton,
                    onPressed: () => _key('KEY_RETURN'),
                  )
                : RemoteButton(
                    icon: Icons.undo,
                    label: 'VOLVER',
                    width: 64,
                    height: 64,
                    onPressed: () => _key('KEY_RETURN'),
                  ),
            // Volumen acostado: menos a la izquierda, más a la derecha.
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: skin.dpadPlate,
                borderRadius: BorderRadius.circular(32),
                border: skin.relief
                    ? null
                    : Border.all(color: skin.buttonBorder),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _themed
                      ? ThemedKey(
                          icon: Icons.remove,
                          form: KeyForm.round,
                          size: 52,
                          repeat: true,
                          onPressed: () => _key('KEY_VOLDOWN'),
                        )
                      : RemoteButton(
                          icon: Icons.remove,
                          width: 52,
                          height: 52,
                          repeat: true,
                          onPressed: () => _key('KEY_VOLDOWN'),
                        ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text('VOL', style: _labelStyle(size: 10)),
                  ),
                  _themed
                      ? ThemedKey(
                          icon: Icons.add,
                          form: KeyForm.round,
                          size: 52,
                          repeat: true,
                          onPressed: () => _key('KEY_VOLUP'),
                        )
                      : RemoteButton(
                          icon: Icons.add,
                          width: 52,
                          height: 52,
                          repeat: true,
                          onPressed: () => _key('KEY_VOLUP'),
                        ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          'Separá dos dedos para ver el control completo',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: skin.label,
            fontSize: 11,
            fontFamily: skin.fontFamily,
          ),
        ),
      ],
    );
  }

  Widget _fullContent() {
    if (_themed) return _themedFull();
    return Column(
      children: [
        _header(),
        const SizedBox(height: 10),
        _status(),
        const SizedBox(height: 12),
        Container(height: 1, color: _lineColor),
        const SizedBox(height: 14),
        _dpad(),
        const SizedBox(height: 14),
        _row([
          RemoteButton(icon: Icons.undo, onPressed: () => _key('KEY_RETURN')),
          RemoteButton(
            icon: Icons.home_outlined,
            onPressed: () => _key('KEY_HOME'),
          ),
          RemoteButton(icon: Icons.close, onPressed: () => _key('KEY_EXIT')),
          // MUDO va del mismo color que el resto: el control no sabe si el
          // TV está muteado, así que no lo marca.
          RemoteButton(
            icon: Icons.volume_off_outlined,
            onPressed: () => _key('KEY_MUTE'),
          ),
        ]),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _pill(
              'VOL',
              RemoteButton(
                icon: Icons.add,
                width: 48,
                height: 48,
                repeat: true,
                onPressed: () => _key('KEY_VOLUP'),
              ),
              RemoteButton(
                icon: Icons.remove,
                width: 48,
                height: 48,
                repeat: true,
                onPressed: () => _key('KEY_VOLDOWN'),
              ),
            ),
            // Subtítulos: un toque manda la tecla de subtítulos
            // (KEY_SUB_TITLE), que va al menú de subtítulos de la app que
            // estés mirando. KEY_CAPTION en este TV abre primero los
            // Atajos de accesibilidad, así que quedó para cuando lo dejás
            // apretado. Ninguna puede elegir el idioma: eso lo elige cada
            // app (Netflix y YouTube recuerdan el último).
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                RemoteButton(
                  icon: Icons.closed_caption_outlined,
                  label: 'SUBT',
                  width: 56,
                  height: 56,
                  onPressed: () => _key('KEY_SUB_TITLE'),
                  onLongPress: () => _key('KEY_CAPTION'),
                ),
                const SizedBox(height: 12),
                // PAD: abre la pantalla de touchpad y búsqueda en YouTube por voz.
                RemoteButton(
                  icon: Icons.touch_app_outlined,
                  label: 'PAD',
                  role: ButtonRole.highlight,
                  width: 56,
                  height: 56,
                  onPressed: _openTouch,
                ),
              ],
            ),
            _pill(
              'TV',
              RemoteButton(
                icon: Icons.input,
                label: 'FUENTE',
                width: 48,
                height: 48,
                onPressed: () => _key('KEY_SOURCE'),
              ),
              RemoteButton(
                icon: Icons.menu,
                label: 'MENÚ',
                width: 48,
                height: 48,
                onPressed: () => _key('KEY_MENU'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Container(height: 1, color: _lineColor),
        const SizedBox(height: 16),
        _apps(),
      ],
    );
  }

  // La carcasa del control (con vidrio, fibra de carbono, collage o chapa según la skin).
  Widget _shell(Widget content) {
    const radius = BorderRadius.all(Radius.circular(38));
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
      // Fibra de carbono, collage grunge o chapa oxidada: la sombra va
      // por fuera y la
      // textura se dibuja dentro de la carcasa, debajo de los botones.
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
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 22),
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
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 22),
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
        borderRadius: BorderRadius.circular(38),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: body,
        ),
      );
    }
    return body;
  }

  Widget _header() {
    return Row(
      children: [
        _powerKey(),
        Expanded(
          child: Column(
            children: [
              Text(
                skin.title,
                textAlign: TextAlign.center,
                style: _labelStyle(size: 13)
                    .copyWith(color: skin.light ? skin.buttonText : skin.label),
              ),
              if (skin.subtitle.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  skin.subtitle,
                  textAlign: TextAlign.center,
                  style: _labelStyle(size: 10),
                ),
              ],
            ],
          ),
        ),
        // Achica al control reducido (lo mismo que pellizcar).
        _hdrKey(Icons.close_fullscreen, () => _setMini(true)),
        const SizedBox(width: 8),
        _hdrKey(
          Icons.palette_outlined,
          () => widget.onSkinChanged(nextSkin(skin)),
          onLongPress: _showSkinList,
        ),
        const SizedBox(width: 8),
        _hdrKey(Icons.settings_outlined, _openSetup),
      ],
    );
  }

  // Encendido: en las skins con forma propia va con su aro o su piedra.
  Widget _powerKey() {
    if (!_themed) {
      return RemoteButton(
        icon: Icons.power_settings_new,
        role: ButtonRole.power,
        width: 52,
        height: 52,
        onPressed: tv.power,
      );
    }
    final deck = skin.deck;
    return ThemedKey(
      icon: Icons.power_settings_new,
      form: KeyForm.round,
      size: 52,
      iconSize: 26,
      accent: deck == DeckStyle.neon ? neonViolet : naveRed,
      foreground: deck == DeckStyle.neon ? neonPink : null,
      face: deck == DeckStyle.laton || deck == DeckStyle.titanio
          ? const Color(0xFFB0201A)
          : deck == DeckStyle.crema
          ? cremaOrange
          : null,
      onPressed: tv.power,
    );
  }

  // Botones chicos de arriba (achicar, skins y ajustes).
  Widget _hdrKey(
    IconData icon,
    VoidCallback onPressed, {
    VoidCallback? onLongPress,
  }) {
    if (!_themed) {
      return RemoteButton(
        icon: icon,
        width: 42,
        height: 42,
        iconSize: 20,
        onPressed: onPressed,
        onLongPress: onLongPress,
      );
    }
    return ThemedKey(
      icon: icon,
      form: KeyForm.round,
      size: 42,
      iconSize: 20,
      accent: skin.deck == DeckStyle.nave ? naveSteel : null,
      gear: skin.deck == DeckStyle.laton,
      onPressed: onPressed,
      onLongPress: onLongPress,
    );
  }

  // El control completo de las skins con forma propia (NAVE, LATÓN, CREMA
  // y NEÓN). Tiene los mismos botones y teclas que el de siempre.
  Widget _themedFull() {
    final deck = skin.deck;
    final accents = switch (deck) {
      DeckStyle.nave => <Color?>[naveBlue, naveBlue, naveRed, naveOrange],
      DeckStyle.neon => <Color?>[neonViolet, neonCyan, neonViolet, neonViolet],
      _ => <Color?>[null, null, null, null],
    };
    final faces = switch (deck) {
      DeckStyle.crema => <Color?>[
        cremaBlue,
        cremaCream,
        cremaSlate,
        cremaOrange,
      ],
      DeckStyle.titanio => <Color?>[null, null, null, titanRed],
      _ => <Color?>[null, null, null, null],
    };
    final titanio = deck == DeckStyle.titanio;
    Widget rowKey(int i, IconData icon, String code) => ThemedKey(
      icon: icon,
      form: deck == DeckStyle.laton || titanio ? KeyForm.round : KeyForm.square,
      size: 56,
      accent: accents[i],
      face: faces[i],
      led: deck == DeckStyle.laton || (titanio && i == 1),
      onPressed: () => _key(code),
    );
    final laton = deck == DeckStyle.laton;
    return Column(
      children: [
        _header(),
        const SizedBox(height: 10),
        _status(),
        const SizedBox(height: 12),
        Container(height: 1, color: _lineColor),
        const SizedBox(height: 10),
        _dpad(size: 250),
        const SizedBox(height: 10),
        _row([
          rowKey(0, Icons.undo, 'KEY_RETURN'),
          rowKey(1, Icons.home_outlined, 'KEY_HOME'),
          rowKey(2, Icons.close, 'KEY_EXIT'),
          rowKey(3, Icons.volume_off_outlined, 'KEY_MUTE'),
        ]),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            ThemedVolume(
              height: 156,
              onUp: () => _key('KEY_VOLUP'),
              onDown: () => _key('KEY_VOLDOWN'),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // SUBT: toque = KEY_SUB_TITLE, mantener = KEY_CAPTION.
                ThemedKey(
                  icon: Icons.closed_caption_outlined,
                  label: 'SUBT',
                  form: KeyForm.round,
                  size: 56,
                  accent: deck == DeckStyle.nave ? naveViolet : null,
                  copper: laton,
                  led: titanio,
                  onPressed: () => _key('KEY_SUB_TITLE'),
                  onLongPress: () => _key('KEY_CAPTION'),
                ),
                const SizedBox(height: 10),
                ThemedKey(
                  icon: Icons.touch_app_outlined,
                  label: 'PAD',
                  form: KeyForm.round,
                  size: 56,
                  copper: laton,
                  led: titanio,
                  onPressed: _openTouch,
                ),
              ],
            ),
            ThemedTvGroup(
              height: 156,
              onSource: () => _key('KEY_SOURCE'),
              onMenu: () => _key('KEY_MENU'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(height: 1, color: _lineColor),
        const SizedBox(height: 12),
        _apps(),
      ],
    );
  }

  Widget _status() {
    final connecting =
        tv.state == TvState.conectando ||
        tv.state == TvState.esperandoPermiso ||
        tv.state == TvState.despertando;
    return Column(
      children: [
        Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: _statusColor(tv.state),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                tv.message.isEmpty ? tv.store.tvName : tv.message,
                maxLines: 3,
                // El estado va siempre con la letra común: es más angosta,
                // así entra en una línea y no empuja el control para abajo.
                style: TextStyle(color: skin.label, fontSize: 11),
              ),
            ),
            if (connecting)
              SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: skin.label,
                ),
              ),
            const SizedBox(width: 8),
            _tvChip(),
          ],
        ),
        if (!tv.irMode && !tv.isReady) ...[
          const SizedBox(height: 10),
          RemoteButton(
            role: ButtonRole.highlight,
            shape: ButtonShape.pill,
            width: double.infinity,
            height: 44,
            onPressed: () {
              if (tv.store.tvIp.isEmpty) {
                _openSetup();
              } else {
                tv.connect();
              }
            },
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.wifi, color: skin.highlightText, size: 20),
                const SizedBox(width: 8),
                Text(
                  'CONECTAR',
                  style: TextStyle(
                    color: skin.highlightText,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.5,
                    fontFamily: skin.fontFamily,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  // Tamaño de la cruz en el control reducido: el ancho que queda adentro
  // de la carcasa, entre 240 y 320.
  double _miniDpadSize() {
    final width = MediaQuery.sizeOf(context).width.clamp(0.0, 424.0);
    return (width - 24 - 36 - 8).clamp(240.0, 320.0).toDouble();
  }

  // Cruz de flechas sobre un plato redondo, con OK en el medio.
  // size es el ancho del plato; las flechas y el OK crecen con él.
  // En el control completo mide 268. Cambialo acá si querés.
  Widget _dpad({double size = 268}) {
    if (_themed) return ThemedDpad(size: size, onKey: _key);
    final plate = size;
    final arrow = size * 0.239;
    final ok = size * 0.343;
    final arrowIcon = size * 0.127;
    return Container(
      width: plate,
      height: plate,
      decoration: BoxDecoration(
        color: skin.dpadPlate,
        shape: BoxShape.circle,
        border: skin.relief ? null : Border.all(color: skin.buttonBorder),
        boxShadow: skin.relief
            ? [
                BoxShadow(
                  color: skin.reliefDark,
                  offset: const Offset(3, 3),
                  blurRadius: 8,
                ),
                BoxShadow(
                  color: skin.reliefLight,
                  offset: const Offset(-3, -3),
                  blurRadius: 8,
                ),
              ]
            : null,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: 10,
            child: RemoteButton(
              iconSize: arrowIcon,
              icon: Icons.keyboard_arrow_up,
              width: arrow,
              height: arrow,
              repeat: true,
              onPressed: () => _key('KEY_UP'),
            ),
          ),
          Positioned(
            bottom: 10,
            child: RemoteButton(
              iconSize: arrowIcon,
              icon: Icons.keyboard_arrow_down,
              width: arrow,
              height: arrow,
              repeat: true,
              onPressed: () => _key('KEY_DOWN'),
            ),
          ),
          Positioned(
            left: 10,
            child: RemoteButton(
              iconSize: arrowIcon,
              icon: Icons.keyboard_arrow_left,
              width: arrow,
              height: arrow,
              repeat: true,
              onPressed: () => _key('KEY_LEFT'),
            ),
          ),
          Positioned(
            right: 10,
            child: RemoteButton(
              iconSize: arrowIcon,
              icon: Icons.keyboard_arrow_right,
              width: arrow,
              height: arrow,
              repeat: true,
              onPressed: () => _key('KEY_RIGHT'),
            ),
          ),
          RemoteButton(
            role: ButtonRole.ok,
            width: ok,
            height: ok,
            onPressed: () => _key('KEY_ENTER'),
            child: Text(
              'OK',
              style: TextStyle(
                color: skin.okText,
                fontSize: size * 0.075,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.5,
                fontFamily: skin.fontFamily,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Barra vertical con dos botones (como el volumen del control original).
  Widget _pill(String label, Widget top, Widget bottom) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      decoration: BoxDecoration(
        color: skin.dpadPlate,
        borderRadius: BorderRadius.circular(32),
        border: skin.relief ? null : Border.all(color: skin.buttonBorder),
      ),
      child: Column(
        children: [
          top,
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Text(label, style: _labelStyle(size: 10)),
          ),
          bottom,
        ],
      ),
    );
  }

  // Botoncito para cambiar de TV: CRYSTAL (Wi-Fi) o PIEZA (infrarrojo).
  Widget _tvChip() {
    final color = skin.light ? skin.buttonText : skin.label;
    return GestureDetector(
      onTap: _chooseTv,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withAlpha(150)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              tv.irMode ? Icons.settings_remote : Icons.wifi,
              size: 13,
              color: color,
            ),
            const SizedBox(width: 4),
            Text(
              tv.irMode ? 'PIEZA' : 'CRYSTAL',
              style: TextStyle(
                color: color,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(width: 2),
            Icon(Icons.swap_horiz, size: 13, color: color),
          ],
        ),
      ),
    );
  }

  // Botones para abrir Netflix y YouTube, con sus colores de marca.
  // En el TV de la pieza (infrarrojo) va un solo botón: SMART HUB, desde
  // donde se entra a Netflix y YouTube con las flechas y OK.
  Widget _apps() {
    // En las skins con forma propia cada botón va dentro de un marco.
    Widget framed(Widget button, Color accent) =>
        _themed ? ThemedAppFrame(accent: accent, child: button) : button;
    final neon = skin.deck == DeckStyle.neon;
    if (tv.irMode) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          framed(
            RemoteButton(
              shape: ButtonShape.pill,
              width: 200,
              height: 34,
              background: const Color(0xFF1428A0),
              onPressed: () => _key('KEY_HOME'),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.apps, color: Colors.white, size: 16),
                  SizedBox(width: 6),
                  Text(
                    'SMART HUB',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            neon ? neonCyan : const Color(0xFF1428A0),
          ),
        ],
      );
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        framed(
          RemoteButton(
            shape: ButtonShape.pill,
            width: 116,
            height: 34,
            background: Colors.black,
            onPressed: () => tv.launchApp('Netflix', netflixIds),
            child: const Text(
              'NETFLIX',
              style: TextStyle(
                color: Color(0xFFE50914),
                fontSize: 13,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.2,
              ),
            ),
          ),
          neon ? neonCyan : const Color(0xFFE50914),
        ),
        SizedBox(width: _themed ? 20 : 14),
        framed(
          RemoteButton(
            shape: ButtonShape.pill,
            width: 116,
            height: 34,
            background: const Color(0xFFFF0000),
            onPressed: () => tv.launchApp('YouTube', youtubeIds),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.play_circle_fill, color: Colors.white, size: 16),
                SizedBox(width: 5),
                Text(
                  'YouTube',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          neon ? neonViolet : const Color(0xFFFF0000),
        ),
      ],
    );
  }
}
