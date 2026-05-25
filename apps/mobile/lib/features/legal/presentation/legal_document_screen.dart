import 'package:cursimob/app/localization.dart';
import 'package:cursimob/design/tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

enum LegalDocumentKind { terms, privacy }

class LegalDocumentScreen extends StatelessWidget {
  const LegalDocumentScreen({required this.kind, super.key});

  final LegalDocumentKind kind;

  String _assetPath(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    final lang = locale == 'sv' ? 'sv' : 'en'; // Legal copy available in EN/SV only.
    final base = switch (kind) {
      LegalDocumentKind.terms => 'terms',
      LegalDocumentKind.privacy => 'privacy',
    };
    return 'assets/legal/${base}_$lang.md';
  }

  String _title(BuildContext context) {
    final l10n = context.l10n;
    return switch (kind) {
      LegalDocumentKind.terms => l10n.settingsTerms,
      LegalDocumentKind.privacy => l10n.settingsPrivacy,
    };
  }

  Future<void> _openLink(String href) async {
    final uri = Uri.tryParse(href);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_title(context)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: FutureBuilder<String>(
        future: rootBundle.loadString(_assetPath(context)),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return Center(child: Text(context.l10n.legalLoadFailed));
          }
          return Markdown(
            data: snapshot.data!,
            padding: const EdgeInsets.fromLTRB(
              AppTokens.spacingLg,
              AppTokens.spacingSm,
              AppTokens.spacingLg,
              AppTokens.spacing3xl,
            ),
            styleSheet: MarkdownStyleSheet.fromTheme(theme).copyWith(
              h1: theme.textTheme.headlineSmall,
              h2: theme.textTheme.titleLarge,
              p: theme.textTheme.bodyMedium,
              blockSpacing: AppTokens.spacingMd,
              listIndent: AppTokens.spacingLg,
            ),
            onTapLink: (text, href, title) {
              if (href != null) {
                _openLink(href);
              }
            },
          );
        },
      ),
    );
  }
}
