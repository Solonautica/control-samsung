// Prueba mínima: verifica que la lista de skins esté bien armada.
// Desarrollado by Edujgl (Tumba)

import 'package:flutter_test/flutter_test.dart';

import 'package:control_samsung/skins.dart';

void main() {
  test('Las skins tienen id distinto', () {
    final ids = skins.map((s) => s.id).toSet();
    expect(ids.length, skins.length);
  });
}
