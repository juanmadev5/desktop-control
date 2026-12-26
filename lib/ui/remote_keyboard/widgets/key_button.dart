import 'package:material_ui/material_ui.dart';

import '../../core/app_theme.dart';

class KeyButton extends StatelessWidget {
  const KeyButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.isHeld,
    super.key,
  });

  final String label;
  final VoidCallback onPressed;

  /// Shown in place of the label.
  final IconData? icon;

  /// Null for the keys that cannot be held.
  final bool? isHeld;

  @override
  Widget build(BuildContext context) {
    final style = FilledButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.extraSmall),
      minimumSize: const Size.fromHeight(AppSizes.keyHeight),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.keyCornerRadius),
      ),
    );
    final content = icon == null
        ? FittedBox(fit: BoxFit.scaleDown, child: Text(label))
        : Icon(icon, semanticLabel: label);
    return MergeSemantics(
      child: Semantics(
        toggled: isHeld,
        child: isHeld ?? false
            ? FilledButton(style: style, onPressed: onPressed, child: content)
            : FilledButton.tonal(
                style: style,
                onPressed: onPressed,
                child: content,
              ),
      ),
    );
  }
}
