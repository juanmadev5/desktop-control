import 'package:desktop_control/data/models/browser_address.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const search = 'https://www.google.com/search?q=';
  const pageByAddress = {
    'youtube.com': 'https://youtube.com',
    'www.example.com/a?b=c#d': 'https://www.example.com/a?b=c#d',
    'example.com:8443/a': 'https://example.com:8443/a',
    'http://example.com': 'http://example.com',
    'HTTPS://example.com/a': 'https://example.com/a',
    'localhost:3000': 'http://localhost:3000',
    '192.168.1.1/admin': 'http://192.168.1.1/admin',
    'nas.local': 'http://nas.local',
    'gatos graciosos': '${search}gatos+graciosos',
    'youtube': '${search}youtube',
    'c++ & más': '${search}c%2B%2B+%26+m%C3%A1s',
    '3.14': '${search}3.14',
    'someone@example.com': '${search}someone%40example.com',
    'file:///etc/passwd': '${search}file%3A%2F%2F%2Fetc%2Fpasswd',
    '/etc/passwd': '$search%2Fetc%2Fpasswd',
    r'C:\Windows\notepad.exe': '${search}C%3A%5CWindows%5Cnotepad.exe',
    'javascript:alert(1)': '${search}javascript%3Aalert%281%29',
    '--new-window': '$search--new-window',
    'https://': '${search}https%3A%2F%2F',
    'http://[bad': '${search}http%3A%2F%2F%5Bbad',
  };
  pageByAddress.forEach((address, page) {
    test('given "$address" when opening it then the page is $page', () {
      // When
      final openedPage = BrowserAddress.toPage(address);

      // Then
      expect(openedPage.toString(), page);
    });
  });
}
