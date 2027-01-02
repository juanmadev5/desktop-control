import 'dart:io';

import '../../../domain/models/control_exception.dart';

/// A program that controls the volume from the command line.
class VolumeCommand {
  const VolumeCommand(this._executable);

  static const Map<String, String> _untranslatedOutput = {'LC_ALL': 'C'};

  final String _executable;

  /// Returns what the program writes. Throws a [ControlException] when it fails
  /// or is not installed.
  Future<String> run(List<String> arguments) async {
    final ProcessResult processResult;
    try {
      processResult = await Process.run(
        _executable,
        arguments,
        environment: _untranslatedOutput,
      );
    } on ProcessException {
      throw ControlException(
        ControlErrorCode.volumeUnavailable,
        '$_executable could not be started',
      );
    }
    if (processResult.exitCode != 0) {
      throw ControlException(
        ControlErrorCode.volumeUnavailable,
        '$_executable ${arguments.first} exited with ${processResult.exitCode}',
      );
    }
    return processResult.stdout as String;
  }
}
