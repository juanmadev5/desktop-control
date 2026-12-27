/// Turns what is written on the phone into a page, as an address bar would.
abstract final class BrowserAddress {
  static const String _searchHost = 'www.google.com';
  static const String _searchPath = '/search';
  static const String _searchWordsKey = 'q';
  static final RegExp _webAddress = RegExp(
    r'^https?://[^\s/?#]+\S*$',
    caseSensitive: false,
  );
  static final RegExp _localHost = RegExp(
    r'^(?:localhost|(?:\d{1,3}\.){3}\d{1,3}|[^\s/?#:@]+\.(?:local|lan))'
    r'(?::\d{1,5})?(?:[/?#]\S*)?$',
    caseSensitive: false,
  );
  static final RegExp _publicHost = RegExp(
    r'^(?:[^\s/?#:@.]+\.)+\p{L}[\p{L}\d-]+(?::\d{1,5})?(?:[/?#]\S*)?$',
    unicode: true,
  );

  /// Always a web page: anything else, such as the path of a file, is searched
  /// for, so that a phone cannot open it on the computer.
  static Uri toPage(String address) => _parse(address) ?? _search(address);

  static Uri? _parse(String address) {
    if (_webAddress.hasMatch(address)) return Uri.tryParse(address);
    // Devices of the local network rarely have a certificate.
    if (_localHost.hasMatch(address)) return Uri.tryParse('http://$address');
    if (_publicHost.hasMatch(address)) return Uri.tryParse('https://$address');
    return null;
  }

  static Uri _search(String words) =>
      Uri.https(_searchHost, _searchPath, {_searchWordsKey: words});
}
