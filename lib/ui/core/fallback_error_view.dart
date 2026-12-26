import 'package:flutter/widgets.dart';

/// Replaces a widget that failed to build. It depends on nothing above it in
/// the tree, since that is what may have failed.
class FallbackErrorView extends StatelessWidget {
  const FallbackErrorView({super.key});

  static const String _symbol = '⚠';

  @override
  Widget build(BuildContext context) =>
      const Center(child: Text(_symbol, textDirection: TextDirection.ltr));
}
