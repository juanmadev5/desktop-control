import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';

/// A button with its label below the icon, as wide as the space it is given.
class LabeledIconButton extends StatelessWidget {
  const LabeledIconButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => FilledButton.tonal(
    style: FilledButton.styleFrom(
      padding: const EdgeInsets.all(AppSpacing.extraSmall),
      minimumSize: const Size.fromHeight(AppSizes.actionButtonHeight),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.keyCornerRadius),
      ),
    ),
    onPressed: onPressed,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon),
        FittedBox(fit: BoxFit.scaleDown, child: Text(label)),
      ],
    ),
  );
}
