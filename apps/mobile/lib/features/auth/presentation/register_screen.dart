import 'package:cursimob/app/localization.dart';
import 'package:cursimob/app/providers.dart';
import 'package:cursimob/design/theme.dart';
import 'package:cursimob/design/tokens.dart';
import 'package:cursimob/design/widgets/auth_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _loading = false;
  bool _acceptedLegal = false;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_acceptedLegal) {
      setState(() => _error = context.l10n.registerAcceptRequired);
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    final locale = ref.read(localeProvider)?.languageCode ?? 'en';
    final result = await ref.read(authRepositoryProvider).register(
          email: _emailController.text.trim(),
          password: _passwordController.text,
          locale: locale,
        );
    if (!mounted) return;
    setState(() => _loading = false);
    if (result.isOk) {
      ref.invalidate(authSessionProvider);
      context.go('/onboarding');
      return;
    }
    setState(
      () =>
          _error = result.errorOrNull?.message ?? context.l10n.errorGeneric,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final ext = AppThemeExtension.of(context);

    return AuthShell(
      title: l10n.register,
      subtitle: l10n.registerSubtitle,
      actions: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              l10n.registerCta,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: ext.textSecondary,
              ),
            ),
            TextButton(
              onPressed: () => context.pop(),
              child: Text(l10n.login),
            ),
          ],
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _emailController,
            decoration: InputDecoration(
              labelText: l10n.email,
              prefixIcon: const Icon(Icons.alternate_email_rounded, size: 20),
            ),
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: AppTokens.spacingMd),
          TextField(
            controller: _passwordController,
            decoration: InputDecoration(
              labelText: l10n.password,
              prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
            ),
            obscureText: true,
          ),
          const SizedBox(height: AppTokens.spacingMd),
          _LegalConsentRow(
            accepted: _acceptedLegal,
            onChanged: (value) => setState(() {
              _acceptedLegal = value ?? false;
              if (_acceptedLegal) _error = null;
            }),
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
            onPressed: _loading || !_acceptedLegal ? null : _submit,
            child: _loading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l10n.register),
          ),
        ],
      ),
    );
  }
}

class _LegalConsentRow extends StatelessWidget {
  const _LegalConsentRow({
    required this.accepted,
    required this.onChanged,
  });

  final bool accepted;
  final ValueChanged<bool?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final linkStyle = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.primary,
      fontWeight: FontWeight.w600,
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Checkbox(
          value: accepted,
          onChanged: onChanged,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: AppTokens.spacingSm),
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('${l10n.registerLegalConsentLead} '),
                GestureDetector(
                  onTap: () => context.push('/legal/terms'),
                  child: Text(l10n.settingsTerms, style: linkStyle),
                ),
                Text(' ${l10n.registerLegalConsentAnd} '),
                GestureDetector(
                  onTap: () => context.push('/legal/privacy'),
                  child: Text(l10n.settingsPrivacy, style: linkStyle),
                ),
                const Text('.'),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
