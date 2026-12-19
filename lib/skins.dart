// skins.dart
// Las "skins" (pieles) cambian el aspecto del control.
//
// Hay dos estilos: Crystal Glass (vidrio oscuro) y Crystal RC-02 (claro,
// con relieve suave).
//
// PARA AGREGAR UNA SKIN NUEVA (Mati, esto es para vos):
// 1. Copiá una de las skins de abajo (desde "Skin(" hasta "),").
// 2. Cambiale el id (tiene que ser único) y el título.
// 3. Cambiá los colores. Los colores van como 0xAARRGGBB:
//    AA = transparencia (FF opaco, 00 invisible), después rojo, verde y azul.
//    Ejemplo: 0x33FFFFFF es blanco bastante transparente.
// 4. Pegala dentro de la lista "skins", guardá y listo: aparece sola.
//
// Desarrollado by Edujgl (Tumba)

import 'package:flutter/material.dart';

/// Forma de las partes del control según la skin.
enum DeckStyle { classic, nave, laton, crema, neon, titanio }

class Skin {
  final String id;

  /// Nombre que se ve arriba del control.
  final String title;

  /// Línea chica debajo del título (puede quedar vacía).
  final String subtitle;

  /// Fondo de la pantalla (degradado, de arriba hacia abajo).
  final List<Color> background;

  /// Carcasa del control.
  final Color body;
  final Color bodyBorder;

  /// Plato redondo que rodea las flechas.
  final Color dpadPlate;

  /// Botones comunes.
  final Color button;
  final Color buttonBorder;
  final Color buttonText;

  /// Botón OK.
  final Color ok;
  final Color okText;
  final Color okBorder;

  /// Botón de encendido.
  final Color power;
  final Color powerIcon;

  /// Color de resalte (botón Mudo y botón Conectar).
  final Color highlight;
  final Color highlightText;

  /// Textos chicos (VOL, título, estado).
  final Color label;

  /// Brillo alrededor de OK y encendido (transparent = sin brillo).
  final Color glow;

  /// Relieve suave tipo plástico: sombra clara arriba-izquierda y oscura
  /// abajo-derecha. Si es false, el botón es plano tipo vidrio.
  final bool relief;
  final Color reliefLight;
  final Color reliefDark;

  /// Efecto vidrio: desenfoca lo que hay detrás de la carcasa.
  final bool glass;

  /// Letra: null = la normal del celular, 'monospace' = estilo técnico.
  final String? fontFamily;

  /// true si la skin es clara.
  final bool light;

  /// Carcasa con trama de fibra de carbono (dibujada encima de [body]).
  final bool carbon;

  /// Botones con brillo y sombra interna, como si fueran abombados (3D).
  final bool gloss;

  /// Carcasa de collage grunge: papel, recortes, tinta y aerosol rojo
  /// (dibujada encima de [body]).
  final bool grunge;

  /// Carcasa de chapa antideslizante oxidada (dibujada encima de [body]).
  final bool rust;

  /// Carcasa de metal oscuro cepillado (dibujada encima de [body]).
  final bool brushed;

  /// Carcasa de chapa de nave espacial con remaches y marcas azules.
  final bool hull;

  /// Carcasa steampunk: bronce, cobre, engranajes y tornillos.
  final bool brass;

  /// Carcasa de plástico crema retro con uniones finas.
  final bool retro;

  /// Carcasa de neón: cuadrícula y corchetes celeste y violeta.
  final bool neon;

  /// Forma de las partes del control (cruz, botones, volumen).
  /// classic = la de siempre; las demás copian las imágenes de Edu.
  final DeckStyle deck;

  const Skin({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.background,
    required this.body,
    required this.bodyBorder,
    required this.dpadPlate,
    required this.button,
    required this.buttonBorder,
    required this.buttonText,
    required this.ok,
    required this.okText,
    required this.okBorder,
    required this.power,
    required this.powerIcon,
    required this.highlight,
    required this.highlightText,
    required this.label,
    this.glow = Colors.transparent,
    this.relief = false,
    this.reliefLight = Colors.transparent,
    this.reliefDark = Colors.transparent,
    this.glass = false,
    this.fontFamily,
    this.light = false,
    this.carbon = false,
    this.gloss = false,
    this.grunge = false,
    this.rust = false,
    this.brushed = false,
    this.hull = false,
    this.brass = false,
    this.retro = false,
    this.neon = false,
    this.deck = DeckStyle.classic,
  });
}

/// La lista de skins. Al tocar el botón de skin pasan en este orden.
const List<Skin> skins = [
  // Vidrio oscuro con tonos violeta y turquesa.
  Skin(
    id: 'crystal_glass',
    title: 'CRYSTAL GLASS',
    subtitle: '',
    background: [Color(0xFF1E3A44), Color(0xFF3A2A50), Color(0xFF4E2A48)],
    body: Color(0x1AFFFFFF),
    bodyBorder: Color(0x33FFFFFF),
    dpadPlate: Color(0x14FFFFFF),
    button: Color(0x22FFFFFF),
    buttonBorder: Color(0x40FFFFFF),
    buttonText: Color(0xFFF1EAF7),
    ok: Color(0x2A26C6DA),
    okText: Color(0xFFFFFFFF),
    okBorder: Color(0xFF4DD0E1),
    power: Color(0x22FFFFFF),
    powerIcon: Color(0xFFF48FB1),
    highlight: Color(0x3326C6DA),
    highlightText: Color(0xFFB2EBF2),
    label: Color(0xB3FFFFFF),
    glow: Color(0x664DD0E1),
    glass: true,
  ),
  // Claro, color hueso, con relieve suave y detalles naranja.
  Skin(
    id: 'crystal_rc02',
    title: 'CRYSTAL',
    subtitle: 'RC-02',
    background: [Color(0xFF2B2B2E), Color(0xFF1B1B1D)],
    body: Color(0xFFECE8E1),
    bodyBorder: Color(0xFFF7F4EF),
    dpadPlate: Color(0xFFE2DDD5),
    button: Color(0xFFF1EEE9),
    buttonBorder: Color(0x00000000),
    buttonText: Color(0xFF2B2B2B),
    ok: Color(0xFF1E1E1F),
    okText: Color(0xFFFFFFFF),
    okBorder: Color(0x00000000),
    power: Color(0xFFF26522),
    powerIcon: Color(0xFFFFFFFF),
    highlight: Color(0xFFF26522),
    highlightText: Color(0xFFFFFFFF),
    label: Color(0xFF5A5650),
    glow: Color(0x55F26522),
    relief: true,
    reliefLight: Color(0xFFFFFFFF),
    reliefDark: Color(0xFFC9C2B7),
    fontFamily: 'monospace',
    light: true,
  ),
  // Negro mate, minimalista, con relieve 3D (luz arriba a la izquierda y
  // sombra abajo a la derecha). Un solo detalle de color: el rojo del power.
  Skin(
    id: 'onyx_3d',
    title: 'ONYX',
    subtitle: '3D',
    // Versión 12: un poco más clara que antes, para que se vean mejor el
    // relieve y los bordes de los botones.
    background: [Color(0xFF2A2B2E), Color(0xFF131416)],
    body: Color(0xFF222326),
    bodyBorder: Color(0xFF36383C),
    dpadPlate: Color(0xFF1B1C1F),
    button: Color(0xFF2B2D31),
    buttonBorder: Color(0x00000000),
    buttonText: Color(0xFFF0F0F0),
    ok: Color(0xFFEDEDED),
    okText: Color(0xFF0A0A0A),
    okBorder: Color(0x00000000),
    power: Color(0xFF2B2D31),
    powerIcon: Color(0xFFFF453A),
    highlight: Color(0xFFEDEDED),
    highlightText: Color(0xFF0A0A0A),
    label: Color(0xFFABABAB),
    glow: Color(0x00000000),
    relief: true,
    reliefLight: Color(0xFF3C3E43),
    reliefDark: Color(0xFF08080A),
  ),
  // Fibra de carbono con botones abombados, sombras marcadas y detalles
  // en rojo, estilo deportivo.
  Skin(
    id: 'carbon_3d',
    title: 'CARBON',
    subtitle: '3D',
    background: [Color(0xFF1C1F24), Color(0xFF08090B)],
    body: Color(0xFF16181B),
    bodyBorder: Color(0xFF3A3F46),
    dpadPlate: Color(0x99101113),
    button: Color(0xFF2A2E34),
    buttonBorder: Color(0x00000000),
    buttonText: Color(0xFFE8EAED),
    ok: Color(0xFFC62828),
    okText: Color(0xFFFFFFFF),
    okBorder: Color(0x00000000),
    power: Color(0xFF2A2E34),
    powerIcon: Color(0xFFFF3B30),
    highlight: Color(0xFFC62828),
    highlightText: Color(0xFFFFFFFF),
    label: Color(0xFF9AA0A6),
    glow: Color(0x00000000),
    relief: true,
    reliefLight: Color(0xFF3A3F46),
    reliefDark: Color(0xFF000000),
    carbon: true,
    gloss: true,
  ),
  // Collage grunge: papel gastado, recortes pegados, palabras sueltas tipo
  // esténcil, tinta negra y aerosol rojo oscuro con chorreados. Botones
  // color papel y el OK rojo oscuro.
  Skin(
    id: 'forja_industrial',
    title: 'LINKIN PAD',
    subtitle: '',
    background: [Color(0xFF3A3733), Color(0xFF151413)],
    body: Color(0xFFDAD6CE),
    bodyBorder: Color(0xFF8E1B1B),
    dpadPlate: Color(0x33000000),
    button: Color(0xFFEFECE6),
    buttonBorder: Color(0x00000000),
    buttonText: Color(0xFF151515),
    ok: Color(0xFF8E1B1B),
    okText: Color(0xFFFFFFFF),
    okBorder: Color(0x00000000),
    power: Color(0xFF8E1B1B),
    powerIcon: Color(0xFFFFFFFF),
    highlight: Color(0xFF8E1B1B),
    highlightText: Color(0xFFFFFFFF),
    label: Color(0xFF1E1E1E),
    glow: Color(0x00000000),
    relief: true,
    reliefLight: Color(0xFFFFFFFF),
    reliefDark: Color(0xFF6E6A62),
    fontFamily: 'monospace',
    light: true,
    grunge: true,
  ),
  // Chapa antideslizante (semilla de melón) bien oxidada: óxido naranja y
  // marrón, manchas, chorreados y el relieve de la chapa. Botones de acero
  // oscuro y el OK color óxido.
  Skin(
    id: 'fundicion_fuego',
    title: 'FUNDICIÓN',
    subtitle: 'CHAPA OXIDADA',
    background: [Color(0xFF2A1A12), Color(0xFF0C0806)],
    body: Color(0xFF4A2614),
    bodyBorder: Color(0xFF7A4526),
    dpadPlate: Color(0xB0140C08),
    button: Color(0xFF2B2623),
    buttonBorder: Color(0x00000000),
    buttonText: Color(0xFFEDE4DA),
    ok: Color(0xFFB8551E),
    okText: Color(0xFFFFFFFF),
    okBorder: Color(0x00000000),
    power: Color(0xFF2B2623),
    powerIcon: Color(0xFFFF6A2A),
    highlight: Color(0xFFB8551E),
    highlightText: Color(0xFFFFFFFF),
    label: Color(0xFFF0D9C2),
    glow: Color(0x00000000),
    relief: true,
    reliefLight: Color(0xFF5E4C40),
    reliefDark: Color(0xFF000000),
    fontFamily: 'sans-serif-condensed',
    gloss: true,
    rust: true,
  ),
  // Metal oscuro cepillado: botones de metal con brillo, OK naranja que
  // se ilumina y encendido rojo.
  Skin(
    id: 'titanio',
    title: 'TITANIO',
    subtitle: 'CEPILLADO',
    background: [Color(0xFF1E1F22), Color(0xFF0A0A0B)],
    body: Color(0xFF2C2D30),
    bodyBorder: Color(0xFF55575C),
    dpadPlate: Color(0xFF3B3C40),
    button: Color(0xFF34353A),
    buttonBorder: Color(0x00000000),
    buttonText: Color(0xFFE6E6E6),
    ok: Color(0xFF6B3A12),
    okText: Color(0xFFFFB25A),
    okBorder: Color(0xFFFF8A1F),
    power: Color(0xFF8E1A14),
    powerIcon: Color(0xFFFF6B5E),
    highlight: Color(0xFFE0701A),
    highlightText: Color(0xFF1A1A1A),
    label: Color(0xFFC9C9C9),
    glow: Color(0x88FF8A1F),
    relief: true,
    reliefLight: Color(0xFF5A5C61),
    reliefDark: Color(0xFF000000),
    gloss: true,
    brushed: true,
    deck: DeckStyle.titanio,
  ),
  // Chapa gris gastada de nave espacial, con remaches, marcas azules y el
  // OK como un disco de energía azul.
  Skin(
    id: 'nave_industrial',
    title: 'NAVE',
    subtitle: 'INDUSTRIAL',
    background: [Color(0xFF151A20), Color(0xFF07090C)],
    body: Color(0xFF3A3F45),
    bodyBorder: Color(0xFF6A7078),
    dpadPlate: Color(0xCC24292E),
    button: Color(0xFF33383E),
    buttonBorder: Color(0x664FC3F7),
    buttonText: Color(0xFFCFE8FF),
    ok: Color(0xFF0B4F80),
    okText: Color(0xFFE6F7FF),
    okBorder: Color(0xFF4FC3F7),
    power: Color(0xFF5A1212),
    powerIcon: Color(0xFFFF4D4D),
    highlight: Color(0xFFE8661A),
    highlightText: Color(0xFFFFFFFF),
    label: Color(0xFFA9BED3),
    glow: Color(0x994FC3F7),
    relief: true,
    reliefLight: Color(0xFF5A6068),
    reliefDark: Color(0xFF000000),
    fontFamily: 'sans-serif-condensed',
    gloss: true,
    hull: true,
    deck: DeckStyle.nave,
  ),
  // Steampunk: bronce y cobre con engranajes, botones de latón y el OK
  // como una gema ámbar.
  Skin(
    id: 'laton_vapor',
    title: 'LATÓN',
    subtitle: 'VAPOR',
    background: [Color(0xFF2A1E14), Color(0xFF0E0906)],
    body: Color(0xFF3B2F25),
    bodyBorder: Color(0xFFB08A4A),
    dpadPlate: Color(0xCC5A4026),
    button: Color(0xFFB89558),
    buttonBorder: Color(0xFF6E5228),
    buttonText: Color(0xFF2A1C0E),
    ok: Color(0xFFE08A1E),
    okText: Color(0xFF3A1E05),
    okBorder: Color(0xFFFFC266),
    power: Color(0xFF7A1410),
    powerIcon: Color(0xFFFFB0A0),
    highlight: Color(0xFFA35A35),
    highlightText: Color(0xFFFFF0DC),
    label: Color(0xFFE6CFA0),
    glow: Color(0x88FFA53A),
    relief: true,
    reliefLight: Color(0xFF6A5640),
    reliefDark: Color(0xFF000000),
    fontFamily: 'sans-serif-condensed',
    gloss: true,
    brass: true,
    deck: DeckStyle.laton,
  ),
  // Plástico crema retro, flechas gris oscuro, OK crema con borde naranja
  // y encendido naranja.
  Skin(
    id: 'crema_retro',
    title: 'CREMA',
    subtitle: 'RETRO',
    background: [Color(0xFF5A574F), Color(0xFF34322D)],
    body: Color(0xFFEDE7DA),
    bodyBorder: Color(0xFFD2C9B6),
    dpadPlate: Color(0xFFE2DACA),
    button: Color(0xFFF4EFE4),
    buttonBorder: Color(0x00000000),
    buttonText: Color(0xFF2E3338),
    ok: Color(0xFFF6E6C8),
    okText: Color(0xFFD2561C),
    okBorder: Color(0xFFE8892E),
    power: Color(0xFFE8612A),
    powerIcon: Color(0xFFFFFFFF),
    highlight: Color(0xFFE8612A),
    highlightText: Color(0xFFFFFFFF),
    label: Color(0xFF3A3F45),
    glow: Color(0x00000000),
    relief: true,
    reliefLight: Color(0xFFFFFFFF),
    reliefDark: Color(0xFFB8AE98),
    light: true,
    retro: true,
    deck: DeckStyle.crema,
  ),
  // Neón: azul marino oscuro, cuadrícula, contornos celeste y violeta y el
  // OK como una esfera de energía.
  Skin(
    id: 'neon_holograma',
    title: 'NEÓN',
    subtitle: 'HOLOGRAMA',
    background: [Color(0xFF0B1424), Color(0xFF120A24)],
    body: Color(0xFF0D1A2B),
    bodyBorder: Color(0xFF3FE0FF),
    dpadPlate: Color(0x2226C6FF),
    button: Color(0x2215B8E0),
    buttonBorder: Color(0xFF36D6F5),
    buttonText: Color(0xFFBFF6FF),
    ok: Color(0xFF0E5A7E),
    okText: Color(0xFFFFFFFF),
    okBorder: Color(0xFF7DF4FF),
    power: Color(0xFF2A0F2E),
    powerIcon: Color(0xFFFF5A7A),
    highlight: Color(0xFFB14BFF),
    highlightText: Color(0xFFFFFFFF),
    label: Color(0xFF8FE9FF),
    glow: Color(0xCC3FE0FF),
    fontFamily: 'sans-serif-condensed',
    neon: true,
    deck: DeckStyle.neon,
  ),
];

/// Busca una skin por id; si no existe (por ejemplo una skin vieja que ya
/// no está), devuelve la primera.
Skin skinById(String id) =>
    skins.firstWhere((s) => s.id == id, orElse: () => skins.first);

/// Devuelve la skin que sigue en la lista (vuelve a la primera al final).
Skin nextSkin(Skin current) {
  final i = skins.indexWhere((s) => s.id == current.id);
  return skins[(i + 1) % skins.length];
}

/// Permite que cualquier botón sepa qué skin está activa con
/// SkinScope.of(context).
class SkinScope extends InheritedWidget {
  const SkinScope({super.key, required this.skin, required super.child});

  final Skin skin;

  static Skin of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<SkinScope>();
    return scope?.skin ?? skins.first;
  }

  @override
  bool updateShouldNotify(SkinScope oldWidget) => oldWidget.skin != skin;
}
