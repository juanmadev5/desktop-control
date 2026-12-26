import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

abstract final class SecureRandom {
  static final Random _random = Random.secure();
  static const int _byteRange = 256;

  static Uint8List bytes(int length) => Uint8List.fromList(
    List.generate(length, (_) => _random.nextInt(_byteRange)),
  );

  static String token(int byteLength) =>
      base64Url.encode(bytes(byteLength)).replaceAll('=', '');
}
