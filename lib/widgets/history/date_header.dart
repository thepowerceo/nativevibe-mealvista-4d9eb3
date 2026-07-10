import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:meal_mirror/gen_l10n/app_localizations.dart';

class DateHeader extends StatelessWidget {
  final DateTime date;

  const DateHeader({super.key, required this.date});

  @override
  Widget build(BuildContext context) {
    final appLocalizations = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    String headerText;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = DateTime(now.year, now.month, now.day - 1);

    if (date.isAtSameMomentAs(today)) {
      headerText = appLocalizations.todayLabel; // l10n: "Today"
    } else if (date.isAtSameMomentAs(yesterday)) {
      headerText = appLocalizations.yesterdayLabel; // l10n: "Yesterday"
    } else {
      headerText = DateFormat.yMMMd().format(date); // e.g., "Jan 1, 2023"
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Text(
        headerText,
        style: textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.bold,
          color: colorScheme.onSurface,
        ),
      ),
    );
  }
}