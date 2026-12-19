// samsung_tv.dart
// Conexión con el TV Samsung (Tizen) por Wi-Fi.
//
// Cómo funciona, en criollo:
// - El TV escucha en el puerto 8002 (wss, conexión segura con certificado
//   propio del TV) y en el 8001 (ws, sin seguridad, en modelos viejos).
// - La primera vez que un celular se conecta, el TV muestra un cartel para
//   Permitir o Denegar. Si aceptás, el TV le da a ese celular un "token"
//   (una llave). Lo guardamos y las próximas veces entra directo.
// - Cada celular tiene su propio nombre y su propio token, así que el de Edu
//   y el de Mati pueden estar conectados al mismo tiempo.
// - Las teclas se mandan como mensajes JSON con el código de la tecla,
//   por ejemplo KEY_VOLUP.
// - Modo infrarrojo (TV de la pieza): las mismas teclas salen por el
//   emisor infrarrojo del celular (ver ir_blaster.dart), sin Wi-Fi.
//
// Desarrollado by Edujgl (Tumba)

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import 'ir_blaster.dart';
import 'settings_store.dart';

/// Estados posibles de la conexión.
enum TvState {
  sinConfigurar, // todavía no se eligió ningún TV
  desconectado,
  conectando,
  esperandoPermiso, // el TV muestra el cartel de Permitir
  conectado,
  despertando, // mandamos Wake-on-LAN y esperamos que prenda
  error,
  infrarrojo, // manejando el TV de la pieza por infrarrojo
}

/// Datos de un TV encontrado en la red.
class TvInfo {
  final String ip;
  final String name;
  final String model;
  final String mac;
  final bool tokenAuth;

  TvInfo({
    required this.ip,
    required this.name,
    required this.model,
    required this.mac,
    required this.tokenAuth,
  });
}

class SamsungTv extends ChangeNotifier {
  SamsungTv(this.store);

  final SettingsStore store;

  WebSocket? _socket;
  TvState state = TvState.desconectado;
  String message = '';
  Completer<bool>? _ready;

  /// Apps instaladas que informó el TV (nombre en minúsculas -> appId).
  final Map<String, String> installedApps = {};
  Completer<bool>? _launchAnswer;

  /// Emisor infrarrojo del celular, para el TV de la pieza.
  final IrBlaster ir = IrBlaster();
  bool _irOk = false;

  /// true si la app está manejando el TV de la pieza por infrarrojo.
  bool get irMode => store.tvMode == 'ir';

  bool get isReady =>
      irMode ? _irOk : state == TvState.conectado && _socket != null;

  /// Cambia de TV: el Crystal por Wi-Fi o el de la pieza por infrarrojo.
  Future<void> setIrMode(bool on) async {
    if (on == irMode) return;
    await store.setTvMode(on ? 'ir' : 'wifi');
    if (on) {
      await _closeSocket();
      await connect();
    } else {
      _irOk = false;
      _set(TvState.desconectado, '');
      if (store.tvIp.isNotEmpty) connect();
    }
  }

  // Prepara el modo infrarrojo: solo revisa que el celular tenga emisor.
  Future<bool> _connectIr() async {
    _irOk = await ir.hasEmitter();
    if (_irOk) {
      _set(TvState.infrarrojo, 'TV de la pieza · infrarrojo (apuntá al TV)');
    } else {
      _set(
        TvState.error,
        'Este celular no tiene emisor infrarrojo. El TV de la pieza se '
        'maneja desde el Redmi Note 10 Pro.',
      );
    }
    return _irOk;
  }

  // Manda una tecla por infrarrojo. KEY_HOME es Smart Hub.
  Future<bool> _sendIr(String key) async {
    final code = key == 'KEY_HOME' ? store.irHubCode : IrBlaster.keys[key];
    if (code == null) return false;
    if (!_irOk && !await _connectIr()) return false;
    final ok = await ir.sendSamsung(code);
    if (!ok) {
      _set(TvState.error, 'No pude mandar la señal infrarroja.');
    } else if (state != TvState.infrarrojo) {
      _set(TvState.infrarrojo, 'TV de la pieza · infrarrojo (apuntá al TV)');
    }
    return ok;
  }

  /// Prueba un número de tecla por infrarrojo (para buscar Smart Hub).
  Future<bool> sendIrCode(int code) async {
    if (IrBlaster.blockedCodes.contains(code)) return false;
    if (!_irOk && !await _connectIr()) return false;
    return ir.sendSamsung(code);
  }

  void _set(TvState s, String msg) {
    state = s;
    message = msg;
    notifyListeners();
  }

  // ---------------------------------------------------------------------
  // Conectar
  // ---------------------------------------------------------------------

  /// Conecta con un solo toque. Devuelve true si quedó listo para mandar
  /// teclas. Si es la primera vez, espera hasta 40 segundos a que aceptes
  /// en el TV.
  Future<bool> connect() async {
    if (irMode) return _connectIr();
    if (store.tvIp.isEmpty) {
      _set(TvState.sinConfigurar, 'Elegí tu TV en Configuración');
      return false;
    }
    if (isReady) return true;
    if (_ready != null && !_ready!.isCompleted) return _ready!.future;

    _ready = Completer<bool>();
    await _closeSocket();
    _set(TvState.conectando, 'Conectando con ${store.tvName}...');

    // Primero probamos el puerto seguro 8002 (el que usan los TV desde 2018).
    var ok = await _open(secure: true);
    // Si falla, probamos el 8001 por si es un modelo más viejo.
    if (!ok) ok = await _open(secure: false);

    if (!ok) {
      _set(
        TvState.desconectado,
        'No encuentro el TV. ¿Está prendido y en el mismo Wi-Fi?',
      );
      _finishReady(false);
    }
    return _ready!.future;
  }

  Future<bool> _open({required bool secure}) async {
    final nameB64 = base64Encode(utf8.encode(store.phoneName));
    final port = secure ? 8002 : 8001;
    final scheme = secure ? 'wss' : 'ws';
    var url =
        '$scheme://${store.tvIp}:$port/api/v2/channels/'
        'samsung.remote.control?name=${Uri.encodeQueryComponent(nameB64)}';
    if (secure && store.token.isNotEmpty) {
      url += '&token=${Uri.encodeQueryComponent(store.token)}';
    }

    // El TV usa un certificado propio que ningún celular reconoce, así que
    // lo aceptamos a mano. Es seguro porque solo hablamos con la IP de tu TV
    // dentro de tu casa.
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 4)
      ..badCertificateCallback = (cert, host, port) => true;

    try {
      final ws = await WebSocket.connect(
        url,
        customClient: client,
      ).timeout(const Duration(seconds: 5));
      ws.pingInterval = const Duration(seconds: 20);
      // Si mientras conectaba pasaste al TV de la pieza, cortamos acá.
      if (irMode) {
        try {
          await ws.close();
        } catch (_) {}
        _finishReady(false);
        return true;
      }
      _socket = ws;
      _set(
        TvState.esperandoPermiso,
        'Si el TV muestra un cartel, elegí Permitir',
      );

      ws.listen(
        _onMessage,
        onDone: () => _onClosed(ws),
        onError: (Object e) => _onClosed(ws),
        cancelOnError: true,
      );

      // Esperamos la respuesta del TV (puede tardar si tenés que aceptar).
      final myReady = _ready;
      Future.delayed(const Duration(seconds: 40), () {
        if (identical(myReady, _ready) &&
            !myReady!.isCompleted &&
            state == TvState.esperandoPermiso) {
          _set(
            TvState.error,
            'El TV no respondió. Probá de nuevo y mirá si aparece el cartel.',
          );
          _closeSocket();
          _finishReady(false);
        }
      });
      return true;
    } catch (e) {
      return false;
    }
  }

  void _onMessage(dynamic data) {
    Map<String, dynamic> msg;
    try {
      msg = jsonDecode(data as String) as Map<String, dynamic>;
    } catch (_) {
      return;
    }
    final event = msg['event'];

    if (event == 'ms.channel.connect') {
      // El TV aceptó este celular. Si manda un token nuevo, lo guardamos.
      final d = msg['data'];
      if (d is Map && d['token'] != null) {
        store.setToken(d['token'].toString());
      }
      if (irMode) return;
      _set(TvState.conectado, 'Conectado a ${store.tvName}');
      _finishReady(true);
      _requestInstalledApps();
    } else if (event == 'ed.installedApp.get') {
      // Lista de apps del TV: la guardamos para saber el código de cada una.
      final d = msg['data'];
      final list = d is Map ? d['data'] : null;
      if (list is List) {
        for (final app in list) {
          if (app is Map && app['name'] != null && app['appId'] != null) {
            installedApps[app['name'].toString().toLowerCase()] = app['appId']
                .toString();
          }
        }
      }
    } else if (event == 'ed.apps.launch') {
      // Respuesta del TV al pedido de abrir una app (200 = la abrió).
      final ok = msg['data'].toString() == '200';
      if (_launchAnswer != null && !_launchAnswer!.isCompleted) {
        _launchAnswer!.complete(ok);
      }
    } else if (event == 'ms.channel.unauthorized') {
      store.setToken('');
      _set(
        TvState.error,
        'El TV no dejó entrar a este celular. En el TV: Configuración > '
        'General > Administrador de dispositivos externos > Administrador '
        'de conexión de dispositivos > Lista de dispositivos, y permitilo.',
      );
      _closeSocket();
      _finishReady(false);
    } else if (event == 'ms.channel.timeOut') {
      _set(
        TvState.error,
        'Se pasó el tiempo para aceptar en el TV. Tocá Conectar de nuevo.',
      );
      _closeSocket();
      _finishReady(false);
    }
  }

  void _onClosed(WebSocket ws) {
    // Si es un socket viejo que cerramos nosotros, no hacemos nada.
    if (!identical(ws, _socket)) return;
    _socket = null;
    if (state == TvState.conectado || state == TvState.esperandoPermiso) {
      _set(TvState.desconectado, 'Se cortó la conexión. Tocá Conectar.');
    }
    _finishReady(false);
  }

  void _finishReady(bool value) {
    if (_ready != null && !_ready!.isCompleted) _ready!.complete(value);
  }

  Future<void> _closeSocket() async {
    final s = _socket;
    _socket = null;
    if (s != null) {
      try {
        await s.close();
      } catch (_) {}
    }
  }

  Future<void> disconnect() async {
    await _closeSocket();
    _set(TvState.desconectado, 'Desconectado');
  }

  // ---------------------------------------------------------------------
  // Mandar teclas
  // ---------------------------------------------------------------------

  /// Manda una tecla al TV (por ejemplo 'KEY_VOLUP').
  /// Si no está conectado, primero intenta conectar.
  Future<bool> sendKey(String key) async {
    if (irMode) return _sendIr(key);
    if (!isReady) {
      final ok = await connect();
      if (!ok) return false;
    }
    final payload = jsonEncode({
      'method': 'ms.remote.control',
      'params': {
        'Cmd': 'Click',
        'DataOfCmd': key,
        'Option': 'false',
        'TypeOfRemote': 'SendRemoteKey',
      },
    });
    final ws = _socket!;
    try {
      ws.add(payload);
      return true;
    } catch (_) {
      _onClosed(ws);
      return false;
    }
  }

  /// Mantiene apretada una tecla un rato, como dejar el dedo en el control
  /// original (por ejemplo Mudo, que abre los accesos de accesibilidad).
  Future<bool> holdKey(
    String key, {
    Duration time = const Duration(milliseconds: 2500),
  }) async {
    if (irMode) return _sendIr(key);
    if (!isReady && !await connect()) return false;
    String cmd(String c) => jsonEncode({
      'method': 'ms.remote.control',
      'params': {
        'Cmd': c,
        'DataOfCmd': key,
        'Option': 'false',
        'TypeOfRemote': 'SendRemoteKey',
      },
    });
    final ws = _socket!;
    try {
      ws.add(cmd('Press'));
      await Future.delayed(time);
      ws.add(cmd('Release'));
      return true;
    } catch (_) {
      _onClosed(ws);
      return false;
    }
  }

  /// Botón de encendido inteligente:
  /// - Si el TV responde, manda KEY_POWER (apaga o prende).
  /// - Si no responde y sabemos la MAC, lo despierta por Wake-on-LAN.
  Future<void> power() async {
    // TV de la pieza: el infrarrojo prende y apaga directo.
    if (irMode) {
      await _sendIr('KEY_POWER');
      return;
    }
    if (isReady) {
      await sendKey('KEY_POWER');
      return;
    }
    final ok = await connect();
    if (ok) {
      await sendKey('KEY_POWER');
      return;
    }
    if (store.tvMac.isEmpty) {
      _set(
        TvState.error,
        'El TV no responde y no sé su MAC para despertarlo. '
        'Volvé a buscarlo en Configuración con el TV prendido.',
      );
      return;
    }
    _set(TvState.despertando, 'Despertando el TV...');
    await wakeOnLan(store.tvMac, store.tvIp);
    // Le damos tiempo a que arranque la red del TV y reintentamos.
    for (var i = 0; i < 4; i++) {
      await Future.delayed(const Duration(seconds: 3));
      if (await connect()) return;
    }
    _set(
      TvState.error,
      'No prendió. Revisá en el TV: Configuración > General > Red > '
      'Configuración experta > Encender con dispositivo móvil.',
    );
  }

  // ---------------------------------------------------------------------
  // Abrir apps (Netflix, YouTube, etc.)
  // ---------------------------------------------------------------------

  void _requestInstalledApps() {
    try {
      _socket?.add(
        jsonEncode({
          'method': 'ms.channel.emit',
          'params': {'event': 'ed.installedApp.get', 'to': 'host'},
        }),
      );
    } catch (_) {}
  }

  /// Abre una app en el TV.
  /// [name] es como se llama en el TV (por ejemplo 'Netflix').
  /// [knownIds] son los códigos conocidos de esa app en TVs Samsung, por si
  /// el TV no nos pasó su lista de apps.
  Future<bool> launchApp(String name, List<String> knownIds) async {
    // El TV de la pieza no abre apps por infrarrojo: abrimos Smart Hub y
    // la app se elige con las flechas.
    if (irMode) {
      final ok = await _sendIr('KEY_HOME');
      if (ok) {
        message = 'Abrí Smart Hub: elegí $name con las flechas y OK.';
        notifyListeners();
      }
      return ok;
    }
    if (!isReady && !await connect()) return false;

    // Si el TV nos dijo el código de la app, usamos ese primero.
    final ids = <String>[];
    // (nombre exacto, para no abrir YouTube Kids en vez de YouTube).
    final exact = installedApps[name.toLowerCase()];
    if (exact != null) ids.add(exact);
    for (final id in knownIds) {
      if (!ids.contains(id)) ids.add(id);
    }

    for (final id in ids) {
      // Camino 1: por la misma conexión del control.
      _launchAnswer = Completer<bool>();
      try {
        _socket?.add(
          jsonEncode({
            'method': 'ms.channel.emit',
            'params': {
              'event': 'ed.apps.launch',
              'to': 'host',
              'data': {'appId': id, 'action_type': 'DEEP_LINK'},
            },
          }),
        );
      } catch (_) {}
      final ok = await _launchAnswer!.future.timeout(
        const Duration(milliseconds: 1500),
        onTimeout: () => false,
      );
      if (ok) return true;

      // Camino 2: pedido web al puerto 8001 (anda en varios modelos).
      if (await _launchByHttp(id)) return true;
    }
    message = 'No pude abrir $name. ¿Está instalada en el TV?';
    notifyListeners();
    return false;
  }

  Future<bool> _launchByHttp(String appId) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 2);
    try {
      final req = await client
          .postUrl(
            Uri.parse('http://${store.tvIp}:8001/api/v2/applications/$appId'),
          )
          .timeout(const Duration(seconds: 2));
      final res = await req.close().timeout(const Duration(seconds: 3));
      await res.drain<void>();
      return res.statusCode == 200;
    } catch (_) {
      return false;
    } finally {
      client.close(force: true);
    }
  }

  // ---------------------------------------------------------------------
  // Herramientas estáticas: info, búsqueda y Wake-on-LAN
  // ---------------------------------------------------------------------

  /// Pide al TV sus datos (nombre, modelo, MAC) en http://IP:8001/api/v2/
  static Future<TvInfo?> fetchInfo(
    String ip, {
    Duration timeout = const Duration(seconds: 3),
  }) async {
    final client = HttpClient()..connectionTimeout = timeout;
    try {
      final req = await client
          .getUrl(Uri.parse('http://$ip:8001/api/v2/'))
          .timeout(timeout);
      final res = await req.close().timeout(timeout);
      if (res.statusCode != 200) return null;
      final body = await res.transform(utf8.decoder).join().timeout(timeout);
      final j = jsonDecode(body) as Map<String, dynamic>;
      final d = (j['device'] as Map?) ?? {};
      return TvInfo(
        ip: ip,
        name: (d['name'] ?? j['name'] ?? 'Samsung TV').toString(),
        model: (d['modelName'] ?? '').toString(),
        mac: (d['wifiMac'] ?? '').toString(),
        tokenAuth: d['TokenAuthSupport'].toString() == 'true',
      );
    } catch (_) {
      return null;
    } finally {
      client.close(force: true);
    }
  }

  /// Busca TVs Samsung en la red de casa.
  /// 1) Pregunta por SSDP (el "¿hay alguien?" de la red).
  /// 2) Si nadie contesta, prueba una por una las IP de tu red.
  static Future<List<TvInfo>> discover() async {
    final ips = <String>{};

    try {
      final socket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);
      socket.broadcastEnabled = true;
      socket.listen((event) {
        if (event == RawSocketEvent.read) {
          final dg = socket.receive();
          if (dg == null) return;
          final text = utf8.decode(dg.data, allowMalformed: true);
          if (text.toLowerCase().contains('samsung')) {
            ips.add(dg.address.address);
          }
        }
      });
      const targets = [
        'urn:samsung.com:device:RemoteControlReceiver:1',
        'urn:dial-multiscreen-org:service:dial:1',
      ];
      for (var round = 0; round < 2; round++) {
        for (final st in targets) {
          final msg =
              'M-SEARCH * HTTP/1.1\r\n'
              'HOST: 239.255.255.250:1900\r\n'
              'MAN: "ssdp:discover"\r\n'
              'MX: 2\r\n'
              'ST: $st\r\n\r\n';
          socket.send(
            utf8.encode(msg),
            InternetAddress('239.255.255.250'),
            1900,
          );
        }
        await Future.delayed(const Duration(milliseconds: 1500));
      }
      socket.close();
    } catch (_) {}

    final found = <TvInfo>[];
    for (final ip in ips) {
      final info = await fetchInfo(ip);
      if (info != null) found.add(info);
    }
    if (found.isNotEmpty) return found;

    // Plan B: barrido de la red (x.x.x.1 a x.x.x.254).
    return _scanSubnet();
  }

  static Future<List<TvInfo>> _scanSubnet() async {
    final prefixes = <String>{};
    try {
      final ifaces = await NetworkInterface.list(
        type: InternetAddressType.IPv4,
        includeLoopback: false,
      );
      for (final i in ifaces) {
        for (final a in i.addresses) {
          final parts = a.address.split('.');
          if (parts.length == 4) {
            prefixes.add('${parts[0]}.${parts[1]}.${parts[2]}');
          }
        }
      }
    } catch (_) {}

    final found = <TvInfo>[];
    for (final prefix in prefixes) {
      // De a 32 a la vez para no saturar el celular.
      for (var start = 1; start < 255; start += 32) {
        final batch = <Future<TvInfo?>>[];
        for (var n = start; n < start + 32 && n < 255; n++) {
          batch.add(
            fetchInfo('$prefix.$n', timeout: const Duration(milliseconds: 800)),
          );
        }
        final results = await Future.wait(batch);
        found.addAll(results.whereType<TvInfo>());
      }
    }
    return found;
  }

  /// Manda el "paquete mágico" de Wake-on-LAN para prender el TV
  /// cuando está totalmente apagado (necesita la MAC del TV).
  static Future<void> wakeOnLan(String mac, String ip) async {
    final hex = mac.replaceAll(RegExp(r'[^0-9a-fA-F]'), '');
    if (hex.length != 12) return;
    final macBytes = <int>[
      for (var i = 0; i < 12; i += 2)
        int.parse(hex.substring(i, i + 2), radix: 16),
    ];
    final packet = <int>[
      ...List.filled(6, 0xFF),
      for (var i = 0; i < 16; i++) ...macBytes,
    ];

    final targets = <String>{'255.255.255.255'};
    final parts = ip.split('.');
    if (parts.length == 4) {
      targets.add('${parts[0]}.${parts[1]}.${parts[2]}.255');
    }

    try {
      final socket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);
      socket.broadcastEnabled = true;
      for (var r = 0; r < 3; r++) {
        for (final t in targets) {
          socket.send(packet, InternetAddress(t), 9);
          socket.send(packet, InternetAddress(t), 7);
        }
        await Future.delayed(const Duration(milliseconds: 200));
      }
      socket.close();
    } catch (_) {}
  }
}
