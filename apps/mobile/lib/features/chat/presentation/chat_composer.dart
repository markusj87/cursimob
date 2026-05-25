import 'package:cursimob/app/localization.dart';
import 'package:cursimob/design/theme.dart';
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
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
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
    final theme = Theme.of(context);
    final ext = AppThemeExtension.of(context);
    final hasText = _controller.text.trim().isNotEmpty;
    final canSend = widget.enabled && hasText;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppTokens.spacingLg,
          AppTokens.spacingSm,
          AppTokens.spacingLg,
          AppTokens.spacingMd,
        ),
        child: Container(
          decoration: BoxDecoration(
            color: ext.surfaceElevated,
            borderRadius: BorderRadius.circular(AppTokens.radius2xl),
            border: Border.all(
              color: _focusNode.hasFocus
                  ? theme.colorScheme.primary.withValues(alpha: 0.5)
                  : ext.border,
            ),
          ),
          padding: const EdgeInsets.fromLTRB(
            AppTokens.spacingLg,
            AppTokens.spacingSm,
            AppTokens.spacingSm,
            AppTokens.spacingSm,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  focusNode: _focusNode,
                  enabled: widget.enabled,
                  minLines: 1,
                  maxLines: 6,
                  style: theme.textTheme.bodyLarge,
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    filled: false,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: AppTokens.spacingSm + 4,
                    ),
                    hintText: l10n.composerHint,
                    hintStyle: theme.textTheme.bodyLarge?.copyWith(
                      color: ext.textMuted,
                    ),
                  ),
                  textInputAction: TextInputAction.send,
                  onSubmitted: canSend ? (_) => _submit() : null,
                ),
              ),
              const SizedBox(width: AppTokens.spacingSm),
              if (widget.isBusy)
                _RoundIcon(
                  icon: Icons.stop_rounded,
                  color: theme.colorScheme.error,
                  onTap: widget.onStop,
                )
              else
                _RoundIcon(
                  icon: Icons.arrow_upward_rounded,
                  color: canSend
                      ? theme.colorScheme.primary
                      : ext.surfaceHigh,
                  foreground: canSend ? Colors.white : ext.textMuted,
                  onTap: canSend ? _submit : null,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoundIcon extends StatelessWidget {
  const _RoundIcon({
    required this.icon,
    required this.color,
    this.foreground = Colors.white,
    this.onTap,
  });

  final IconData icon;
  final Color color;
  final Color foreground;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.spacingSm + 2),
          child: Icon(icon, color: foreground, size: 20),
        ),
      ),
    );
  }
}
