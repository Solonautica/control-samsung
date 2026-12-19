// skin_texture.dart
// Elige el dibujo de fondo (textura) de la carcasa según la skin.
// Si la skin no tiene textura devuelve null.
//
// Desarrollado by Edujgl (Tumba)

import 'package:flutter/material.dart';

import '../skins.dart';
import 'brass_gears.dart';
import 'brushed_metal.dart';
import 'carbon_fiber.dart';
import 'grunge_collage.dart';
import 'hull_panel.dart';
import 'neon_grid.dart';
import 'retro_panel.dart';
import 'rusty_plate.dart';

CustomPainter? skinTexture(Skin skin) {
  if (skin.hull) return const HullPanelPainter();
  if (skin.brass) return const BrassGearsPainter();
  if (skin.retro) return const RetroPanelPainter();
  if (skin.neon) return const NeonGridPainter();
  if (skin.brushed) return const BrushedMetalPainter();
  if (skin.rust) return const RustyPlatePainter();
  if (skin.grunge) return const GrungeCollagePainter();
  if (skin.carbon) return const CarbonFiberPainter();
  return null;
}
