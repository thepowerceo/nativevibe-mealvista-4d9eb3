import 'package:flutter/material.dart';
import 'package:macro_muse/models/meal_log.dart';
import 'package:intl/intl.dart';
import 'package:macro_muse/utils/extensions.dart';
import 'package:macro_muse/gen_l10n/app_localizations.dart';
import 'package:cached_network_image/cached_network_image.dart';

class MealLogCard extends StatelessWidget {
  final MealLog meal;
  final VoidCallback? onTap;

  const MealLogCard({super.key, required this.meal, this.onTap});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Card(
      child: InkWell(
        onTap: onTap, // USER_DECISION: Added onTap to navigate to analysis screen
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: ListTile(
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(8.0),
              child: CachedNetworkImage(
                imageUrl: meal.photoUrl,
                width: 56,
                height: 56,
                fit: BoxFit.cover,
                // semanticLabel is not a direct parameter of CachedNetworkImage
                progressIndicatorBuilder: (BuildContext context, String url, DownloadProgress progress) {
                  if (progress.progress == null || progress.progress == 1.0) return const SizedBox.shrink();
                  return Container(
                    width: 56,
                    height: 56,
                    color: theme.colorScheme.surfaceContainerHighest,
                    child: const Center(child: CircularProgressIndicator(strokeWidth: 2)));
                },
                errorWidget: (BuildContext context, String url, dynamic error) {
                  return Container(
                    width: 56,
                    height: 56,
                    color: theme.colorScheme.surfaceContainerHighest,
                    child: Icon(Icons.image_not_supported_outlined, color: theme.colorScheme.onSurface.withOpacity(0.5)));
                },
                semanticLabel: meal.mealName, // USER_DECISION: Added semanticLabel for accessibility
              ),
            ),
            title: Text(
              meal.mealName,
              style: theme.textTheme.titleMedium,
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
            subtitle: Text(
              '${meal.mealType.name.capitalize()} • ${DateFormat.jm().format(meal.capturedAt)}',
              style: theme.textTheme.bodyMedium),
            trailing: _buildTrailingWidget(context),
          ),
        ),
      ),
    );
  }

  Widget _buildTrailingWidget(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppLocalizations appLocalizations = AppLocalizations.of(context)!;

    switch (meal.analysisStatus) {
      case AnalysisStatus.pendingUpload:
      case AnalysisStatus.analyzing:
        return const SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(strokeWidth: 2.5));
      case AnalysisStatus.failed:
        return Tooltip(
          message: meal.lastErrorMessage ?? appLocalizations.analysisFailedTooltip, // l10n: "Analysis failed"
          child: Icon(Icons.error_outline, color: theme.colorScheme.error, semanticLabel: appLocalizations.analysisFailedTooltip)); // USER_DECISION: Added semanticLabel for accessibility
      case AnalysisStatus.completed:
      case AnalysisStatus.edited:
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            Text(
              meal.estimatedCalories.toInt().toString(),
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.bold)),
            Text(
              appLocalizations.caloriesLabel, // l10n: "kcal"
              style: theme.textTheme.bodySmall),
          ]);
    }
  }
}