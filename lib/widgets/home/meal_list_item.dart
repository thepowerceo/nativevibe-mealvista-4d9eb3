import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:macro_muse/gen_l10n/app_localizations.dart';
import 'package:macro_muse/models/meal_entry.dart';

class MealListItem extends StatelessWidget {
  final MealEntry mealEntry;
  final VoidCallback onTap;

  const MealListItem({super.key, required this.mealEntry, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final localizations = AppLocalizations.of(context)!;

    return Card(
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.05),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Row(
          children: [
            Hero(
              tag: 'meal-image-${mealEntry.id}',
              child: mealEntry.imageUrl.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: mealEntry.imageUrl,
                      width: 100,
                      height: 100,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        color: colorScheme.surfaceContainerHighest,
                        child: const Center(child: CircularProgressIndicator()),
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: colorScheme.surfaceContainerHighest,
                        child: Icon(
                          Icons.broken_image_outlined,
                          color: colorScheme.onSurface.withOpacity(0.4),
                        ),
                      ),
                    )
                  : Container(
                      width: 100,
                      height: 100,
                      color: colorScheme.surfaceContainerHighest,
                      child: Icon(
                        Icons.fastfood_outlined,
                        color: colorScheme.onSurface.withOpacity(0.4),
                        size: 48,
                      ), // Placeholder for manual entry
                    ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      mealEntry.mealName,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    _buildStatusChip(context, localizations),
                    const SizedBox(height: 6),
                    Text(
                      _formatDateTime(mealEntry.capturedAt),
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurface.withOpacity(0.6),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: Icon(
                Icons.chevron_right,
                color: colorScheme.onSurface.withOpacity(0.4),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(BuildContext context, AppLocalizations localizations) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    String text;
    Color backgroundColor;
    Color foregroundColor;
    IconData? icon;

    switch (mealEntry.analysisStatus) {
      case 'pending':
      case 'analyzing':
        text = localizations.mealItemAnalysisPending; // l10n: Analyzing...
        backgroundColor = colorScheme.secondaryContainer;
        foregroundColor = colorScheme.onSecondaryContainer;
        icon = Icons.hourglass_top_rounded;
        break;
      case 'failed':
        text = localizations.mealItemAnalysisFailed; // l10n: Analysis Failed
        backgroundColor = colorScheme.errorContainer;
        foregroundColor = colorScheme.onErrorContainer;
        icon = Icons.error_outline_rounded;
        break;
      case 'completed':
      default:
        final calories = mealEntry.estimatedCalories?.toInt() ?? 0;
        text = localizations.mealItemCalories(calories); // l10n: {calories} kcal
        backgroundColor = colorScheme.primaryContainer;
        foregroundColor = colorScheme.onPrimaryContainer;
        icon = Icons.check_circle_outline_rounded;
    }

    return Chip(
      avatar: icon != null
          ? Icon(icon, size: 16, color: foregroundColor.withOpacity(0.8))
          : null,
      label: Text(text),
      labelStyle: textTheme.labelMedium?.copyWith(color: foregroundColor),
      backgroundColor: backgroundColor,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      side: BorderSide.none,
    );
  }

  String _formatDateTime(DateTime dt) {
    final now = DateTime.now();
    if (dt.year == now.year && dt.month == now.month && dt.day == now.day) {
      // Today
      return 'Today at ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
    }
    // Other days
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}