import 'dart:convert';

import 'package:desktop_control/data/models/remote_command_codec.dart';
import 'package:desktop_control/domain/models/control_exception.dart';
import 'package:desktop_control/domain/models/keyboard_key.dart';
import 'package:desktop_control/domain/models/remote_command.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/matchers.dart';

void main() {
  group('given an encoded text command', () {
    test('when it is decoded then the text is preserved', () {
      // Given
      final encoded = RemoteCommandCodec.encode(TypeTextCommand('ñ 😀\n\t'));

      // When
      final decoded = RemoteCommandCodec.decode(encoded);

      // Then
      expect((decoded as TypeTextCommand).text, 'ñ 😀\n\t');
    });
  });

  group('given every key', () {
    for (final key in KeyboardKey.values) {
      test('when ${key.name} is sent then it is preserved', () {
        // Given
        final encoded = jsonDecode(
          jsonEncode(
            RemoteCommandCodec.encode(
              PressKeysCommand(KeyModifier.values.toSet(), key),
            ),
          ),
        );

        // When
        final decoded = RemoteCommandCodec.decode(encoded) as PressKeysCommand;

        // Then
        expect(decoded.key, key);
        expect(decoded.modifiers, KeyModifier.values.toSet());
      });
    }

    test('when only a modifier is sent then there is no key', () {
      // Given
      final encoded = RemoteCommandCodec.encode(
        PressKeysCommand(const {KeyModifier.meta}),
      );

      // When
      final decoded = RemoteCommandCodec.decode(encoded) as PressKeysCommand;

      // Then
      expect(decoded.key, isNull);
      expect(decoded.modifiers, {KeyModifier.meta});
    });
  });

  group('given an invalid payload', () {
    final payloadByCase = <String, Object?>{
      'no payload': null,
      'an unknown type': {'type': 'runShell', 'text': 'ls'},
      'a missing level': {'type': 'setVolume'},
      'a level of the wrong type': {'type': 'setVolume', 'level': '50'},
      'a level above the maximum': {'type': 'setVolume', 'level': 101},
      'a negative level': {'type': 'setVolume', 'level': -1},
      'a volume change out of range': {'type': 'changeVolume', 'delta': -101},
      'an unknown button': {'type': 'clickPointer', 'button': 'side'},
      'a missing button': {'type': 'clickPointer'},
      'a movement out of range': {
        'type': 'movePointer',
        'deltaX': MovePointerCommand.maxDelta + 1,
        'deltaY': 0,
      },
      'a scroll out of range': {
        'type': 'scrollPointer',
        'notches': -ScrollPointerCommand.maxNotches - 1,
      },
      'a fractional movement': {
        'type': 'movePointer',
        'deltaX': 0.5,
        'deltaY': 0,
      },
      'no keys': {'type': 'pressKeys', 'modifiers': <Object?>[]},
      'missing modifiers': {'type': 'pressKeys', 'key': 'a'},
      'an unknown key': {
        'type': 'pressKeys',
        'modifiers': <Object?>[],
        'key': 'power',
      },
      'an unknown modifier': {
        'type': 'pressKeys',
        'modifiers': ['hyper'],
        'key': 'a',
      },
      'an unknown browser action': {
        'type': 'controlBrowser',
        'action': 'downloadFile',
      },
      'an action the site lacks': {
        'type': 'controlVideo',
        'site': 'netflix',
        'action': 'slower',
      },
      'an unknown site': {
        'type': 'controlVideo',
        'site': 'example',
        'action': 'playPause',
      },
      'a blank address': {'type': 'openInBrowser', 'address': '  '},
      'an address with a line break': {
        'type': 'openInBrowser',
        'address': 'a.com\nb.com',
      },
      'an empty text': {'type': 'typeText', 'text': ''},
      'an escape character': {'type': 'typeText', 'text': '\u001b[A'},
      'a lone surrogate': {'type': 'typeText', 'text': '\ud800'},
      'a text that is too long': {
        'type': 'typeText',
        'text': 'a' * (TypeTextCommand.maxLength + 1),
      },
    };
    payloadByCase.forEach((description, payload) {
      test('when it has $description then it is rejected', () {
        // When
        RemoteCommand act() => RemoteCommandCodec.decode(payload);

        // Then
        expect(act, throwsControlException(ControlErrorCode.invalidCommand));
      });
    });
  });
}
