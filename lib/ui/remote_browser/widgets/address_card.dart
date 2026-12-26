import 'package:material_ui/material_ui.dart';

import '../../../domain/models/remote_command.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../core/app_theme.dart';

class AddressCard extends StatefulWidget {
  const AddressCard({required this.isOpening, required this.onOpen, super.key});

  final bool isOpening;

  /// Completes with whether the browser got the address.
  final Future<bool> Function(String address) onOpen;

  @override
  State<AddressCard> createState() => _AddressCardState();
}

class _AddressCardState extends State<AddressCard> {
  final _addressController = TextEditingController();

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _open() async {
    if (_addressController.text.trim().isEmpty) return;
    final wasOpened = await widget.onOpen(_addressController.text);
    if (wasOpened && mounted) _addressController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.medium),
        child: Row(
          spacing: AppSpacing.small,
          children: [
            Expanded(
              child: TextField(
                controller: _addressController,
                enabled: !widget.isOpening,
                keyboardType: TextInputType.webSearch,
                textInputAction: TextInputAction.go,
                autocorrect: false,
                maxLength: OpenInBrowserCommand.maxLength,
                buildCounter: _hideCounter,
                decoration: InputDecoration(
                  labelText: localizations.addressOrSearch,
                ),
                onSubmitted: (_) => _open(),
              ),
            ),
            ValueListenableBuilder(
              valueListenable: _addressController,
              builder: (context, editingValue, _) {
                final canOpen =
                    !widget.isOpening && editingValue.text.trim().isNotEmpty;
                return IconButton.filled(
                  tooltip: localizations.openInNewTab,
                  onPressed: canOpen ? _open : null,
                  icon: const Icon(Icons.search),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget? _hideCounter(
    BuildContext context, {
    required int currentLength,
    required bool isFocused,
    required int? maxLength,
  }) => null;
}
