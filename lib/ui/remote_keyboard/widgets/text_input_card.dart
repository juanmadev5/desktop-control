import 'package:material_ui/material_ui.dart';

import '../../../domain/models/remote_command.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../core/app_theme.dart';

class TextInputCard extends StatefulWidget {
  const TextInputCard({
    required this.isSending,
    required this.onSend,
    super.key,
  });

  final bool isSending;

  /// Completes with whether the text reached the computer.
  final Future<bool> Function(String text) onSend;

  @override
  State<TextInputCard> createState() => _TextInputCardState();
}

class _TextInputCardState extends State<TextInputCard> {
  static const int _maxLines = 4;

  /// Remaining characters from which the limit is worth showing.
  static const int _counterThreshold = 200;

  final _textController = TextEditingController();

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final wasTyped = await widget.onSend(_textController.text);
    if (wasTyped && mounted) _textController.clear();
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
                controller: _textController,
                enabled: !widget.isSending,
                minLines: 1,
                maxLines: _maxLines,
                maxLength: TypeTextCommand.maxLength,
                buildCounter: _buildCounter,
                decoration: InputDecoration(
                  labelText: localizations.textToType,
                ),
              ),
            ),
            ValueListenableBuilder(
              valueListenable: _textController,
              builder: (context, editingValue, _) {
                final canSend =
                    !widget.isSending && editingValue.text.isNotEmpty;
                return IconButton.filled(
                  tooltip: localizations.sendText,
                  onPressed: canSend ? _send : null,
                  icon: const Icon(Icons.send),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget? _buildCounter(
    BuildContext context, {
    required int currentLength,
    required bool isFocused,
    required int? maxLength,
  }) {
    const maxLength = TypeTextCommand.maxLength;
    if (maxLength - currentLength > _counterThreshold) return null;
    return Text('$currentLength/$maxLength');
  }
}
