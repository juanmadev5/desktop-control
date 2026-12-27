import 'dart:convert';

import '../../domain/models/device_credential.dart';
import '../../domain/models/paired_host.dart';
import '../../domain/models/pairing_offer.dart';
import '../models/pairing_link_codec.dart';
import '../models/stored_content.dart';
import '../services/network/control_client_service.dart';
import '../services/network/device_name_service.dart';
import '../services/secure_storage/secure_storage_service.dart';

abstract interface class PairedHostRepository {
  PairedHost? get pairedHost;

  Future<void> load();

  Future<void> pair(String pairingLink);

  Future<void> forget();
}

class SecurePairedHostRepository implements PairedHostRepository {
  SecurePairedHostRepository(this._storage, this._client, this._deviceName);

  static const String _storageKey = 'paired_host';
  static const String _nameKey = 'name';
  static const String _addressesKey = 'addresses';
  static const String _portKey = 'port';
  static const String _fingerprintKey = 'fingerprint';
  static const String _deviceIdKey = 'deviceId';
  static const String _tokenKey = 'token';

  final SecureStorageService _storage;
  final ControlClientService _client;
  final DeviceNameService _deviceName;
  PairedHost? _pairedHost;

  @override
  PairedHost? get pairedHost => _pairedHost;

  @override
  Future<void> load() async {
    final stored = await _storage.read(_storageKey);
    if (stored != null) _pairedHost = _decode(stored);
  }

  @override
  Future<void> pair(String pairingLink) async {
    final PairingOffer offer = PairingLinkCodec.decode(pairingLink);
    final host = PairedHost(
      endpoint: offer.endpoint,
      credential: await _client.pair(offer, await _deviceName.readName()),
    );
    await _storage.write(_storageKey, _encode(host));
    _pairedHost = host;
  }

  @override
  Future<void> forget() async {
    await _storage.delete(_storageKey);
    _pairedHost = null;
  }

  String _encode(PairedHost host) => jsonEncode({
    _nameKey: host.endpoint.name,
    _addressesKey: host.endpoint.addresses,
    _portKey: host.endpoint.port,
    _fingerprintKey: host.endpoint.fingerprint,
    _deviceIdKey: host.credential.deviceId,
    _tokenKey: host.credential.token,
  });

  PairedHost _decode(String stored) {
    if (StoredContent.decode(stored)
        case {
          _nameKey: final String name,
          _addressesKey: final List<Object?> addresses,
          _portKey: final int port,
          _fingerprintKey: final String fingerprint,
          _deviceIdKey: final String deviceId,
          _tokenKey: final String token,
        }
        when addresses.every((address) => address is String)) {
      return PairedHost(
        endpoint: HostEndpoint(
          name: name,
          addresses: addresses.cast<String>(),
          port: port,
          fingerprint: fingerprint,
        ),
        credential: DeviceCredential(deviceId: deviceId, token: token),
      );
    }
    throw StoredContent.damaged;
  }
}
