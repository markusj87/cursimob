import 'package:cursimob/app/localization.dart';
import 'package:cursimob/design/theme.dart';
import 'package:cursimob/design/tokens.dart';
import 'package:cursimob/design/widgets/pill.dart';
import 'package:cursimob/features/chat/domain/composer_attachments.dart';
import 'package:cursimob/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

class ChatComposer extends StatefulWidget {
  const ChatComposer({
    super.key,
    required this.enabled,
    required this.isBusy,
    required this.mode,
    required this.images,
    required this.selectedSkills,
    required this.availableSkills,
    required this.onModeSelected,
    required this.onPickImages,
    required this.onRemoveImage,
    required this.onSkillsChanged,
    required this.onSend,
    required this.onStop,
  });

  final bool enabled;
  final bool isBusy;
  final ComposerInteractionMode mode;
  final List<ComposerImageAttachment> images;
  final List<ComposerSkill> selectedSkills;
  final List<ComposerSkill> availableSkills;
  final ValueChanged<ComposerInteractionMode> onModeSelected;
  final VoidCallback onPickImages;
  final ValueChanged<int> onRemoveImage;
  final ValueChanged<List<ComposerSkill>> onSkillsChanged;
  final ValueChanged<ChatSendPayload> onSend;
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
    if (text.isEmpty && widget.images.isEmpty) {
      return;
    }
    widget.onSend(
      ChatSendPayload(
        prompt: text.isEmpty ? ' ' : text,
        mode: widget.mode,
        images: widget.images,
        skills: widget.selectedSkills,
      ),
    );
    _controller.clear();
  }

  Future<void> _openSkillsSheet(AppLocalizations l10n) async {
    final selected = {...widget.selectedSkills};
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return SafeArea(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(
                  AppTokens.spacingLg,
                  0,
                  AppTokens.spacingLg,
                  AppTokens.spacingLg,
                ),
                children: [
                  Text(
                    l10n.composerSkillsTitle,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppTokens.spacingSm),
                  for (final skill in widget.availableSkills)
                    CheckboxListTile(
                      value: selected.any((item) => item.id == skill.id),
                      onChanged: widget.enabled
                          ? (checked) {
                              setSheetState(() {
                                if (checked ?? false) {
                                  selected.add(skill);
                                } else {
                                  selected.removeWhere(
                                    (item) => item.id == skill.id,
                                  );
                                }
                              });
                            }
                          : null,
                      title: Text(skill.title),
                      subtitle: Text(skill.description),
                      controlAffinity: ListTileControlAffinity.leading,
                      contentPadding: EdgeInsets.zero,
                    ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: FilledButton(
                      onPressed: () {
                        widget.onSkillsChanged(selected.toList());
                        Navigator.of(context).pop();
                      },
                      child: Text(l10n.apply),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  String _modeLabel(AppLocalizations l10n, ComposerInteractionMode mode) {
    return switch (mode) {
      ComposerInteractionMode.agent => l10n.composerModeAgent,
      ComposerInteractionMode.plan => l10n.composerModePlan,
      ComposerInteractionMode.ask => l10n.composerModeAsk,
      ComposerInteractionMode.debug => l10n.composerModeDebug,
    };
  }

  IconData _modeIcon(ComposerInteractionMode mode) {
    return switch (mode) {
      ComposerInteractionMode.agent => Icons.smart_toy_outlined,
      ComposerInteractionMode.plan => Icons.format_list_bulleted_rounded,
      ComposerInteractionMode.ask => Icons.help_outline_rounded,
      ComposerInteractionMode.debug => Icons.bug_report_outlined,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final ext = AppThemeExtension.of(context);
    final hasText = _controller.text.trim().isNotEmpty;
    final canSend = widget.enabled && (hasText || widget.images.isNotEmpty);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppTokens.spacingLg,
          AppTokens.spacingSm,
          AppTokens.spacingLg,
          AppTokens.spacingMd,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.images.isNotEmpty || widget.selectedSkills.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: AppTokens.spacingSm),
                child: Wrap(
                  spacing: AppTokens.spacingSm,
                  runSpacing: AppTokens.spacingSm,
                  children: [
                    for (var i = 0; i < widget.images.length; i++)
                      _AttachmentChip(
                        label: widget.images[i].fileName,
                        icon: Icons.image_outlined,
                        onRemove: () => widget.onRemoveImage(i),
                      ),
                    for (final skill in widget.selectedSkills)
                      _AttachmentChip(
                        label: skill.title,
                        icon: Icons.menu_book_outlined,
                        onRemove: () {
                          widget.onSkillsChanged(
                            widget.selectedSkills
                                .where((item) => item.id != skill.id)
                                .toList(),
                          );
                        },
                      ),
                  ],
                ),
              ),
            Container(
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
                AppTokens.spacingSm,
                AppTokens.spacingSm,
                AppTokens.spacingSm,
                AppTokens.spacingSm,
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      PopupMenuButton<_ComposerMenuAction>(
                        enabled: widget.enabled && !widget.isBusy,
                        tooltip: l10n.composerAdd,
                        icon: Icon(
                          Icons.add_rounded,
                          color: theme.colorScheme.primary,
                        ),
                        onSelected: (action) async {
                          switch (action) {
                            case _ComposerMenuAction.agent:
                              widget.onModeSelected(
                                ComposerInteractionMode.agent,
                              );
                            case _ComposerMenuAction.plan:
                              widget.onModeSelected(
                                ComposerInteractionMode.plan,
                              );
                            case _ComposerMenuAction.ask:
                              widget.onModeSelected(
                                ComposerInteractionMode.ask,
                              );
                            case _ComposerMenuAction.debug:
                              widget.onModeSelected(
                                ComposerInteractionMode.debug,
                              );
                            case _ComposerMenuAction.image:
                              widget.onPickImages();
                            case _ComposerMenuAction.skills:
                              await _openSkillsSheet(l10n);
                          }
                        },
                        itemBuilder: (context) => [
                          _modeMenuItem(
                            l10n.composerModeAgent,
                            Icons.smart_toy_outlined,
                            _ComposerMenuAction.agent,
                            widget.mode == ComposerInteractionMode.agent,
                          ),
                          _modeMenuItem(
                            l10n.composerModePlan,
                            Icons.format_list_bulleted_rounded,
                            _ComposerMenuAction.plan,
                            widget.mode == ComposerInteractionMode.plan,
                          ),
                          _modeMenuItem(
                            l10n.composerModeAsk,
                            Icons.help_outline_rounded,
                            _ComposerMenuAction.ask,
                            widget.mode == ComposerInteractionMode.ask,
                          ),
                          _modeMenuItem(
                            l10n.composerModeDebug,
                            Icons.bug_report_outlined,
                            _ComposerMenuAction.debug,
                            widget.mode == ComposerInteractionMode.debug,
                          ),
                          const PopupMenuDivider(),
                          PopupMenuItem(
                            value: _ComposerMenuAction.image,
                            child: ListTile(
                              leading: const Icon(Icons.image_outlined),
                              title: Text(l10n.composerAttachImage),
                              contentPadding: EdgeInsets.zero,
                              dense: true,
                            ),
                          ),
                          PopupMenuItem(
                            value: _ComposerMenuAction.skills,
                            child: ListTile(
                              leading: const Icon(Icons.menu_book_outlined),
                              title: Text(l10n.composerSkillsTitle),
                              trailing: const Icon(Icons.chevron_right_rounded),
                              contentPadding: EdgeInsets.zero,
                              dense: true,
                            ),
                          ),
                        ],
                      ),
                      Pill(
                        label: _modeLabel(l10n, widget.mode),
                        icon: _modeIcon(widget.mode),
                        tone: PillTone.info,
                      ),
                      const Spacer(),
                    ],
                  ),
                  Row(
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
                              horizontal: AppTokens.spacingSm,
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
                      if (widget.isBusy)
                        Semantics(
                          button: true,
                          label: l10n.stop,
                          child: _RoundIcon(
                            icon: Icons.stop_rounded,
                            color: theme.colorScheme.error,
                            onTap: widget.onStop,
                          ),
                        )
                      else
                        Semantics(
                          button: true,
                          label: l10n.send,
                          enabled: canSend,
                          child: _RoundIcon(
                            icon: Icons.arrow_upward_rounded,
                            color: canSend
                                ? theme.colorScheme.primary
                                : ext.surfaceHigh,
                            foreground: canSend ? Colors.white : ext.textMuted,
                            onTap: canSend ? _submit : null,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  PopupMenuItem<_ComposerMenuAction> _modeMenuItem(
    String label,
    IconData icon,
    _ComposerMenuAction action,
    bool selected,
  ) {
    return PopupMenuItem(
      value: action,
      child: ListTile(
        leading: Icon(icon),
        title: Text(label),
        trailing: selected ? const Icon(Icons.check_rounded) : null,
        contentPadding: EdgeInsets.zero,
        dense: true,
      ),
    );
  }
}

enum _ComposerMenuAction { agent, plan, ask, debug, image, skills }

class _AttachmentChip extends StatelessWidget {
  const _AttachmentChip({
    required this.label,
    required this.icon,
    required this.onRemove,
  });

  final String label;
  final IconData icon;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InputChip(
      avatar: Icon(icon, size: 18),
      label: Text(label, overflow: TextOverflow.ellipsis),
      onDeleted: onRemove,
      deleteIconColor: theme.colorScheme.onSurfaceVariant,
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
