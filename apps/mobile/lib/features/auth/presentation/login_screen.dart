import 'package:cursimob/app/localization.dart';
import 'package:cursimob/app/providers.dart';
import 'package:cursimob/core/result/error_display.dart';
import 'package:cursimob/design/theme.dart';
import 'package:cursimob/design/tokens.dart';
import 'package:cursimob/design/widgets/auth_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final result = await ref.read(authRepositoryProvider).login(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
    if (!mounted) return;
    setState(() => _loading = false);
    if (result.isOk) {
      ref.invalidate(authSessionProvider);
      ref.invalidate(userProfileProvider);
      final profile = await ref.read(authRepositoryProvider).me();
      if (!mounted) return;
      if (profile.isErr) {
        setState(
          () => _error = localizedErrorMessage(
            context,
            profile.errorOrNull!,
          ),
        );
        return;
      }
      final step = profile.valueOrNull?.onboardingStep ?? 0;
      context.go(step < 4 ? '/onboarding' : '/sessions');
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
      title: l10n.login,
      subtitle: l10n.loginSubtitle,
      actions: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              l10n.loginCta,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: ext.textSecondary,
              ),
            ),
            TextButton(
              onPressed: () => context.push('/register'),
              child: Text(l10n.register),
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
            autofillHints: const [AutofillHints.email],
          ),
          const SizedBox(height: AppTokens.spacingMd),
          TextField(
            controller: _passwordController,
            decoration: InputDecoration(
              labelText: l10n.password,
              prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
            ),
            obscureText: true,
            autofillHints: const [AutofillHints.password],
          ),
          if (_error != null) ...[
            const SizedBox(height: AppTokens.spacingMd),
            _ErrorText(_error!),
          ],
          const SizedBox(height: AppTokens.spacingXl),
          ElevatedButton(
            onPressed: _loading ? null : _submit,
            child: _loading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l10n.login),
          ),
        ],
      ),
    );
  }
}

class _ErrorText extends StatelessWidget {
  const _ErrorText(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(Icons.error_outline_rounded, size: 16, color: theme.colorScheme.error),
        const SizedBox(width: AppTokens.spacingSm),
        Expanded(
          child: Text(
            message,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        ),
      ],
    );
  }
}
