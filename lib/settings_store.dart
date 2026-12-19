// settings_store.dart
// Guarda en el celular los datos que no queremos perder al cerrar la app:
// la IP del TV, su nombre, su MAC, el token que dio el TV, el nombre de este
// celular, la skin elegida y qué TV manejás (el Crystal por Wi-Fi o el de
// la pieza por infrarrojo).
//
// Desarrollado by Edujgl (Tumba)

import 'package:shared_preferences/shared_preferences.dart';

class SettingsStore {
  SettingsStore._(this._prefs);

  final SharedPreferences _prefs;

  static Future<SettingsStore> load() async {
    final prefs = await SharedPreferences.getInstance();
    return SettingsStore._(prefs);
  }

  String get tvIp => _prefs.getString('tv_ip') ?? '';
  String get tvName => _prefs.getString('tv_name') ?? 'TV Samsung';
  String get tvModel => _prefs.getString('tv_model') ?? '';
  String get tvMac => _prefs.getString('tv_mac') ?? '';
  String get token => _prefs.getString('tv_token') ?? '';
  String get phoneName => _prefs.getString('phone_name') ?? 'Control de Edu';
  String get skinId => _prefs.getString('skin_id') ?? '';

  /// Qué TV maneja la app: 'wifi' (el Crystal) o 'ir' (el de la pieza).
  String get tvMode => _prefs.getString('tv_mode') ?? 'wifi';

  /// Número de la tecla Smart Hub para el TV de la pieza (de fábrica 121).
  int get irHubCode => _prefs.getInt('ir_hub_code') ?? 121;

  /// Guarda un TV nuevo. Si cambia la IP, se borra el token viejo
  /// (el TV nuevo va a pedir permiso otra vez).
  Future<void> setTv({
    required String ip,
    required String name,
    required String model,
    required String mac,
  }) async {
    if (ip != tvIp) await setToken('');
    await _prefs.setString('tv_ip', ip);
    await _prefs.setString('tv_name', name);
    await _prefs.setString('tv_model', model);
    await _prefs.setString('tv_mac', mac);
  }

  Future<void> setToken(String value) => _prefs.setString('tv_token', value);

  /// El nombre con el que este celular aparece en el TV.
  /// Si lo cambiás, el TV lo toma como un celular nuevo y pide permiso.
  Future<void> setPhoneName(String value) async {
    if (value != phoneName) await setToken('');
    await _prefs.setString('phone_name', value);
  }

  Future<void> setSkinId(String value) => _prefs.setString('skin_id', value);

  Future<void> setTvMode(String value) => _prefs.setString('tv_mode', value);

  Future<void> setIrHubCode(int value) => _prefs.setInt('ir_hub_code', value);
}
