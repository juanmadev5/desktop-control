import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as crypto;
import 'package:webcrypto/webcrypto.dart';

import '../../../core/secure_random.dart';
import '../../../domain/models/host_identity.dart';
import 'der_encoder.dart';

abstract interface class CertificateService {
  Future<HostIdentity> generateIdentity();
}

/// Creates a self-signed P-256 certificate. Clients trust it by fingerprint,
/// so neither its subject nor its issuer carries any meaning.
class SelfSignedCertificateService implements CertificateService {
  const SelfSignedCertificateService();

  static const String _commonName = 'Desktop Control';
  static const int _serialLength = 16;
  static const int _signatureHalfLength = 32;
  static const int _pemLineLength = 64;
  static const Duration _validity = Duration(days: 3650);
  static const Duration _clockSkewTolerance = Duration(days: 1);

  static final Uint8List _ecdsaWithSha256 = Uint8List.fromList([
    0x06, 0x08, 0x2A, 0x86, 0x48, 0xCE, 0x3D, 0x04, 0x03, 0x02, //
  ]);
  static final Uint8List _commonNameType = Uint8List.fromList([
    0x06, 0x03, 0x55, 0x04, 0x03, //
  ]);

  @override
  Future<HostIdentity> generateIdentity() async {
    final keyPair = await EcdsaPrivateKey.generateKey(EllipticCurve.p256);
    final now = DateTime.now();
    final algorithm = DerEncoder.sequence([_ecdsaWithSha256]);
    final name = DerEncoder.sequence([
      DerEncoder.setOf(
        DerEncoder.sequence([
          _commonNameType,
          DerEncoder.utf8String(_commonName),
        ]),
      ),
    ]);
    final unsignedCertificate = DerEncoder.sequence([
      DerEncoder.unsignedInteger(SecureRandom.bytes(_serialLength)),
      algorithm,
      name,
      DerEncoder.sequence([
        DerEncoder.generalizedTime(now.subtract(_clockSkewTolerance)),
        DerEncoder.generalizedTime(now.add(_validity)),
      ]),
      name,
      await keyPair.publicKey.exportSpkiKey(),
    ]);
    final signature = await keyPair.privateKey.signBytes(
      unsignedCertificate,
      Hash.sha256,
    );
    final certificate = DerEncoder.sequence([
      unsignedCertificate,
      algorithm,
      DerEncoder.bitString(
        DerEncoder.sequence([
          DerEncoder.unsignedInteger(
            signature.sublist(0, _signatureHalfLength),
          ),
          DerEncoder.unsignedInteger(signature.sublist(_signatureHalfLength)),
        ]),
      ),
    ]);
    return HostIdentity(
      certificatePem: _toPem('CERTIFICATE', certificate),
      privateKeyPem: _toPem(
        'PRIVATE KEY',
        await keyPair.privateKey.exportPkcs8Key(),
      ),
      fingerprint: crypto.sha256.convert(certificate).toString(),
    );
  }

  String _toPem(String label, Uint8List der) {
    final lines = RegExp('.{1,$_pemLineLength}')
        .allMatches(base64.encode(der))
        .map((line) => line.group(0));
    return '-----BEGIN $label-----\n${lines.join('\n')}\n-----END $label-----\n';
  }
}
