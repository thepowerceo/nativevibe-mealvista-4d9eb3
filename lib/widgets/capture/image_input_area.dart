import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:macro_muse/gen_l10n/app_localizations.dart';

class ImageInputArea extends StatelessWidget {
  final Uint8List? imageBytes;
  final VoidCallback onTap;

  const ImageInputArea({super.key, this.imageBytes, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final localizations = AppLocalizations.of(context)!;

    return AspectRatio(
      aspectRatio: 4 / 3,
      child: GestureDetector(
        onTap: onTap,
        child: Card(
          clipBehavior: Clip.antiAlias,
          elevation: 0,
          color: colorScheme.surfaceContainerHighest.withOpacity(0.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: colorScheme.outline.withOpacity(0.2)),
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: imageBytes != null
                ? _buildImagePreview(imageBytes!)
                : _buildPlaceholder(context, localizations, colorScheme, textTheme),
          ),
        ),
      ),
    );
  }

  Widget _buildImagePreview(Uint8List bytes) {
    return Image.memory(
      bytes,
      key: ValueKey(bytes.hashCode),
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      semanticLabel: 'Selected meal image preview',
    );
  }

  Widget _buildPlaceholder(
    BuildContext context,
    AppLocalizations localizations,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    return Column(
      key: const ValueKey('placeholder'),
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.add_a_photo_outlined,
          size: 64,
          color: colorScheme.onSurface.withOpacity(0.4),
        ),
        const SizedBox(height: 16),
        Text(
          localizations.capturePlaceholderTitle, // l10n: Add a photo of your meal
          style: textTheme.titleLarge?.copyWith(
            color: colorScheme.onSurface.withOpacity(0.8),
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          localizations.capturePlaceholderSubtitle, // l10n: Tap the buttons below to get started
          style: textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurface.withOpacity(0.6),
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}