import 'dart:convert';
import 'dart:typed_data';

/// The subset of ASN.1 DER needed to assemble an X.509 certificate.
abstract final class DerEncoder {
  static const int _integerTag = 0x02;
  static const int _bitStringTag = 0x03;
  static const int _utf8StringTag = 0x0C;
  static const int _generalizedTimeTag = 0x18;
  static const int _sequenceTag = 0x30;
  static const int _setTag = 0x31;
  static const int _signBit = 0x80;
  static const int _longLengthFlag = 0x80;
  static const int _bitsPerByte = 8;
  static const int _byteMask = 0xFF;

  static Uint8List sequence(List<Uint8List> elements) =>
      _tagged(_sequenceTag, _concatenate(elements));

  static Uint8List setOf(Uint8List element) => _tagged(_setTag, element);

  static Uint8List utf8String(String text) =>
      _tagged(_utf8StringTag, utf8.encode(text));

  static Uint8List bitString(List<int> content) =>
      _tagged(_bitStringTag, [0, ...content]);

  static Uint8List unsignedInteger(List<int> bigEndianBytes) {
    final significantBytes = bigEndianBytes
        .skipWhile((byte) => byte == 0)
        .toList();
    final needsPadding =
        significantBytes.isEmpty || significantBytes.first >= _signBit;
    return _tagged(_integerTag, [if (needsPadding) 0, ...significantBytes]);
  }

  static Uint8List generalizedTime(DateTime moment) {
    final digits = moment.toUtc().toIso8601String().replaceAll(
      RegExp('[-:T]'),
      '',
    );
    const secondsPrecisionLength = 14;
    return _tagged(
      _generalizedTimeTag,
      ascii.encode('${digits.substring(0, secondsPrecisionLength)}Z'),
    );
  }

  static Uint8List _tagged(int tag, List<int> content) =>
      Uint8List.fromList([tag, ..._length(content.length), ...content]);

  static List<int> _length(int length) {
    if (length < _longLengthFlag) return [length];
    final lengthBytes = <int>[];
    for (var remaining = length; remaining > 0; remaining >>= _bitsPerByte) {
      lengthBytes.insert(0, remaining & _byteMask);
    }
    return [_longLengthFlag | lengthBytes.length, ...lengthBytes];
  }

  static Uint8List _concatenate(List<Uint8List> elements) =>
      Uint8List.fromList([for (final element in elements) ...element]);
}
