import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/article.dart';
import '../../core/theme.dart';
import '../../shared/widgets.dart';
import 'package:intl/intl.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/edition_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final editionState = ref.watch(editionProvider);
    final issueState = ref.watch(issueNumberProvider);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(left: 16.0, right: 16.0, bottom: 120.0), // Padding for MiniPlayer
          child: Column(
            children: [
              NewspaperHeader(
                dateString: DateFormat('EEEE, MMMM d, yyyy').format(DateTime.now()),
                issueNumber: issueState.value ?? '1',
              ),
              const SizedBox(height: 8),
              
              // Handle async state
              editionState.when(
                loading: () => Padding(
                  padding: const EdgeInsets.all(48.0),
                  child: Center(
                    child: CircularProgressIndicator(color: theme.colorScheme.primary),
                  ),
                ),
                error: (error, _) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 48.0, horizontal: 24.0),
                  child: Column(
                    children: [
                      Text(
                        "Connection Lost or AI Error",
                        style: AppTheme.textTheme.titleLarge?.copyWith(
                          color: Colors.redAccent,
                          fontFamily: AppTheme.headingFont,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "We are currently unable to reach the dispatch office. Please ensure your API key is valid or try again later.",
                        style: AppTheme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => ref.read(editionProvider.notifier).generateNewEdition(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.colorScheme.primary,
                          foregroundColor: theme.colorScheme.surface,
                        ),
                        child: const Text("Retry Dispatch"),
                      ),
                    ],
                  ),
                ),
                data: (articles) => Column(
                  children: [
                    ...articles.asMap().entries.map((entry) {
                      final index = entry.key;
                      final article = entry.value;
                      return TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.0, end: 1.0),
                        duration: Duration(milliseconds: 300 + (index * 100)),
                        builder: (context, value, child) {
                          return Opacity(
                            opacity: value,
                            child: Transform.translate(
                              offset: Offset(0, 20 * (1 - value)),
                              child: _buildArticleBlock(context, article),
                            ),
                          );
                        },
                      );
                    }),
                    const SignatureFooter(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildArticleBlock(BuildContext context, Article article) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: () {
        context.push('/article', extra: article);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 24.0),
        decoration: BoxDecoration(
          border: Border.all(color: theme.dividerTheme.color ?? AppTheme.borders, width: 1.0),
          color: theme.colorScheme.surface.withValues(alpha: 0.05), // Subtle tint
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Headline - Moved back into a padding container
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Text(
                article.title.toTitleCase(),
                textAlign: TextAlign.center,
                style: AppTheme.textTheme.displayMedium?.copyWith(
                  fontSize: 28,
                  height: 1.1,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ),
            // Image/Grayscale Filter optimized with caching
            if (article.imageUrl.isNotEmpty)
              ColorFiltered(
                colorFilter: const ColorFilter.matrix([
                  0.2126, 0.7152, 0.0722, 0, 0,
                  0.2126, 0.7152, 0.0722, 0, 0,
                  0.2126, 0.7152, 0.0722, 0, 0,
                  0,      0,      0,      1, 0,
                ]),
                child: CachedNetworkImage(
                  imageUrl: article.imageUrl,
                  height: 200,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    height: 200,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.1),
                    child: const Center(child: Icon(Icons.image_outlined, color: Colors.grey)),
                  ),
                  errorWidget: (context, url, error) => Container(
                    height: 200,
                    color: Colors.grey[400],
                    child: const Center(child: Icon(Icons.error_outline)),
                  ),
                ),
              ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
