@TestOn('linux')
library;

import 'package:desktop_control/data/services/text_input/wayland_text_input_service.dart';
import 'package:desktop_control/data/services/wayland/keyboard_layout.dart';
import 'package:desktop_control/data/services/wayland/keyboard_layout_service.dart';
import 'package:desktop_control/data/services/wayland/remote_desktop_session.dart';
import 'package:desktop_control/domain/models/control_exception.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockSession extends Mock implements RemoteDesktopSession {}

class _MockLayouts extends Mock implements KeyboardLayoutService {}

const ControlErrorCode _failureCode = ControlErrorCode.textInputUnavailable;

void main() {
  late _MockSession session;
  late WaylandTextInputService service;

  setUp(() {
    session = _MockSession();
    final layouts = _MockLayouts();
    final american = KeyboardLayout.load((
      model: 'pc105+inet',
      layout: 'us',
      variant: '',
      options: '',
    ), 'en_US.UTF-8')!;
    when(() => layouts.readActive(_failureCode))
        .thenAnswer((_) async => american);
    when(() => session.pressChord(any(), _failureCode))
        .thenAnswer((_) async {});
    when(() => session.pasteText(any(), any(), _failureCode))
        .thenAnswer((_) async {});
    service = WaylandTextInputService(session, layouts);
  });

  test('given a text the layout can write when typing it then the clipboard '
      'is left alone', () async {
    await service.typeText('ab');

    verify(() => session.pressChord([30], _failureCode));
    verify(() => session.pressChord([48], _failureCode));
    verifyNever(() => session.pasteText(any(), any(), _failureCode));
  });

  test('given a character the layout lacks when typing then the whole text is '
      'pasted', () async {
    await service.typeText('mañana');

    verify(() => session.pasteText('mañana', [29, 47], _failureCode));
    verifyNever(() => session.pressChord(any(), _failureCode));
  });
}
