import 'dart:convert';

import '../../domain/models/host_identity.dart';
import '../models/stored_content.dart';
import '../services/certificate/certificate_service.dart';
import '../services/secure_storage/secure_storage_service.dart';

abstract interface class HostIdentityRepository {
  Future<HostIdentity> load();
}

class SecureHostIdentityRepository implements HostIdentityRepository {
  SecureHostIdentityRepository(this._storage, this._certificateService);

  static const String _storageKey = 'host_identity';
  static const String _certificateKey = 'certificatePem';
  static const String _privateKeyKey = 'privateKeyPem';
  static const String _fingerprintKey = 'fingerprint';

  final SecureStorageService _storage;
  final CertificateService _certificateService;

  @override
  Future<HostIdentity> load() async {
    final stored = await _storage.read(_storageKey);
    if (stored != null) return _decode(stored);
    final identity = await _certificateService.generateIdentity();
    await _storage.write(_storageKey, _encode(identity));
    return identity;
  }

  String _encode(HostIdentity identity) => jsonEncode({
    _certificateKey: identity.certificatePem,
    _privateKeyKey: identity.privateKeyPem,
    _fingerprintKey: identity.fingerprint,
  });

  HostIdentity _decode(String stored) {
    if (StoredContent.decode(stored) case {
      _certificateKey: final String certificatePem,
      _privateKeyKey: final String privateKeyPem,
      _fingerprintKey: final String fingerprint,
    }) {
      return HostIdentity(
        certificatePem: certificatePem,
        privateKeyPem: privateKeyPem,
        fingerprint: fingerprint,
      );
    }
    throw StoredContent.damaged;
  }
}
