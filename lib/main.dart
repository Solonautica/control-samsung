// main.dart
// Control Samsung: control remoto por Wi-Fi para TV Samsung (Tizen).
//
// Archivos del proyecto:
// - main.dart ............ arranque de la app y skin activa
// - samsung_tv.dart ...... conexión con el TV, teclas, búsqueda, Wake-on-LAN
// - ir_blaster.dart ...... infrarrojo para el TV de la pieza
// - settings_store.dart .. datos guardados en el celular
// - skins.dart ........... las skins Crystal Glass y Crystal RC-02
// - screens/remote_screen.dart .. la pantalla del control
// - screens/setup_screen.dart ... configuración y "Acerca de"
// - widgets/remote_button.dart .. el botón del control
//
// Desarrollado by Edujgl (Tumba)

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'samsung_tv.dart';
import 'screens/remote_screen.dart';
import 'settings_store.dart';
import 'skins.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final store = await SettingsStore.load();
  runApp(ControlSamsungApp(store: store));
}

class ControlSamsungApp extends StatefulWidget {
  const ControlSamsungApp({super.key, required this.store});

  final SettingsStore store;

  @override
  State<ControlSamsungApp> createState() => _ControlSamsungAppState();
}

class _ControlSamsungAppState extends State<ControlSamsungApp> {
  late final SamsungTv _tv = SamsungTv(widget.store);
  late Skin _skin = skinById(widget.store.skinId);

  void _changeSkin(Skin s) {
    setState(() => _skin = s);
    widget.store.setSkinId(s.id);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Control Samsung',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: _skin.light ? Brightness.light : Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _skin.light ? _skin.highlight : _skin.okBorder,
          brightness: _skin.light ? Brightness.light : Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: RemoteScreen(tv: _tv, skin: _skin, onSkinChanged: _changeSkin),
    );
  }
}
