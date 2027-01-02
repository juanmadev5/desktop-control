@TestOn('linux')
library;

import 'package:desktop_control/data/services/linux/keysym.dart';
import 'package:desktop_control/data/services/wayland/keyboard_layout.dart';
import 'package:desktop_control/domain/models/keyboard_key.dart';
import 'package:flutter_test/flutter_test.dart';

// The numbers the kernel gives to the keys.
const int _shift = 42;
// The one XKB reserves for AltGr, which no keyboard has.
const int _altGr = 84;
const int _digit2 = 3;
const int _n = 49;
const int _a = 30;
const int _v = 47;
const int _control = 29;
const int _enter = 28;

KeyboardLayout? _load(String layout) => KeyboardLayout.load((
  model: 'pc105+inet',
  layout: layout,
  variant: '',
  options: '',
), 'en_US.UTF-8');

void main() {
  test('given the American layout when typing then capitals use Shift', () {
    expect(_load('us')!.chordsOf('nN\n'), [
      [_n],
      [_shift, _n],
      [_enter],
    ]);
  });

  test('given the Latin American layout when typing then signs may use '
      'AltGr', () {
    expect(_load('latam')!.chordsOf('@'), [
      [_altGr, _digit2],
    ]);
  });

  test('given a layout with dead keys when typing an accent then the dead key '
      'goes first', () {
    final chords = _load('latam')!.chordsOf('á')!;

    expect(chords, hasLength(2));
    expect(chords.last, [_a]);
  });

  test('given Spanish layouts when typing Spanish then nothing is '
      'missing', () {
    const text = '¡Ñandú, cigüeña y ¿qué? 100% {[~^`\\|@#]}';

    expect(_load('latam')!.chordsOf(text), isNotNull);
    expect(_load('es')!.chordsOf(text), isNotNull);
  });

  test('given characters the layout lacks when typing then there are no '
      'chords', () {
    expect(_load('us')!.chordsOf('mañana'), isNull);
    expect(_load('latam')!.chordsOf('hola 😀'), isNull);
  });

  test('given a shortcut when looking it up then it has its keys', () {
    final layout = _load('latam')!;

    expect(layout.chordOf(Keysym.ofModifier(KeyModifier.control)), [_control]);
    expect(layout.chordOf(Keysym.ofKey(KeyboardKey.v)), [_v]);
    for (final key in KeyboardKey.values) {
      expect(layout.chordOf(Keysym.ofKey(key)), isNotNull, reason: key.name);
    }
  });

  test('given an unknown layout when loading it then there is none', () {
    expect(_load('not-a-layout'), isNull);
  });
}
