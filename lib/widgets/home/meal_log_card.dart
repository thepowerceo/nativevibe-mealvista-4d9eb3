import 'package:flutter/material.dart';
import 'package:macro_muse/models/meal_entry.dart'; // Changed from macro_muse/models/meal_log.dart
import 'package:intl/intl.dart';
import 'package:macro_muse/gen_l10n/app_localizations.dart'; // Changed from macro_muse/gen_l10n/app_localizations.dart
import 'package:cached_network_image/cached_network_image.dart';

class MealLogCard extends StatelessWidget {
  final MealEntry meal;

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
            child: meal.imageUrl.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: meal.imageUrl,
                    width: 56,
                    height: 56,
                    fit: BoxFit.cover,
                    progressIndicatorBuilder: (BuildContext context, String url, DownloadProgress progress) {
                      if (progress.progress == null || progress.progress == 1.0) return const SizedBox.shrink();
                      return Container(
                        width: 56,
                        height: 56,
                        color: theme.colorScheme.surfaceContainerHighest,
                        child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                      );
                    },
                    errorWidget: (BuildContext context, String url, dynamic error) {
                      return Container(
                        width: 56,
                        height: 56,
                        color: theme.colorScheme.surfaceContainerHighest,
                        child: Icon(Icons.image_not_supported_outlined, color: theme.colorScheme.onSurface.withOpacity(0.5)),
                      );
                    },
                  )
                : Container(
                    width: 56,
                    height: 56,
                    color: theme.colorScheme.surfaceContainerHighest,
                    child: Icon(
                      Icons.fastfood_outlined,
                      color: theme.colorScheme.onSurface.withOpacity(0.4),
                      size: 32,
                    ), // Placeholder for manual entry
                  ),
          ),
          title: Text(
            meal.mealName,
            style: theme.textTheme.titleMedium,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(
            '${meal.mealType.name.capitalize()} • ${DateFormat.jm().format(meal.capturedAt)}',
            style: theme.textTheme.bodyMedium,
          ),
          trailing: _buildTrailingWidget(context),
        ),
      ),
    );
  }

  Widget _buildTrailingWidget(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppLocalizations appLocalizations = AppLocalizations.of(context)!;

    switch (meal.analysisStatus) {
      case 'analyzing':
      case 'pending':
        return const SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(strokeWidth: 2.5),
        );
      case 'failed':
        return Tooltip(
          message: meal.lastErrorMessage ?? appLocalizations.analysisFailedTooltip, // l10n: "Analysis failed"
          child: Icon(Icons.error_outline, color: theme.colorScheme.error, semanticLabel: 'Analysis failed'),
        );
      case 'completed':
      default:
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            Text(
              meal.estimatedCalories?.toStringAsFixed(0) ?? '--',
              style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            Text(
              appLocalizations.caloriesLabel, // l10n: "kcal"
              style: theme.textTheme.bodySmall,
            ),
          ],
        );
    }
  }
}

extension StringExtension on String {
  String capitalize() {
    return "${this[0].toUpperCase()}${substring(1)}";
  }
}