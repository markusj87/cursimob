import 'package:cursimob/app/localization.dart';
import 'package:cursimob/app/providers.dart';
import 'package:cursimob/design/theme.dart';
import 'package:cursimob/design/tokens.dart';
import 'package:cursimob/design/widgets/app_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class CursorKeyScreen extends ConsumerStatefulWidget {
  const CursorKeyScreen({
    super.key,
    this.embedded = false,
    this.onKeyConfigured,
  });

  final bool embedded;
  final VoidCallback? onKeyConfigured;

  @override
  ConsumerState<CursorKeyScreen> createState() => _CursorKeyScreenState();
}

class _CursorKeyScreenState extends ConsumerState<CursorKeyScreen> {
  final _keyController = TextEditingController();
  bool _loading = false;
  bool _obscure = true;
  String? _maskedSuffix;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadStatus();
  }

  @override
  void dispose() {
    _keyController.dispose();
    super.dispose();
  }

  Future<void> _loadStatus() async {
    final result = await ref.read(keysRepositoryProvider).getStatus();
    if (!mounted) return;
    final status = result.valueOrNull;
    if (status != null && status.valid) {
      setState(() => _maskedSuffix = status.maskedSuffix);
      widget.onKeyConfigured?.call();
    }
  }

  Future<void> _save() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final result = await ref.read(keysRepositoryProvider).saveKey(
          _keyController.text.trim(),
        );
    if (!mounted) return;
    setState(() => _loading = false);
    if (result.isOk) {
      setState(() {
        _maskedSuffix = result.valueOrNull?.maskedSuffix;
        _keyController.clear();
      });
      widget.onKeyConfigured?.call();
      if (!widget.embedded) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.save)),
        );
      }
      return;
    }
    setState(() => _error = result.errorOrNull?.message);
  }

  Future<void> _confirmDelete() async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.cursorKeyDeleteConfirmTitle),
        content: Text(l10n.cursorKeyDeleteConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.cursorKeyDeleteConfirmAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _deleteKey();
  }

  Future<void> _deleteKey() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final result = await ref.read(keysRepositoryProvider).deleteKey();
    if (!mounted) return;
    setState(() {
      _loading = false;
      if (result.isOk) {
        _maskedSuffix = null;
        _keyController.clear();
      } else {
        _error = result.errorOrNull?.message ?? context.l10n.cursorKeyDeleteFailed;
      }
    });
    if (result.isOk && !widget.embedded) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.cursorKeyDeleteSuccess)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final ext = AppThemeExtension.of(context);

    final body = ListView(
      padding: EdgeInsets.fromLTRB(
        widget.embedded ? AppTokens.spacingXl : AppTokens.spacingLg,
        AppTokens.spacingLg,
        widget.embedded ? AppTokens.spacingXl : AppTokens.spacingLg,
        AppTokens.spacingXl,
      ),
      children: [
        if (_maskedSuffix != null) ...[
          AppCard(
            background: ext.successSoft,
            borderColor: ext.success.withValues(alpha: 0.4),
            padding: const EdgeInsets.all(AppTokens.spacingLg),
            child: Row(
              children: [
                Icon(
                  Icons.check_circle_rounded,
                  color: ext.success,
                  size: 24,
                ),
                const SizedBox(width: AppTokens.spacingMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.cursorKeyMasked(_maskedSuffix!),
                        style: theme.textTheme.titleSmall,
                      ),
                      Text(
                        l10n.cursorKey,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: ext.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTokens.spacingLg),
        ],
        Text(
          l10n.cursorKey,
          style: theme.textTheme.titleSmall?.copyWith(
            color: ext.textSecondary,
          ),
        ),
        const SizedBox(height: AppTokens.spacingSm),
        TextField(
          controller: _keyController,
          decoration: InputDecoration(
            hintText: l10n.cursorKeyHint,
            prefixIcon: const Icon(Icons.vpn_key_outlined, size: 20),
            suffixIcon: IconButton(
              icon: Icon(
                _obscure
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                size: 20,
              ),
              onPressed: () => setState(() => _obscure = !_obscure),
            ),
          ),
          obscureText: _obscure,
          autocorrect: false,
        ),
        if (_error != null) ...[
          const SizedBox(height: AppTokens.spacingMd),
          Row(
            children: [
              Icon(
                Icons.error_outline_rounded,
                size: 16,
                color: theme.colorScheme.error,
              ),
              const SizedBox(width: AppTokens.spacingSm),
              Expanded(
                child: Text(
                  _error!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: AppTokens.spacingXl),
        ElevatedButton(
          onPressed: _loading ? null : _save,
          child: _loading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Text(l10n.save),
        ),
        if (_maskedSuffix != null) ...[
          const SizedBox(height: AppTokens.spacingMd),
          OutlinedButton(
            onPressed: _loading ? null : _confirmDelete,
            style: OutlinedButton.styleFrom(
              foregroundColor: theme.colorScheme.error,
              side: BorderSide(color: theme.colorScheme.error.withValues(alpha: 0.5)),
            ),
            child: Text(l10n.cursorKeyDelete),
          ),
        ],
      ],
    );

    if (widget.embedded) return body;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.cursorKey),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: body,
    );
  }
}
