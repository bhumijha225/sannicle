import '../models/article_model.dart';

class CurationService {
  /// Deduplicate, filter, and score articles to select EXACTLY 5.
  Future<List<ArticleModel>> curate(List<ArticleModel> allArticles) async {
    if (allArticles.isEmpty) return [];

    // 1. Deduplicate by title similarity (simple case-insensitive containment/match)
    final List<ArticleModel> uniqueArticles = _deduplicate(allArticles);

    // 2. Filter out unwanted content
    final List<ArticleModel> filteredArticles = _filter(uniqueArticles);

    // 3. Score and select top 5
    final List<ArticleModel> scoredArticles = _scoreAndSort(filteredArticles);

    // 4. Return EXACTLY 5 (or fewer if less than 5 available)
    return scoredArticles.take(5).toList();
  }

  List<ArticleModel> _deduplicate(List<ArticleModel> articles) {
    final List<ArticleModel> result = [];
    final Set<String> titles = {};

    for (var article in articles) {
      final normalizedTitle = article.title.toLowerCase().trim();
      bool isDuplicate = false;
      
      for (var existingTitle in titles) {
        // Simple similarity: exact match or one starts within another
        if (normalizedTitle == existingTitle || 
            normalizedTitle.contains(existingTitle) ||
            existingTitle.contains(normalizedTitle)) {
          isDuplicate = true;
          break;
        }
      }

      if (!isDuplicate) {
        result.add(article);
        titles.add(normalizedTitle);
      }
    }
    return result;
  }

  List<ArticleModel> _filter(List<ArticleModel> articles) {
    final List<String> unwantedKeywords = [
      'stocks', 'market rally', 'earnings report', 'clickbait', 
      'crypto', 'bitcoin', 'celebrity', 'entertainment', 'bollywood', 'hollywood',
      'shopping', 'deal', 'discount'
    ];

    return articles.where((article) {
      final content = '${article.title} ${article.shortSummary}'.toLowerCase();
      
      // Filter out business/finance/stock heavy news that isn't globally significant
      if (content.contains('stock') && !content.contains('sanction') && !content.contains('trade war')) {
        return false;
      }

      for (var keyword in unwantedKeywords) {
        if (content.contains(keyword)) return false;
      }

      return true;
    }).toList();
  }

  List<ArticleModel> _scoreAndSort(List<ArticleModel> articles) {
    final List<MapEntry<ArticleModel, int>> scored = articles.map((a) {
      int score = 0;
      final content = '${a.title} ${a.shortSummary}'.toLowerCase();

      // Global keywords
      final geoKeywords = [
        'global', 'international', 'diplomacy', 'un ', 'nato', 'sanction', 'treaty', 
        'summit', 'conflict', 'war', 'military', 'border', 'election', 
        'china', 'russia', 'usa', 'us ', 'israel', 'iran', 'taiwan', 'ukraine'
      ];

      for (var keyword in geoKeywords) {
        if (content.contains(keyword)) score += 5;
      }

      // Bonus for source reliability or impact
      if (content.contains('nuclear') || content.contains('invasion')) score += 10;
      if (content.contains('global') || content.contains('historic')) score += 3;

      return MapEntry(a, score);
    }).toList();

    // Sort by score descending
    scored.sort((a, b) => b.value.compareTo(a.value));

    return scored.map((e) => e.key).toList();
  }
}
