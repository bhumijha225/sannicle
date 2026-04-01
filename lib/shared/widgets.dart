import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../core/constants.dart';

extension TitleCaseExtension on String {
  String toTitleCase() {
    if (trim().isEmpty) return this;
    
    // Normalizing string: split by space
    final words = toLowerCase().split(' ');
    final capitalized = words.map((word) {
      if (word.isEmpty) return word;
      return word[0].toUpperCase() + word.substring(1);
    }).join(' ');
    
    return capitalized;
  }
}

class VintageDivider extends StatelessWidget {
  final double thickness;
  final double spacing;

  const VintageDivider({
    super.key,
    this.thickness = 1.0,
    this.spacing = 16.0,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: spacing),
      child: Divider(
        color: Theme.of(context).dividerTheme.color ?? AppTheme.borders,
        thickness: thickness,
        height: thickness,
      ),
    );
  }
}

class DoubleVintageDivider extends StatelessWidget {
  final double spacing;
  const DoubleVintageDivider({super.key, this.spacing = 16.0});

  @override
  Widget build(BuildContext context) {
    final dividerColor = Theme.of(context).dividerTheme.color ?? AppTheme.borders;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: spacing),
      child: Column(
        children: [
          Divider(color: dividerColor, thickness: 2.0, height: 2.0),
          const SizedBox(height: 2),
          Divider(color: dividerColor, thickness: 1.0, height: 1.0),
        ],
      ),
    );
  }
}

class NewspaperHeader extends StatelessWidget {
  final String dateString;
  final String issueNumber;

  const NewspaperHeader({
    super.key,
    required this.dateString,
    required this.issueNumber,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 16),
        Text(
          AppConstants.appName,
          textAlign: TextAlign.center,
          style: AppTheme.textTheme.displayLarge?.copyWith(
            fontSize: 54,
            color: theme.colorScheme.primary,
          ),
        ),
        const DoubleVintageDivider(spacing: 8.0),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Issue No. $issueNumber',
              style: AppTheme.textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.bold,
                letterSpacing: 1.0,
                fontStyle: FontStyle.normal,
                color: theme.colorScheme.primary,
              ),
            ),
            Text(
              dateString,
              style: AppTheme.textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.bold,
                letterSpacing: 1.0,
                fontStyle: FontStyle.normal,
                color: theme.colorScheme.primary,
              ),
            ),
          ],
        ),
        const VintageDivider(thickness: 1.0, spacing: 8.0),
        Text(
          "Today's Edition",
          textAlign: TextAlign.center,
          style: AppTheme.textTheme.headlineMedium?.copyWith(
            letterSpacing: 2.0,
            fontSize: 16,
            color: theme.colorScheme.primary,
          ),
        ),
        const DoubleVintageDivider(spacing: 8.0),
      ],
    );
  }
}

class SignatureFooter extends StatelessWidget {
  const SignatureFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    return Column(
      children: [
        const VintageDivider(thickness: 1.0, spacing: 24.0),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            InkWell(
              onTap: () {
                GoRouter.of(context).push('/about');
              },
              child: Text(
                AppConstants.footerText,
                style: AppTheme.textTheme.labelSmall?.copyWith(
                  fontStyle: FontStyle.normal,
                  decoration: TextDecoration.underline,
                  color: onSurface,
                ),
              ),
            ),
            const SizedBox(width: 32),
            IconButton(
              icon: const Icon(Icons.settings_outlined),
              iconSize: 28,
              color: onSurface,
              onPressed: () {
                GoRouter.of(context).push('/settings');
              },
              tooltip: 'Settings',
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          AppConstants.signature,
          style: AppTheme.textTheme.labelSmall?.copyWith(
            fontStyle: FontStyle.italic,
            color: onSurface.withValues(alpha: 0.8),
          ),
        ),
        const SizedBox(height: 32),
      ],
    );
  }
}
