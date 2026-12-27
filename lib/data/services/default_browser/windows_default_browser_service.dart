import 'package:ffi/ffi.dart';
import 'package:win32/win32.dart';

import '../../../domain/models/control_exception.dart';
import 'default_browser_service.dart';

class WindowsDefaultBrowserService implements DefaultBrowserService {
  const WindowsDefaultBrowserService();

  static const String _openVerb = 'open';

  /// Results up to this one are error codes.
  static const int _lastErrorResult = 32;

  @override
  Future<void> open(Uri page) async => using((arena) {
    final launchCode = ShellExecute(
      null,
      PCWSTR(_openVerb.toNativeUtf16(allocator: arena)),
      PCWSTR(page.toString().toNativeUtf16(allocator: arena)),
      null,
      null,
      SW_SHOWNORMAL,
    ).address;
    if (launchCode > _lastErrorResult) return;
    throw ControlException(
      ControlErrorCode.browserUnavailable,
      'The default browser did not start: $launchCode',
    );
  });
}
