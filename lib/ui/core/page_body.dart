import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';

/// Scrollable content that stays readable on wide windows.
class PageBody extends StatelessWidget {
  const PageBody({
    required this.children,
    this.alignment = Alignment.topCenter,
    super.key,
  });

  final List<Widget> children;

  /// Where the content sits when it is shorter than the page.
  final Alignment alignment;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Align(
      alignment: alignment,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.medium),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.medium,
            children: children,
          ),
        ),
      ),
    ),
  );
}
