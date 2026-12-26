import 'package:desktop_control/routing/app_router.dart';
import 'package:desktop_control/routing/app_routes.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

void main() {
  List<String> pathsOf(GoRouter router) => [
    for (final route in router.configuration.routes.whereType<GoRoute>())
      route.path,
  ];

  setUpAll(TestWidgetsFlutterBinding.ensureInitialized);

  test('given a computer when routing then only the server is reachable', () {
    // When
    final router = createHostRouter(GetIt.asNewInstance());

    // Then
    expect(pathsOf(router), [AppRoutes.host]);
  });

  test('given a phone when routing then the server is not reachable', () {
    // When
    final router = createRemoteRouter(GetIt.asNewInstance(), isPaired: false);

    // Then
    expect(pathsOf(router), [
      AppRoutes.pairing,
      AppRoutes.control,
      AppRoutes.settings,
    ]);
  });
}
