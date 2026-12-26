import 'package:material_ui/material_ui.dart';

import '../../../domain/models/browser_action.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../core/app_theme.dart';
import '../../core/labeled_icon_button.dart';
import '../../core/section_card.dart';

class BrowserActionsCard extends StatelessWidget {
  const BrowserActionsCard({
    required this.rows,
    required this.onPressed,
    this.title,
    super.key,
  });

  final String? title;
  final List<List<BrowserAction>> rows;
  final ValueChanged<BrowserAction> onPressed;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    return SectionCard(
      title: title,
      children: [
        for (final actions in rows)
          Row(
            spacing: AppSpacing.small,
            children: [
              for (final action in actions)
                Expanded(
                  child: LabeledIconButton(
                    icon: _iconOf(action),
                    label: _labelOf(action, localizations),
                    onPressed: () => onPressed(action),
                  ),
                ),
            ],
          ),
      ],
    );
  }

  IconData _iconOf(BrowserAction action) => switch (action) {
    BrowserAction.back => Icons.arrow_back,
    BrowserAction.forward => Icons.arrow_forward,
    BrowserAction.reload => Icons.refresh,
    BrowserAction.previousTab => Icons.chevron_left,
    BrowserAction.nextTab => Icons.chevron_right,
    BrowserAction.newTab => Icons.add,
    BrowserAction.closeTab => Icons.close,
    BrowserAction.reopenTab => Icons.restore,
    BrowserAction.zoomOut => Icons.zoom_out,
    BrowserAction.resetZoom => Icons.search,
    BrowserAction.zoomIn => Icons.zoom_in,
    BrowserAction.toggleFullScreen => Icons.fullscreen,
  };

  String _labelOf(BrowserAction action, AppLocalizations localizations) =>
      switch (action) {
        BrowserAction.back => localizations.browserBack,
        BrowserAction.forward => localizations.browserForward,
        BrowserAction.reload => localizations.browserReload,
        BrowserAction.previousTab => localizations.previousTab,
        BrowserAction.nextTab => localizations.nextTab,
        BrowserAction.newTab => localizations.newTab,
        BrowserAction.closeTab => localizations.closeTab,
        BrowserAction.reopenTab => localizations.reopenTab,
        BrowserAction.zoomOut => localizations.zoomOut,
        BrowserAction.resetZoom => localizations.resetZoom,
        BrowserAction.zoomIn => localizations.zoomIn,
        BrowserAction.toggleFullScreen => localizations.fullScreen,
      };
}
