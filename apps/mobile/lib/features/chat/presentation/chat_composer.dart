import 'package:cursimob/app/localization.dart';
import 'package:cursimob/design/tokens.dart';
import 'package:flutter/material.dart';

class ChatComposer extends StatefulWidget {
  const ChatComposer({
    super.key,
    required this.enabled,
    required this.isBusy,
    required this.onSend,
    required this.onStop,
  });

  final bool enabled;
  final bool isBusy;
  final ValueChanged<String> onSend;
  final VoidCallback onStop;

  @override
  State<ChatComposer> createState() => _ChatComposerState();
}

class _ChatComposerState extends State<ChatComposer> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    widget.onSend(text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.spacingMd),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                enabled: widget.enabled,
                decoration: InputDecoration(hintText: l10n.composerHint),
                minLines: 1,
                maxLines: 4,
                textInputAction: TextInputAction.send,
                onSubmitted: widget.enabled ? (_) => _submit() : null,
              ),
            ),
            const SizedBox(width: AppTokens.spacingSm),
            if (widget.isBusy)
              FilledButton.tonal(
                onPressed: widget.onStop,
                child: Text(l10n.stop),
              )
            else
              IconButton.filled(
                onPressed: widget.enabled ? _submit : null,
                icon: const Icon(Icons.send),
                tooltip: l10n.send,
              ),
          ],
        ),
      ),
    );
  }
}
