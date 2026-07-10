import 'package:flutter/material.dart';
import 'package:macro_muse/gen_l10n/app_localizations.dart';

class AnalysisDetailCard extends StatelessWidget {
  final double? protein;
  final double? carbs;
  final double? fat;
  final List<Map<String, dynamic>> identifiedItems;

  const AnalysisDetailCard({
    super.key,
    this.protein,
    this.carbs,
    this.fat,
    this.identifiedItems = const [],
  });

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              localizations.nutritionBreakdownTitle, // l10n: "Nutrition Breakdown"
              style: textTheme.titleLarge,
            ),
            const SizedBox(height: 16.0),
            _buildNutrientRow(localizations.proteinLabel, protein, 'g', colorScheme.primary), // l10n: "Protein"
            _buildNutrientRow(localizations.carbsLabel, carbs, 'g', colorScheme.tertiary), // l10n: "Carbs"
            _buildNutrientRow(localizations.fatLabel, fat, 'g', colorScheme.secondary), // l10n: "Fat"
            if (identifiedItems.isNotEmpty) ...[
              const SizedBox(height: 24.0),
              Text(
                localizations.identifiedItemsTitle, // l10n: "Identified Items"
                style: textTheme.titleMedium,
              ),
              const SizedBox(height: 12.0),
              ...identifiedItems.map((item) => _buildIdentifiedItem(item, textTheme, colorScheme)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildNutrientRow(String label, double? value, String unit, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 16, color: color),
          ),
          Text(
            value != null ? '${value.toStringAsFixed(1)} $unit' : '-- $unit',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }

  Widget _buildIdentifiedItem(Map<String, dynamic> item, TextTheme textTheme, ColorScheme colorScheme) {
    final String name = item['name'] as String? ?? 'N/A';
    final double calories = (item['estimated_calories'] as num?)?.toDouble() ?? 0.0;
    final String portion = item['portion_text'] as String? ?? '';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              '$name ${portion.isNotEmpty ? '($portion)' : ''}',
              style: textTheme.bodyMedium,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            '${calories.toStringAsFixed(0)} kcal',
            style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold, color: colorScheme.onSurface.withOpacity(0.8)),
          ),
        ],
      ),
    );
  }
}