import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import '../models/article_model.dart';
import '../core/config/api_keys.dart';

class SummarizationService {
  final String _model = 'llama3-70b-8192'; // or 'mixtral-8x7b-32768'
  final String _endpoint = 'https://api.groq.com/openai/v1/chat/completions';

  Future<List<ArticleModel>> summarizeArticles(List<ArticleModel> articles) async {
    if (articles.isEmpty) return [];
    
    final apiKey = ApiKeys.groqKey;
    if (apiKey.isEmpty) {
      debugPrint("GROQ API KEY is MISSING. Skipping summarization.");
      return articles;
    }

    List<ArticleModel> summarizedArticles = [];
    
    for (var article in articles) {
      try {
        final summaryData = await _getAISummary(article.title, article.shortSummary, apiKey);
        
        if (summaryData != null) {
          summarizedArticles.add(article.copyWithSummary(
            shortSummary: summaryData['shortSummary'] ?? article.shortSummary,
            fullSummary: summaryData['fullSummary'] ?? article.shortSummary,
            whyItMatters: summaryData['whyItMatters'] ?? '',
            bullets: List<String>.from(summaryData['bullets'] ?? []),
            category: summaryData['category'] ?? article.category,
          ));
        } else {
          // If AI fails, use the original article data
          summarizedArticles.add(article);
        }
      } catch (e) {
        debugPrint("Summarization error for article '${article.title}': $e");
        summarizedArticles.add(article);
      }
    }
    
    return summarizedArticles;
  }

  Future<Map<String, dynamic>?> _getAISummary(String title, String description, String apiKey) async {
    final prompt = """
You are a senior analyst for 'Sannicle', a vintage-style newspaper.
Summarize the following news article briefly. Keep the tone neutral, analytical, and vintage editorial.

Title: $title
Description: $description

Provide your response in STRIClY JSON format with these exact keys:
- 'category': A short category name (e.g., DIPLOMACY, CONFLICT, ECONOMY).
- 'shortSummary': A 2-line concise summary.
- 'fullSummary': A detailed analytical summary that is exactly 100 to 150 words long.
- 'whyItMatters': One sentence explaining why this matters.
- 'bullets': 3-4 key bullet points.

Ensure the output is ONLY the JSON object. No other text.
""";

    try {
      final response = await http.post(
        Uri.parse(_endpoint),
        headers: {
          'Authorization': 'Bearer $apiKey',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'model': _model,
          'messages': [
            {'role': 'user', 'content': prompt}
          ],
          'temperature': 0.5,
          'response_format': {'type': 'json_object'}
        }),
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final content = data['choices'][0]['message']['content'];
        return json.decode(content);
      } else {
        debugPrint("Groq API Error: ${response.statusCode} - ${response.body}");
      }
    } catch (e) {
      debugPrint("Groq HTTP Error: $e");
    }
    return null;
  }
}
