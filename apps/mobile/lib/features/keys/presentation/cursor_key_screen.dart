import 'package:cursimob/app/localization.dart';
import 'package:cursimob/app/providers.dart';
import 'package:cursimob/design/tokens.dart';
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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final body = Padding(
      padding: const EdgeInsets.all(AppTokens.spacingXl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_maskedSuffix != null) ...[
            Card(
              child: ListTile(
                leading: const Icon(Icons.key),
                title: Text(l10n.cursorKeyMasked(_maskedSuffix!)),
                subtitle: Text(l10n.cursorKey),
              ),
            ),
            const SizedBox(height: AppTokens.spacingLg),
          ],
          TextField(
            controller: _keyController,
            decoration: InputDecoration(
              labelText: l10n.cursorKey,
              hintText: l10n.cursorKeyHint,
              suffixIcon: IconButton(
                icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
            obscureText: _obscure,
            autocorrect: false,
          ),
          if (_error != null) ...[
            const SizedBox(height: AppTokens.spacingMd),
            Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ],
          const SizedBox(height: AppTokens.spacingXl),
          ElevatedButton(
            onPressed: _loading ? null : _save,
            child: _loading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l10n.save),
          ),
        ],
      ),
    );

    if (widget.embedded) return body;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.cursorKey),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: body,
    );
  }
}
