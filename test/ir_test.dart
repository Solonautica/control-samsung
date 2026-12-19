import 'package:flutter_test/flutter_test.dart';
import 'package:control_samsung/ir_blaster.dart';

int decode(List<int> p) {
  // Arma el valor como lo escriben las listas (E0E040BF): bits en orden de salida.
  var v = 0;
  for (var i = 0; i < 32; i++) {
    final off = p[3 + i * 2];
    v = (v << 1) | (off > 1000 ? 1 : 0);
  }
  return v;
}

void main() {
  test('códigos Samsung conocidos', () {
    String h(int c) => decode(IrBlaster.samsungPattern(c)).toRadixString(16).toUpperCase();
    expect(h(2), 'E0E040BF'); // power
    expect(h(104), 'E0E016E9'); // enter
    expect(h(88), 'E0E01AE5'); // return
    expect(h(45), 'E0E0B44B'); // exit
    expect(h(96), 'E0E006F9'); // up
    expect(h(97), 'E0E08679'); // down
    expect(h(101), 'E0E0A659'); // left
    expect(h(98), 'E0E046B9'); // right
    expect(h(1), 'E0E0807F'); // source
    expect(h(121), 'E0E09E61'); // smart hub
    final p = IrBlaster.samsungPattern(2);
    expect(p.length, 67);
    expect(p.reduce((a, b) => a + b) < 100000, true);
  });
}
