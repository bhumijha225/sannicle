import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/article_model.dart';
import '../models/edition_model.dart';
import 'news_service.dart';
import 'curation_service.dart';
import 'summarization_service.dart';

class EditionManager {
  final _newsService = NewsService();
  final _curationService = CurationService();
  final _summarizationService = SummarizationService();

  static const String _kEditionKey = 'sannicle_current_edition';
  static const String _kLastFetchKey = 'sannicle_last_fetch_time';

  /// Gets the current edition from cache or generates a new one if needed.
  Future<List<ArticleModel>> getLatestEdition() async {
    final prefs = await SharedPreferences.getInstance();
    
    // 1. Determine current edition ID based on IST
    final nowIst = _getNowIst();
    final targetEditionId = _getEditionId(nowIst);
    
    // 2. Check local cache
    final cachedData = prefs.getString(_kEditionKey);
    if (cachedData != null) {
      try {
        final edition = EditionModel.fromJson(json.decode(cachedData));
        if (edition.id == targetEditionId) {
          debugPrint("Serving cached edition: ${edition.id}");
          return edition.articles;
        }
      } catch (e) {
        debugPrint("Error parsing cached edition: $e");
      }
    }

    // 3. If cache missing or outdated, generate new edition
    return await _generateAndCacheEdition(targetEditionId, nowIst, prefs);
  }

  Future<List<ArticleModel>> _generateAndCacheEdition(
    String editionId, 
    DateTime nowIst, 
    SharedPreferences prefs
  ) async {
    debugPrint("Generating new edition: $editionId");
    
    try {
      // Step A: Fetch raw news
      final rawArticles = await _newsService.fetchAllNews();
      if (rawArticles.isEmpty) return [];

      // Step B: Curate top 5
      final curatedArticles = await _curationService.curate(rawArticles);
      if (curatedArticles.isEmpty) return [];

      // Step C: AI Summarization
      final summarizedArticles = await _summarizationService.summarizeArticles(curatedArticles);

      // Step D: Create and store edition
      final dateStr = "${nowIst.year}-${nowIst.month.toString().padLeft(2, '0')}-${nowIst.day.toString().padLeft(2, '0')}";
      final type = nowIst.hour >= 7 && nowIst.hour < 19 ? EditionType.morning : EditionType.evening;
      
      final edition = EditionModel(
        date: dateStr,
        type: type,
        articles: summarizedArticles,
        createdAt: DateTime.now(),
      );

      await prefs.setString(_kEditionKey, json.encode(edition.toJson()));
      await prefs.setString(_kLastFetchKey, DateTime.now().toIso8601String());

      final currentIssue = prefs.getInt('sannicle_issue_number') ?? 0;
      await prefs.setInt('sannicle_issue_number', currentIssue + 1);

      return summarizedArticles;
    } catch (e) {
      debugPrint("Edition generation failed: $e");
      return [];
    }
  }

  /// Calculates the current time in IST (UTC+5:30)
  DateTime _getNowIst() {
    return DateTime.now().toUtc().add(const Duration(hours: 5, minutes: 30));
  }

  /// Generates an ID like "2024-03-30-MORNING"
  String _getEditionId(DateTime istTime) {
    final dateStr = "${istTime.year}-${istTime.month.toString().padLeft(2, '0')}-${istTime.day.toString().padLeft(2, '0')}";
    final hour = istTime.hour;
    
    // Morning: 07:00 to 18:59:59
    // Evening: 19:00 to 06:59:59 (Next day)
    if (hour >= 7 && hour < 19) {
      return "$dateStr-MORNING";
    } else {
      if (hour < 7) {
        // Before 7 AM, we are still serving yesterday's Evening edition
        final yesterday = istTime.subtract(const Duration(days: 1));
        final yesterdayStr = "${yesterday.year}-${yesterday.month.toString().padLeft(2, '0')}-${yesterday.day.toString().padLeft(2, '0')}";
        return "$yesterdayStr-EVENING";
      }
      return "$dateStr-EVENING";
    }
  }
}
