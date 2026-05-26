import 'package:cursimob/app/localization.dart';
import 'package:cursimob/design/theme.dart';
import 'package:cursimob/design/tokens.dart';
import 'package:cursimob/design/widgets/empty_state.dart';
import 'package:cursimob/features/chat/domain/chat_tool_call.dart';
import 'package:cursimob/features/chat/presentation/chat_animations.dart';
import 'package:cursimob/features/chat/presentation/chat_activity_panel.dart';
import 'package:cursimob/features/chat/domain/chat_turn.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

class ChatMessageList extends StatefulWidget {
  const ChatMessageList({
    super.key,
    this.turns = const [],
    required this.userPrompt,
    required this.assistantText,
    required this.toolCalls,
    this.thinkingText = '',
    this.thinkingCompleted = false,
    this.thinkingDurationMs,
    this.activityExpanded = true,
    this.isBusy = false,
  });

  final List<ChatTurn> turns;
  final String? userPrompt;
  final String assistantText;
  final List<ChatToolCall> toolCalls;
  final String thinkingText;
  final bool thinkingCompleted;
  final int? thinkingDurationMs;
  final bool activityExpanded;
  final bool isBusy;

  @override
  State<ChatMessageList> createState() => _ChatMessageListState();
}

class _ChatMessageListState extends State<ChatMessageList> {
  static const _atBottomThreshold = 80.0;

  final _scrollController = ScrollController();
  bool _showScrollToBottom = false;
  bool _pinnedToBottom = true;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _scrollToBottom(animated: false);
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(ChatMessageList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_pinnedToBottom && _contentChanged(oldWidget)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _scrollToBottom(animated: widget.isBusy);
      });
    }
  }

  bool _contentChanged(ChatMessageList oldWidget) {
    return oldWidget.turns != widget.turns ||
        oldWidget.userPrompt != widget.userPrompt ||
        oldWidget.assistantText != widget.assistantText ||
        oldWidget.toolCalls != widget.toolCalls ||
        oldWidget.thinkingText != widget.thinkingText ||
        oldWidget.thinkingCompleted != widget.thinkingCompleted ||
        oldWidget.thinkingDurationMs != widget.thinkingDurationMs ||
        oldWidget.activityExpanded != widget.activityExpanded ||
        oldWidget.isBusy != widget.isBusy;
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final position = _scrollController.position;
    final atBottom =
        position.pixels >= position.maxScrollExtent - _atBottomThreshold;
    final showButton = !atBottom && position.maxScrollExtent > 0;

    if (atBottom == _pinnedToBottom && showButton == _showScrollToBottom) {
      return;
    }

    setState(() {
      _pinnedToBottom = atBottom;
      _showScrollToBottom = showButton;
    });
  }

  void _scrollToBottom({bool animated = true}) {
    if (!_scrollController.hasClients) return;

    final target = _scrollController.position.maxScrollExtent;
    if (animated) {
      _scrollController.animateTo(
        target,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    } else {
      _scrollController.jumpTo(target);
    }
  }

  bool get _shouldShowCurrentActivity {
    final hasContent =
        widget.thinkingText.isNotEmpty || widget.toolCalls.isNotEmpty;
    if (widget.isBusy) {
      return hasContent || !widget.thinkingCompleted;
    }
    return hasContent;
  }

  int get _trailingItemCount {
    var count = 0;
    if (widget.userPrompt != null && widget.userPrompt!.isNotEmpty) {
      count += 1;
    }
    if (_shouldShowCurrentActivity) {
      count += 1;
    }
    if (widget.isBusy &&
        widget.assistantText.isEmpty &&
        widget.thinkingText.isEmpty &&
        widget.toolCalls.isEmpty) {
      count += 1;
    }
    if (widget.assistantText.isNotEmpty) {
      count += 1;
    }
    return count;
  }

  Widget? _buildTrailingItem(int trailingIndex) {
    var cursor = 0;
    if (widget.userPrompt != null && widget.userPrompt!.isNotEmpty) {
      if (trailingIndex == cursor) {
        return ChatFadeSlideIn(
          enabled: widget.isBusy,
          child: _UserBubble(text: widget.userPrompt!),
        );
      }
      cursor += 1;
    }
    if (_shouldShowCurrentActivity) {
      if (trailingIndex == cursor) {
        return ChatActivityPanel(
          thinkingText: widget.thinkingText,
          thinkingCompleted: widget.thinkingCompleted,
          thinkingDurationMs: widget.thinkingDurationMs,
          toolCalls: widget.toolCalls,
          expanded: widget.activityExpanded,
          animateIn: widget.isBusy,
        );
      }
      cursor += 1;
    }
    final showTypingIndicator = widget.isBusy &&
        widget.assistantText.isEmpty &&
        widget.thinkingText.isEmpty &&
        widget.toolCalls.isEmpty;
    if (showTypingIndicator) {
      if (trailingIndex == cursor) {
        return const ChatTypingIndicator();
      }
      cursor += 1;
    }
    if (widget.assistantText.isNotEmpty) {
      if (trailingIndex == cursor) {
        return ChatFadeSlideIn(
          enabled: widget.isBusy,
          child: _AssistantBubble(
            text: widget.assistantText,
            isStreaming: widget.isBusy,
          ),
        );
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final hasCurrent =
        (widget.userPrompt != null && widget.userPrompt!.isNotEmpty) ||
        widget.assistantText.isNotEmpty ||
        widget.toolCalls.isNotEmpty ||
        widget.thinkingText.isNotEmpty;

    if (widget.turns.isEmpty && !hasCurrent) {
      final l10n = context.l10n;
      return EmptyState(
        icon: Icons.bolt_rounded,
        title: l10n.chatEmptyTitle,
        description: l10n.chatEmptyBody,
      );
    }

    final l10n = context.l10n;
    final theme = Theme.of(context);
    final ext = theme.extension<AppThemeExtension>();
    final border = ext?.border ?? theme.colorScheme.outlineVariant;

    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        Semantics(
          liveRegion: true,
          child: CustomScrollView(
            controller: _scrollController,
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppTokens.spacingLg,
                  AppTokens.spacingMd,
                  AppTokens.spacingLg,
                  AppTokens.spacingLg,
                ),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      if (index < widget.turns.length) {
                        final turn = widget.turns[index];
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _UserBubble(text: turn.userPrompt),
                            if (turn.hasActivity)
                              ChatActivityPanel(
                                thinkingText: turn.thinkingText,
                                thinkingCompleted: true,
                                thinkingDurationMs: turn.thinkingDurationMs,
                                toolCalls: turn.toolCalls,
                                expanded: false,
                              ),
                            if (turn.assistantText.isNotEmpty)
                              _AssistantBubble(text: turn.assistantText),
                            const SizedBox(height: AppTokens.spacingMd),
                          ],
                        );
                      }

                      final trailingIndex = index - widget.turns.length;
                      return _buildTrailingItem(trailingIndex) ??
                          const SizedBox.shrink();
                    },
                    childCount: widget.turns.length + _trailingItemCount,
                  ),
                ),
              ),
            ],
          ),
        ),
        Positioned(
          bottom: AppTokens.spacingMd,
          child: IgnorePointer(
            ignoring: !_showScrollToBottom,
            child: AnimatedOpacity(
              opacity: _showScrollToBottom ? 1 : 0,
              duration: const Duration(milliseconds: 200),
              child: AnimatedScale(
                scale: _showScrollToBottom ? 1 : 0.8,
                duration: const Duration(milliseconds: 200),
                child: Material(
                  elevation: 2,
                  shape: const CircleBorder(),
                  color: theme.colorScheme.surfaceContainerHighest,
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => _scrollToBottom(),
                    customBorder: const CircleBorder(),
                    child: Semantics(
                      button: true,
                      label: l10n.scrollToBottom,
                      child: Tooltip(
                        message: l10n.scrollToBottom,
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: border),
                          ),
                          child: Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _UserBubble extends StatelessWidget {
  const _UserBubble({required this.text});

  final String text;

  void _copyText(BuildContext context) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.messageCopied)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Align(
      alignment: Alignment.centerRight,
      child: GestureDetector(
        onLongPress: () => _copyText(context),
        child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.82,
        ),
        margin: const EdgeInsets.only(bottom: AppTokens.spacingMd),
        padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.spacingLg,
          vertical: AppTokens.spacingMd,
        ),
        decoration: BoxDecoration(
          color: theme.colorScheme.primary,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(AppTokens.radiusLg),
            topRight: Radius.circular(AppTokens.radiusLg),
            bottomLeft: Radius.circular(AppTokens.radiusLg),
            bottomRight: Radius.circular(AppTokens.radiusSm),
          ),
        ),
        child: SelectableText(
          text,
          style: theme.textTheme.bodyLarge?.copyWith(color: Colors.white),
        ),
      ),
      ),
    );
  }
}

class _AssistantBubble extends StatelessWidget {
  const _AssistantBubble({required this.text, this.isStreaming = false});

  final String text;
  final bool isStreaming;

  void _copyText(BuildContext context) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.messageCopied)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ext = theme.extension<AppThemeExtension>();
    final surface = ext?.surfaceElevated ?? theme.colorScheme.surface;
    final border = ext?.border ?? theme.colorScheme.outlineVariant;
    return Align(
      alignment: Alignment.centerLeft,
      child: GestureDetector(
        onLongPress: () => _copyText(context),
        child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.9,
        ),
        margin: const EdgeInsets.only(bottom: AppTokens.spacingMd),
        padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.spacingLg,
          vertical: AppTokens.spacingMd,
        ),
        decoration: BoxDecoration(
          color: surface,
          border: Border.all(color: border),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(AppTokens.radiusLg),
            topRight: Radius.circular(AppTokens.radiusLg),
            bottomLeft: Radius.circular(AppTokens.radiusSm),
            bottomRight: Radius.circular(AppTokens.radiusLg),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            MarkdownBody(
              data: text,
              selectable: true,
              shrinkWrap: true,
              styleSheet: MarkdownStyleSheet.fromTheme(theme).copyWith(
                p: theme.textTheme.bodyLarge,
                h1: theme.textTheme.titleLarge,
                h2: theme.textTheme.titleMedium,
                h3: theme.textTheme.titleSmall,
                code: theme.textTheme.bodyMedium?.copyWith(
                  fontFamily: AppTokens.fontFamilyMono,
                ),
              ),
            ),
            if (isStreaming)
              Padding(
                padding: const EdgeInsets.only(top: AppTokens.spacingXs),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ChatStreamingCursor(color: theme.colorScheme.primary),
                  ],
                ),
              ),
          ],
        ),
      ),
      ),
    );
  }
}

/// Pure renderer for streamed assistant text — used in widget tests.
class ChatStreamBubble extends StatelessWidget {
  const ChatStreamBubble({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'assistant-message',
      child: Text(text, key: const Key('chat-stream-text')),
    );
  }
}
