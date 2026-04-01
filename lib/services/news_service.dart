import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import '../models/article_model.dart';
import '../core/config/api_keys.dart';

class NewsService {
  final String _newsDataUrl = 'https://newsdata.io/api/1/news';

  Future<List<ArticleModel>> fetchAllNews() async {
    List<ArticleModel> allArticles = [];

    // Primary: NewsData.io
    final newsDataArticles = await fetchFromNewsData();
    allArticles.addAll(newsDataArticles);

    // Secondary: Reddit (if NewsData failed or to provide more options)
    if (allArticles.length < 10) {
      final redditArticles = await fetchFromReddit();
      allArticles.addAll(redditArticles);
    }

    return allArticles;
  }

  Future<List<ArticleModel>> fetchFromNewsData() async {
    final apiKey = ApiKeys.newsDataKey;
    if (apiKey.isEmpty) {
      debugPrint("NEWSDATA API KEY is MISSING.");
      return [];
    }

    final query = 'global OR world OR war OR diplomacy OR conflict OR "international relations" OR "global tensions"';
    final url = Uri.parse(_newsDataUrl).replace(queryParameters: {
      'apikey': apiKey,
      'category': 'politics',
      'q': query,
      'language': 'en',
    });

    try {
      final response = await http.get(url).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final results = data['results'] as List;
        
        return results.map((article) {
          return ArticleModel(
            title: article['title'] ?? '',
            category: 'WORLD NEWS',
            shortSummary: article['description'] ?? '',
            fullSummary: '', // To be filled by AI
            whyItMatters: '', // To be filled by AI
            bullets: [],     // To be filled by AI
            imageUrl: article['image_url'] ?? 'https://images.unsplash.com/photo-1504711434969-e33886168f5c?auto=format&fit=crop&q=80&w=2000',
            sourceName: article['source_name'] ?? 'NewsData.io',
            link: article['link'] ?? '',
            pubDate: article['pubDate'] != null ? DateTime.parse(article['pubDate']) : DateTime.now(),
          );
        }).toList();
      }
    } catch (e) {
      debugPrint("NewsData.io error: $e");
    }
    return [];
  }

  Future<List<ArticleModel>> fetchFromReddit() async {
    final subreddits = ['worldnews', 'internationalrelations', 'globalnews'];
    List<ArticleModel> redditArticles = [];

    for (var sub in subreddits) {
      try {
        final url = Uri.parse('https://www.reddit.com/r/$sub/hot.json?limit=25');
        final response = await http.get(url, headers: {'User-Agent': 'SannicleNewsApp/1.0'});

        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          final children = data['data']['children'] as List;

          for (var child in children) {
            final post = child['data'];
            if (post['is_video'] == true || post['over_18'] == true) continue;

            final title = post['title'] ?? '';
            final description = post['selftext'] ?? '';
            final link = post['url'] ?? '';
            
            String imageUrl = 'https://images.unsplash.com/photo-1504711434969-e33886168f5c?auto=format&fit=crop&q=80&w=2000';
            if (post['preview'] != null && post['preview']['images'] != null && post['preview']['images'].isNotEmpty) {
              imageUrl = post['preview']['images'][0]['source']['url'].replaceAll('&amp;', '&');
            } else if (post['thumbnail'] != null && post['thumbnail'].startsWith('http')) {
              imageUrl = post['thumbnail'];
            }

            redditArticles.add(ArticleModel(
              title: title,
              category: 'WORLD NEWS',
              shortSummary: description,
              fullSummary: '',
              whyItMatters: '',
              bullets: [],
              imageUrl: imageUrl,
              sourceName: 'r/$sub',
              link: link,
              pubDate: DateTime.fromMillisecondsSinceEpoch((post['created_utc'] as num).toInt() * 1000),
            ));
          }
        }
      } catch (e) {
        debugPrint("Reddit error parsing r/$sub: $e");
      }
    }
    return redditArticles;
  }
}
