import 'package:desktop_control/data/repositories/pointer_preferences_repository.dart';
import 'package:desktop_control/domain/models/pointer_preferences.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/in_memory_secure_storage.dart';

void main() {
  test('given saved preferences when restarting then they are kept', () async {
    // Given
    final storage = InMemorySecureStorage();
    final preferences = PointerPreferences(sensitivity: 150, acceleration: 0);
    await StoredPointerPreferencesRepository(storage).save(preferences);
    final sut = StoredPointerPreferencesRepository(storage);

    // When
    await sut.load();

    // Then
    expect(sut.preferences, preferences);
  });

  test('given nothing saved when loading then defaults apply', () async {
    // Given
    final sut = StoredPointerPreferencesRepository(InMemorySecureStorage());

    // When
    await sut.load();

    // Then
    expect(sut.preferences, PointerPreferences());
  });
}
