import 'package:cursimob/design/tokens.dart';
import 'package:flutter/material.dart';

bool _animationsEnabled(BuildContext context) {
  return !MediaQuery.disableAnimationsOf(context);
}

/// Fast fade + slide for newly appearing chat items (~180ms).
class ChatFadeSlideIn extends StatefulWidget {
  const ChatFadeSlideIn({super.key, required this.child, this.enabled = true});

  final Widget child;
  final bool enabled;

  static const duration = Duration(milliseconds: 180);

  @override
  State<ChatFadeSlideIn> createState() => _ChatFadeSlideInState();
}

class _ChatFadeSlideInState extends State<ChatFadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final CurvedAnimation _curve;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: ChatFadeSlideIn.duration,
    );
    _curve = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _opacity = _curve;
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.05),
      end: Offset.zero,
    ).animate(_curve);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _applyEnabledState();
  }

  @override
  void didUpdateWidget(ChatFadeSlideIn oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.enabled != widget.enabled) {
      _applyEnabledState();
    }
  }

  void _applyEnabledState() {
    if (!_animationsEnabled(context)) {
      _controller.value = 1;
      return;
    }
    if (widget.enabled) {
      _controller.forward(from: 0);
    } else {
      _controller.value = 1;
    }
  }

  @override
  void dispose() {
    _curve.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_animationsEnabled(context)) {
      return widget.child;
    }
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}

/// Three-dot pulse shown while the agent is working but has not streamed yet.
class ChatTypingIndicator extends StatefulWidget {
  const ChatTypingIndicator({super.key});

  @override
  State<ChatTypingIndicator> createState() => _ChatTypingIndicatorState();
}

class _ChatTypingIndicatorState extends State<ChatTypingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_animationsEnabled(context) && !_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    final animationsEnabled = _animationsEnabled(context);

    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(
          left: AppTokens.spacingSm,
          bottom: AppTokens.spacingMd,
        ),
        child: animationsEnabled
            ? AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(3, (index) {
                      final phase = (_controller.value + index * 0.2) % 1.0;
                      final opacity =
                          0.25 +
                          0.75 *
                              Curves.easeInOut.transform(
                                phase < 0.5 ? phase * 2 : (1 - phase) * 2,
                              );
                      return Padding(
                        padding: EdgeInsets.only(
                          right: index == 2 ? 0 : AppTokens.spacingXs,
                        ),
                        child: Opacity(
                          opacity: opacity,
                          child: Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      );
                    }),
                  );
                },
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(
                  3,
                  (index) => Padding(
                    padding: EdgeInsets.only(
                      right: index == 2 ? 0 : AppTokens.spacingXs,
                    ),
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

/// Subtle pulsing accent on the activity panel while work is in progress.
class ChatWorkingGlow extends StatefulWidget {
  const ChatWorkingGlow({
    super.key,
    required this.active,
    required this.borderColor,
    required this.glowColor,
    required this.child,
  });

  final bool active;
  final Color borderColor;
  final Color glowColor;
  final Widget child;

  @override
  State<ChatWorkingGlow> createState() => _ChatWorkingGlowState();
}

class _ChatWorkingGlowState extends State<ChatWorkingGlow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final CurvedAnimation _pulse;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _pulse = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(ChatWorkingGlow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active != widget.active) {
      _syncAnimation();
    }
  }

  void _syncAnimation() {
    if (!_animationsEnabled(context) || !widget.active) {
      _controller
        ..stop()
        ..value = 0;
      return;
    }

    if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.active || !_animationsEnabled(context)) {
      return widget.child;
    }

    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, child) {
        final t = _pulse.value;
        return DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTokens.radiusMd),
            boxShadow: [
              BoxShadow(
                color: widget.glowColor.withValues(alpha: 0.08 + t * 0.14),
                blurRadius: 10 + t * 6,
                spreadRadius: t * 0.5,
              ),
            ],
          ),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

/// Soft pulse on the activity icon while the agent is thinking or using tools.
class ChatPulseIcon extends StatefulWidget {
  const ChatPulseIcon({
    super.key,
    required this.icon,
    required this.color,
    required this.active,
  });

  final IconData icon;
  final Color color;
  final bool active;

  @override
  State<ChatPulseIcon> createState() => _ChatPulseIconState();
}

class _ChatPulseIconState extends State<ChatPulseIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(ChatPulseIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active != widget.active) {
      _syncAnimation();
    }
  }

  void _syncAnimation() {
    if (!_animationsEnabled(context) || !widget.active) {
      _controller
        ..stop()
        ..value = 0;
      return;
    }

    if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.active || !_animationsEnabled(context)) {
      return Icon(widget.icon, size: 18, color: widget.color);
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final scale = 1 + _controller.value * 0.08;
        final opacity = 0.65 + _controller.value * 0.35;
        return Transform.scale(
          scale: scale,
          child: Opacity(opacity: opacity, child: child),
        );
      },
      child: Icon(widget.icon, size: 18, color: widget.color),
    );
  }
}

/// Blinking cursor bar at the end of a streaming assistant reply.
class ChatStreamingCursor extends StatefulWidget {
  const ChatStreamingCursor({super.key, required this.color});

  final Color color;

  @override
  State<ChatStreamingCursor> createState() => _ChatStreamingCursorState();
}

class _ChatStreamingCursorState extends State<ChatStreamingCursor>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 530),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_animationsEnabled(context)) {
      if (!_controller.isAnimating) {
        _controller.repeat(reverse: true);
      }
    } else {
      _controller.value = 1;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_animationsEnabled(context)) {
      return Container(
        width: 2,
        height: 16,
        margin: const EdgeInsets.only(left: 2),
        decoration: BoxDecoration(
          color: widget.color,
          borderRadius: BorderRadius.circular(1),
        ),
      );
    }

    return FadeTransition(
      opacity: _controller,
      child: Container(
        width: 2,
        height: 16,
        margin: const EdgeInsets.only(left: 2),
        decoration: BoxDecoration(
          color: widget.color,
          borderRadius: BorderRadius.circular(1),
        ),
      ),
    );
  }
}
