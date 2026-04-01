class ArticleModel {
  final String title;
  final String category;
  final String shortSummary;
  final String fullSummary;
  final String whyItMatters;
  final List<String> bullets;
  final String imageUrl;
  final String sourceName;
  final String link;
  final DateTime pubDate;

  ArticleModel({
    required this.title,
    required this.category,
    required this.shortSummary,
    required this.fullSummary,
    required this.whyItMatters,
    required this.bullets,
    required this.imageUrl,
    required this.sourceName,
    required this.link,
    required this.pubDate,
  });

  factory ArticleModel.fromJson(Map<String, dynamic> json) {
    return ArticleModel(
      title: json['title'] ?? '',
      category: json['category'] ?? 'GEOPOLITICS',
      shortSummary: json['shortSummary'] ?? '',
      fullSummary: json['fullSummary'] ?? '',
      whyItMatters: json['whyItMatters'] ?? '',
      bullets: List<String>.from(json['bullets'] ?? []),
      imageUrl: json['imageUrl'] ?? '',
      sourceName: json['sourceName'] ?? 'Unknown',
      link: json['link'] ?? '',
      pubDate: json['pubDate'] != null 
          ? DateTime.parse(json['pubDate']) 
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'category': category,
      'shortSummary': shortSummary,
      'fullSummary': fullSummary,
      'whyItMatters': whyItMatters,
      'bullets': bullets,
      'imageUrl': imageUrl,
      'sourceName': sourceName,
      'link': link,
      'pubDate': pubDate.toIso8601String(),
    };
  }

  /// Create a copy of the article with updated AI summary fields
  ArticleModel copyWithSummary({
    String? shortSummary,
    String? fullSummary,
    String? whyItMatters,
    List<String>? bullets,
    String? category,
  }) {
    return ArticleModel(
      title: title,
      category: category ?? this.category,
      shortSummary: shortSummary ?? this.shortSummary,
      fullSummary: fullSummary ?? this.fullSummary,
      whyItMatters: whyItMatters ?? this.whyItMatters,
      bullets: bullets ?? this.bullets,
      imageUrl: imageUrl,
      sourceName: sourceName,
      link: link,
      pubDate: pubDate,
    );
  }
}
