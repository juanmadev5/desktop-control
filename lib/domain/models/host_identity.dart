class HostIdentity {
  const HostIdentity({
    required this.certificatePem,
    required this.privateKeyPem,
    required this.fingerprint,
  });

  final String certificatePem;
  final String privateKeyPem;

  /// Lowercase hexadecimal SHA-256 of the DER certificate.
  final String fingerprint;
}
