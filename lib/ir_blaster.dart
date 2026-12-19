// ir_blaster.dart
// Control por infrarrojo para el TV de la pieza (Samsung serie J, por
// ejemplo el UN40J5300), usando el emisor infrarrojo del celular.
//
// Cómo funciona, en criollo:
// - Los controles Samsung mandan cada tecla como una ráfaga de luz
//   infrarroja a 38 kHz (protocolo "Samsung32").
// - Cada tecla son 32 bits: el código del aparato (7, el de los TV
//   Samsung) dos veces, el número de la tecla y el mismo número al revés.
// - Acá armamos esa ráfaga como una lista de tiempos (prendido, apagado,
//   prendido...) en microsegundos, y se la pasamos a Android, que la
//   manda por el emisor infrarrojo (lo hace MainActivity.kt).
// - El celular tiene que apuntar al TV, como un control común.
//
// Desarrollado by Edujgl (Tumba)

import 'package:flutter/services.dart';

class IrBlaster {
  static const _channel = MethodChannel('control_samsung/ir');

  /// Frecuencia de los controles Samsung.
  static const int frequency = 38000;

  /// Código de Smart Hub que viene de fábrica en la app.
  static const int defaultHubCode = 121;

  /// Número de cada tecla en los TV Samsung (aparato 7).
  /// Sacados de las listas públicas de códigos de Samsung.
  /// KEY_HOME no está acá: usa el código de Smart Hub guardado en
  /// Configuración (de fábrica, 121).
  static const Map<String, int> keys = {
    'KEY_SOURCE': 1,
    'KEY_POWER': 2,
    'KEY_VOLUP': 7,
    'KEY_VOLDOWN': 11,
    'KEY_MUTE': 15,
    'KEY_MENU': 26,
    'KEY_INFO': 31,
    'KEY_SUB_TITLE': 37,
    'KEY_CAPTION': 37,
    'KEY_EXIT': 45,
    'KEY_TOOLS': 75,
    'KEY_RETURN': 88,
    'KEY_UP': 96,
    'KEY_DOWN': 97,
    'KEY_RIGHT': 98,
    'KEY_LEFT': 101,
    'KEY_ENTER': 104,
  };

  /// Números que no se pueden probar como Smart Hub: 59 abre el menú de
  /// servicio de fábrica del TV, y 2 lo apaga.
  static const Set<int> blockedCodes = {2, 59};

  bool? _hasEmitter;

  /// true si este celular tiene emisor infrarrojo (el Redmi Note 10 Pro sí).
  Future<bool> hasEmitter() async {
    if (_hasEmitter != null) return _hasEmitter!;
    try {
      _hasEmitter = await _channel.invokeMethod<bool>('hasEmitter') ?? false;
    } on MissingPluginException {
      // Falta el código de MainActivity.kt (o es una compu, no un celular).
      _hasEmitter = false;
    } on PlatformException {
      _hasEmitter = false;
    }
    return _hasEmitter!;
  }

  /// Arma la ráfaga de una tecla Samsung, en microsegundos.
  static List<int> samsungPattern(int command, {int address = 0x07}) {
    const leaderOn = 4500;
    const leaderOff = 4500;
    const bitOn = 560;
    const zeroOff = 560;
    const oneOff = 1690;

    final cmd = command & 0xFF;
    final bytes = [address & 0xFF, address & 0xFF, cmd, (~cmd) & 0xFF];
    final pattern = <int>[leaderOn, leaderOff];
    for (final b in bytes) {
      // Cada byte sale con el bit más chico primero.
      for (var i = 0; i < 8; i++) {
        final one = (b >> i) & 1 == 1;
        pattern
          ..add(bitOn)
          ..add(one ? oneOff : zeroOff);
      }
    }
    pattern.add(bitOn); // marca final
    return pattern;
  }

  /// Manda una tecla Samsung por infrarrojo. Devuelve true si salió.
  Future<bool> sendSamsung(int command) async {
    if (!await hasEmitter()) return false;
    try {
      final ok = await _channel.invokeMethod<bool>('transmit', {
        'frequency': frequency,
        'pattern': samsungPattern(command),
      });
      return ok ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }
}
