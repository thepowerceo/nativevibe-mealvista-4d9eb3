import 'package:flutter/material.dart';
import 'package:macro_muse/gen_l10n/app_localizations.dart';

class AnalysisErrorView extends StatelessWidget {
  final String errorMessage;
  final VoidCallback onRetry;

  const AnalysisErrorView({
    super.key,
    required this.errorMessage,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 96,
              color: colorScheme.error,
            ),
            const SizedBox(height: 24),
            Text(
              localizations.analysisErrorTitle, // l10n: "Analysis Failed"
              style: textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              errorMessage,
              style: textTheme.bodyLarge?.copyWith(
                    color: colorScheme.onSurface.withOpacity(0.7),
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: onRetry,
              child: Text(localizations.analysisRetryButton), // l10n: "Retry Analysis"
            ),
          ],
        ),
      ),
    );
  }
}