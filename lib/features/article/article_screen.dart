import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../models/article.dart';
import '../../core/theme.dart';
import '../../shared/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/edition_provider.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ArticleScreen extends ConsumerWidget {
  const ArticleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final editionState = ref.watch(editionProvider);
    
    // 1. Retrieve article safely from GoRouter
    final article = GoRouterState.of(context).extra as Article?;

    // 2. Add null safety / Fallback UI
    if (article == null) {
      return Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: AppBar(
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: theme.colorScheme.onSurface),
            onPressed: () => context.pop(),
          ),
          title: const Text("Article Not Found"),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.description_outlined, size: 64, color: Colors.grey),
              const SizedBox(height: 16),
              Text(
                "No article available",
                style: AppTheme.textTheme.displayMedium?.copyWith(fontSize: 24),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  ref.read(editionProvider.notifier).generateNewEdition();
                  context.go('/home');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: theme.colorScheme.surface,
                ),
                child: const Text("Retry Dispatch"),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => context.pop(),
                child: const Text("Go Back"),
              ),
            ],
          ),
        ),
      );
    }

    final formattedDate = DateFormat('MMMM d, yyyy').format(article.pubDate);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: theme.colorScheme.onSurface),
          onPressed: () => context.pop(),
        ),
        title: Text(
          "Article",
          style: AppTheme.textTheme.labelSmall?.copyWith(
            fontWeight: FontWeight.bold,
            letterSpacing: 2.0,
            fontSize: 14,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.volume_up, color: theme.colorScheme.onSurface),
            onPressed: () {
              int? index;
              editionState.whenData((articles) {
                index = articles.indexWhere((a) => a.title == article.title);
              });
              
              if (index != null && index != -1) {
                context.push('/audio?index=$index');
              } else {
                context.push('/audio');
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(left: 16.0, right: 16.0, bottom: 120.0), // Extra bottom padding for MiniPlayer
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const VintageDivider(thickness: 2.0, spacing: 8.0),
            Text(
              article.category.toTitleCase(),
              style: AppTheme.textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              article.title.toTitleCase(),
              textAlign: TextAlign.center,
              style: AppTheme.textTheme.displayMedium?.copyWith(
                fontSize: 32,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "${article.sourceName} • $formattedDate",
              textAlign: TextAlign.center,
              style: AppTheme.textTheme.labelSmall?.copyWith(
                fontStyle: FontStyle.italic,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 16),
            // Black and White Vintage Filter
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
                  height: 250,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    height: 250,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.05),
                    child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                  ),
                  errorWidget: (context, url, error) =>
                      Container(height: 250, color: Colors.grey[300], child: const Icon(Icons.image_not_supported)),
                ),
              ),
            const VintageDivider(thickness: 1.0, spacing: 16.0),
            
            // Main Content: Priority: fullSummary > shortSummary
            Text(
              article.fullSummary.isNotEmpty ? article.fullSummary : article.shortSummary,
              style: AppTheme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurface,
              ),
              textAlign: TextAlign.justify,
            ),
            const SizedBox(height: 24),
            
            // Why it matters section
            if (article.whyItMatters.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(12.0),
                decoration: BoxDecoration(
                  border: Border.all(color: theme.dividerTheme.color ?? AppTheme.borders, width: 1.0),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Why It Matters",
                      style: AppTheme.textTheme.headlineMedium?.copyWith(
                        letterSpacing: 1.0,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      article.whyItMatters,
                      style: AppTheme.textTheme.bodyMedium?.copyWith(
                        fontStyle: FontStyle.italic,
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 24),
            
            // Key Points
            if (article.bullets.isNotEmpty) ...[
              Text(
                "Key Points",
                style: AppTheme.textTheme.headlineMedium?.copyWith(
                  letterSpacing: 1.0,
                  fontSize: 18,
                ),
              ),
              const VintageDivider(thickness: 1.0, spacing: 8.0),
              ...article.bullets.map((bullet) => Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("• ", style: TextStyle(fontSize: 18.0, color: theme.colorScheme.onSurface)),
                    Expanded(
                      child: Text(
                        bullet,
                        style: AppTheme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.9),
                        ),
                      ),
                    ),
                  ],
                ),
              )),
            ],
            const SignatureFooter(),
          ],
        ),
      ),
    );
  }
}
