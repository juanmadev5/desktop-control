import 'package:desktop_control/domain/models/control_exception.dart';
import 'package:flutter_test/flutter_test.dart';

Matcher throwsControlException(ControlErrorCode code) => throwsA(
  isA<ControlException>().having((exception) => exception.code, 'code', code),
);
