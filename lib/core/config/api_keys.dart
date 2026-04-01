import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiKeys {
  static String get newsDataKey {
    return dotenv.env['NEWSDATA_API_KEY'] ?? '';
  }

  static String get groqKey {
    return dotenv.env['GROQ_API_KEY'] ?? '';
  }
  
  static bool get areKeysSet => newsDataKey.isNotEmpty && groqKey.isNotEmpty;
}
