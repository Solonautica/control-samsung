// setup_screen.dart
// Configuración: nombre de este celular, buscar el TV en la red o poner
// la IP a mano, el TV de la pieza (infrarrojo) y la pantalla "Acerca de".
//
// Desarrollado by Edujgl (Tumba)

import 'package:flutter/material.dart';

import '../ir_blaster.dart';
import '../samsung_tv.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key, required this.tv});

  final SamsungTv tv;

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _ipCtrl;
  bool _searching = false;
  bool _saving = false;
  List<TvInfo> _found = [];
  String _note = '';

  // TV de la pieza (infrarrojo).
  late int _hubCode;
  late final Future<bool> _hasIr;
  String _irNote = '';

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.tv.store.phoneName);
    _ipCtrl = TextEditingController(text: widget.tv.store.tvIp);
    _hubCode = widget.tv.store.irHubCode;
    _hasIr = widget.tv.ir.hasEmitter();
  }

  // Cambia el número de Smart Hub de a uno, salteando los bloqueados.
  void _stepHub(int delta) {
    var next = _hubCode;
    do {
      next = (next + delta) % 256;
      if (next < 0) next += 256;
    } while (IrBlaster.blockedCodes.contains(next));
    setState(() {
      _hubCode = next;
      _irNote = '';
    });
  }

  Future<void> _testHub() async {
    final ok = await widget.tv.sendIrCode(_hubCode);
    await widget.tv.store.setIrHubCode(_hubCode);
    if (!mounted) return;
    setState(() {
      _irNote = ok
          ? 'Mandé el $_hubCode y quedó guardado para SMART HUB. Si el TV '
                'no abrió Smart Hub, probá otro número. Si abrió otro menú, '
                'cerralo con SALIR.'
          : 'No pude mandar la señal. ¿Este celular tiene emisor infrarrojo?';
    });
  }

  Future<void> _resetHub() async {
    await widget.tv.store.setIrHubCode(IrBlaster.defaultHubCode);
    setState(() {
      _hubCode = IrBlaster.defaultHubCode;
      _irNote = 'Volví al ${IrBlaster.defaultHubCode}, el de fábrica.';
    });
  }

  Future<void> _testPower() async {
    final ok = await widget.tv.sendIrCode(IrBlaster.keys['KEY_POWER']!);
    if (!mounted) return;
    setState(() {
      _irNote = ok
          ? 'Mandé encendido. Si el TV no respondió, acercate y apuntá '
                'la parte de arriba del celular al TV.'
          : 'No pude mandar la señal. ¿Este celular tiene emisor infrarrojo?';
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ipCtrl.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    setState(() {
      _searching = true;
      _found = [];
      _note = 'Buscando TVs Samsung en tu Wi-Fi...';
    });
    final list = await SamsungTv.discover();
    if (!mounted) return;
    setState(() {
      _searching = false;
      _found = list;
      _note = list.isEmpty
          ? 'No encontré ningún TV. Fijate que esté prendido y en el mismo '
                'Wi-Fi, o poné la IP a mano (en el TV: Configuración > General > '
                'Red > Estado de red).'
          : 'Tocá tu TV para elegirlo.';
    });
  }

  Future<void> _choose(TvInfo info) async {
    await _savePhoneName();
    await widget.tv.store.setTv(
      ip: info.ip,
      name: info.name,
      model: info.model,
      mac: info.mac,
    );
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  Future<void> _useManualIp() async {
    final ip = _ipCtrl.text.trim();
    if (!RegExp(r'^\d{1,3}(\.\d{1,3}){3}$').hasMatch(ip)) {
      setState(() => _note = 'Esa IP no parece válida. Ejemplo: 192.168.1.45');
      return;
    }
    setState(() {
      _saving = true;
      _note = 'Probando $ip...';
    });
    final info = await SamsungTv.fetchInfo(ip);
    if (!mounted) return;
    setState(() => _saving = false);
    if (info != null) {
      await _choose(info);
    } else {
      // Guardamos igual: puede que el TV esté apagado ahora.
      await _savePhoneName();
      await widget.tv.store.setTv(
        ip: ip,
        name: 'TV Samsung',
        model: '',
        mac: '',
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Guardé la IP, pero el TV no respondió. Cuando esté '
            'prendido, buscalo de nuevo para que la app aprenda a '
            'despertarlo.',
          ),
        ),
      );
      Navigator.of(context).pop(true);
    }
  }

  Future<void> _savePhoneName() async {
    final name = _nameCtrl.text.trim();
    if (name.isNotEmpty) await widget.tv.store.setPhoneName(name);
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.tv.store;
    return Scaffold(
      appBar: AppBar(title: const Text('Configuración')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Nombre de este celular',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          const Text(
            'Así lo vas a ver en el TV. Poné uno distinto en cada celular, '
            'por ejemplo "Control de Edu" y "Control de Mati".',
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _nameCtrl,
            decoration: const InputDecoration(border: OutlineInputBorder()),
          ),
          const SizedBox(height: 24),
          Text('Tu TV', style: Theme.of(context).textTheme.titleMedium),
          if (store.tvIp.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              'Ahora: ${store.tvName} (${store.tvIp})'
              '${store.tvModel.isNotEmpty ? ' · ${store.tvModel}' : ''}',
            ),
            Text(
              store.token.isNotEmpty
                  ? 'Este celular ya fue aceptado por el TV.'
                  : 'Este celular todavía no fue aceptado por el TV.',
            ),
          ],
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _searching ? null : _search,
            icon: _searching
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.search),
            label: const Text('Buscar TV en mi Wi-Fi'),
          ),
          if (_note.isNotEmpty) ...[const SizedBox(height: 8), Text(_note)],
          for (final tv in _found)
            Card(
              child: ListTile(
                leading: const Icon(Icons.tv),
                title: Text(tv.name),
                subtitle: Text('${tv.ip}  ${tv.model}'),
                onTap: () => _choose(tv),
              ),
            ),
          const SizedBox(height: 24),
          Text(
            'O poné la IP a mano',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _ipCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: '192.168.1.45',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: _saving ? null : _useManualIp,
                child: const Text('Usar'),
              ),
            ],
          ),
          const SizedBox(height: 32),
          const Divider(),
          const SizedBox(height: 12),
          Text(
            'TV de la pieza (infrarrojo)',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          const Text(
            'Para el Samsung serie J de la pieza. Se elige con el botón '
            'CRYSTAL / PIEZA del control. El celular tiene que apuntar al '
            'TV, como un control común.',
          ),
          const SizedBox(height: 8),
          FutureBuilder<bool>(
            future: _hasIr,
            builder: (context, snap) => Text(
              snap.data == null
                  ? 'Revisando el emisor infrarrojo...'
                  : snap.data!
                  ? 'Este celular tiene emisor infrarrojo.'
                  : 'Este celular no tiene emisor infrarrojo.',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 12),
          const Text('Número de la tecla SMART HUB (de fábrica, 121):'),
          const SizedBox(height: 8),
          Row(
            children: [
              IconButton.outlined(
                onPressed: () => _stepHub(-1),
                icon: const Icon(Icons.remove),
              ),
              SizedBox(
                width: 64,
                child: Text(
                  '$_hubCode',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              IconButton.outlined(
                onPressed: () => _stepHub(1),
                icon: const Icon(Icons.add),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: _testHub,
                  child: const Text('Probar'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _resetHub,
                  child: const Text('Volver al 121'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _testPower,
                  icon: const Icon(Icons.power_settings_new),
                  label: const Text('Probar encendido'),
                ),
              ),
            ],
          ),
          if (_irNote.isNotEmpty) ...[const SizedBox(height: 8), Text(_irNote)],
          const SizedBox(height: 24),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('Acerca de'),
            onTap: () => showAboutDialog(
              context: context,
              applicationName: 'Control Samsung',
              applicationVersion: '22.0.0',
              applicationIcon: const Icon(Icons.settings_remote, size: 40),
              children: const [
                Text('Control remoto por Wi-Fi para TV Samsung.'),
                SizedBox(height: 8),
                Text('Desarrollado by Edujgl (Tumba)'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
