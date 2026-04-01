import 'article_model.dart';

enum EditionType { morning, evening }

class EditionModel {
  final String date; // YYYY-MM-DD
  final EditionType type;
  final List<ArticleModel> articles;
  final DateTime createdAt;

  EditionModel({
    required this.date,
    required this.type,
    required this.articles,
    required this.createdAt,
  });

  String get id => "$date-${type.name.toUpperCase()}";

  factory EditionModel.fromJson(Map<String, dynamic> json) {
    return EditionModel(
      date: json['date'] ?? '',
      type: (json['type'] == 'morning') ? EditionType.morning : EditionType.evening,
      articles: (json['articles'] as List<dynamic>?)
              ?.map((a) => ArticleModel.fromJson(a))
              .toList() ??
          [],
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date,
      'type': type == EditionType.morning ? 'morning' : 'evening',
      'articles': articles.map((a) => a.toJson()).toList(),
      'created_at': createdAt.toIso8601String(),
    };
  }
}
