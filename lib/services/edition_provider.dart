import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/article_model.dart';
import 'edition_manager.dart';

final editionManagerProvider = Provider<EditionManager>((ref) {
  return EditionManager();
});

final editionProvider = AsyncNotifierProvider<EditionNotifier, List<ArticleModel>>(() {
  return EditionNotifier();
});

final issueNumberProvider = FutureProvider<String>((ref) async {
  // Watch edition state to trigger re-reads when a new edition is fetched
  ref.watch(editionProvider);
  final prefs = await SharedPreferences.getInstance();
  final issue = prefs.getInt('sannicle_issue_number') ?? 1;
  return issue.toString();
});

class EditionNotifier extends AsyncNotifier<List<ArticleModel>> {
  @override
  FutureOr<List<ArticleModel>> build() async {
    final manager = ref.watch(editionManagerProvider);
    return manager.getLatestEdition();
  }

  Future<void> generateNewEdition() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final manager = ref.read(editionManagerProvider);
      return manager.getLatestEdition();
    });
  }
}
