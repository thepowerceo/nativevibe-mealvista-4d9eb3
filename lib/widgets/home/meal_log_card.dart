import 'package:flutter/material.dart';
import 'package:meal_mirror/models/meal_log.dart';
import 'package:intl/intl.dart';
import 'package:meal_mirror/utils/extensions.dart';
import 'package:meal_mirror/gen_l10n/app_localizations.dart';
import 'package:cached_network_image/cached_network_image.dart';

class MealLogCard extends StatelessWidget {
  final MealLog meal;

  const MealLogCard({super.key, required this.meal});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: ListTile(
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(8.0),
            child: CachedNetworkImage(imageUrl: 
              meal.photoUrl,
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
              })),
          title: Text(
            meal.mealName,
            style: theme.textTheme.titleMedium,
            maxLines: 1,
            overflow: TextOverflow.ellipsis),
          subtitle: Text(
            '${meal.mealType.name.capitalize()} • ${DateFormat.jm().format(meal.createdAt)}',
            style: theme.textTheme.bodyMedium),
          trailing: _buildTrailingWidget(context))));
  }

  Widget _buildTrailingWidget(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppLocalizations appLocalizations = AppLocalizations.of(context)!;

    switch (meal.analysisStatus) {
      case AnalysisStatus.processing:
        return const SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(strokeWidth: 2.5));
      case AnalysisStatus.failed:
        return Tooltip(
          message: meal.lastErrorMessage ?? appLocalizations.analysisFailedTooltip, // l10n: "Analysis failed"
          child: Icon(Icons.error_outline, color: theme.colorScheme.error, semanticLabel: 'Analysis failed'));
      case AnalysisStatus.completed:
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            Text(
              meal.estimatedCalories.toString(),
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