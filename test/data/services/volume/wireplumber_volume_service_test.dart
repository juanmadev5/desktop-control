import 'package:desktop_control/data/services/volume/volume_command.dart';
import 'package:desktop_control/data/services/volume/wireplumber_volume_service.dart';
import 'package:desktop_control/domain/models/control_exception.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../support/matchers.dart';

class _MockVolumeCommand extends Mock implements VolumeCommand {}

void main() {
  late _MockVolumeCommand command;
  late WirePlumberVolumeService service;

  setUp(() {
    command = _MockVolumeCommand();
    service = WirePlumberVolumeService(command);
  });

  void answer(String output) =>
      when(() => command.run(any())).thenAnswer((_) async => output);

  test('given a volume when reading it then it is a percentage', () async {
    answer('Volume: 0.29\n');

    final volume = await service.readVolume();

    expect(volume.level, 29);
    expect(volume.isMuted, isFalse);
  });

  test('given a muted output when reading it then it is muted', () async {
    answer('Volume: 0.40 [MUTED]\n');

    final volume = await service.readVolume();

    expect(volume.level, 40);
    expect(volume.isMuted, isTrue);
  });

  test('given an amplified volume when reading it then it is the '
      'maximum', () async {
    answer('Volume: 1.35\n');

    final volume = await service.readVolume();

    expect(volume.level, 100);
  });

  test('given an unknown answer when reading it then it fails', () async {
    answer('');

    await expectLater(
      service.readVolume(),
      throwsControlException(ControlErrorCode.volumeUnavailable),
    );
  });

  test('given a level when setting it then it is sent as a '
      'percentage', () async {
    answer('');

    await service.setLevel(55);

    verify(() => command.run(['set-volume', '@DEFAULT_AUDIO_SINK@', '55%']));
  });
}
