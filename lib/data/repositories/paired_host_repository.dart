import 'dart:convert';

import '../../domain/models/device_credential.dart';
import '../../domain/models/paired_host.dart';
import '../../domain/models/pairing_offer.dart';
import '../models/pairing_link_codec.dart';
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
    final fields = jsonDecode(stored) as Map<String, Object?>;
    return PairedHost(
      endpoint: HostEndpoint(
        name: fields[_nameKey]! as String,
        addresses: (fields[_addressesKey]! as List<Object?>).cast<String>(),
        port: fields[_portKey]! as int,
        fingerprint: fields[_fingerprintKey]! as String,
      ),
      credential: DeviceCredential(
        deviceId: fields[_deviceIdKey]! as String,
        token: fields[_tokenKey]! as String,
      ),
    );
  }
}
