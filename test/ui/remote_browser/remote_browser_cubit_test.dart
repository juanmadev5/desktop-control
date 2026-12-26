import 'package:desktop_control/data/repositories/remote_desktop_repository.dart';
import 'package:desktop_control/domain/models/browser_action.dart';
import 'package:desktop_control/domain/models/control_exception.dart';
import 'package:desktop_control/domain/models/remote_command.dart';
import 'package:desktop_control/ui/remote_browser/view_models/remote_browser_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRemoteDesktop extends Mock implements RemoteDesktopRepository {}

void main() {
  late _MockRemoteDesktop remoteDesktop;
  late RemoteBrowserCubit sut;

  setUpAll(() => registerFallbackValue(const ReadVolumeCommand()));

  setUp(() {
    remoteDesktop = _MockRemoteDesktop();
    sut = RemoteBrowserCubit(remoteDesktop);
  });

  tearDown(() => sut.close());

  test(
    'given an open browser when opening an address then it succeeds',
    () async {
      // Given
      when(() => remoteDesktop.send(any())).thenAnswer((_) async => null);

      // When
      final wasOpened = await sut.open('example.com');

      // Then
      expect(wasOpened, isTrue);
      expect(sut.state.isOpening, isFalse);
    },
  );

  test('given no open browser when using it then it is reported', () async {
    // Given
    when(() => remoteDesktop.send(any())).thenThrow(
      const ControlException(ControlErrorCode.browserUnavailable, 'none'),
    );

    // When
    await sut.run(BrowserAction.reload);
    final failureAfterAction = sut.state.failure;
    final wasOpened = await sut.open('example.com');

    // Then
    expect(failureAfterAction, ControlErrorCode.browserUnavailable);
    expect(wasOpened, isFalse);
    expect(sut.state.failure, ControlErrorCode.browserUnavailable);
    expect(sut.state.isOpening, isFalse);
  });
}
