import 'dart:convert';

import '../../domain/models/control_exception.dart';

/// Reads what the application saved earlier. Damaged content is reported and
/// never replaced, so that nothing is lost without the user knowing.
abstract final class StoredContent {
  static const ControlException damaged = ControlException(
    ControlErrorCode.storedDataDamaged,
    'The stored data is damaged',
  );

  static Object? decode(String stored) {
    try {
      return jsonDecode(stored);
    } on FormatException {
      throw damaged;
    }
  }
}
