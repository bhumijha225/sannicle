import 'package:audio_service/audio_service.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/article.dart';
import '../core/constants.dart';

class SannicleAudioHandler extends BaseAudioHandler {
  final FlutterTts _tts = FlutterTts();
  List<Article> _articles = [];
  int _currentIndex = -1;

  SannicleAudioHandler() {
    _initTts();
  }

  void _initTts() async {
    final prefs = await SharedPreferences.getInstance();
    final isMale = prefs.getBool('tts_voice_male') ?? false;

    // Default configuration
    await _tts.setLanguage("en-GB");
    await _tts.setPitch(isMale ? 0.6 : 1.0); // Deeper for male
    await _tts.setSpeechRate(0.4);
    await _tts.awaitSpeakCompletion(true);

    _updateVoice(isMale);

    _tts.setCompletionHandler(() {
      stop();
    });

    _tts.setStartHandler(() {
      playbackState.add(playbackState.value.copyWith(
        playing: true,
        controls: [
          MediaControl.skipToPrevious,
          MediaControl.pause,
          MediaControl.skipToNext,
        ],
        processingState: AudioProcessingState.ready,
      ));
    });

    _tts.setCancelHandler(() {
      playbackState.add(playbackState.value.copyWith(
        playing: false,
      ));
    });
  }

  Future<void> _updateVoice(bool isMale) async {
    try {
      final voices = await _tts.getVoices;
      // Filter for British English (en-GB)
      final ukVoices = voices.where((v) => v['locale'].toString().contains('en-GB')).toList();
      
      if (ukVoices.isNotEmpty) {
        // Look for gendered keywords in voice name
        final targetKeyword = isMale ? 'male' : 'female';
        Map<dynamic, dynamic>? selectedVoice;
        
        for (var voice in ukVoices) {
          final name = voice['name'].toString().toLowerCase();
          if (name.contains(targetKeyword)) {
            selectedVoice = voice;
            break;
          }
        }
        
        // Fallback: If no matching name, pick the first UK voice
        selectedVoice ??= ukVoices.first;
        
        final voiceMap = Map<String, String>.from(selectedVoice!.map((k, v) => MapEntry(k.toString(), v.toString())));
        await _tts.setVoice(voiceMap);
      }
    } catch (e) {
      // Fallback to default en-GB if voice listing fails
      await _tts.setLanguage("en-GB");
    }
  }

  Future<void> setVoiceGender(bool isMale) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('tts_voice_male', isMale);
    await _tts.setPitch(isMale ? 0.6 : 1.0);
    await _updateVoice(isMale);
  }

  Future<void> setArticles(List<Article> articles) async {
    _articles = articles;
    final mediaItems = articles.asMap().entries.map((entry) {
      final i = entry.key;
      final a = entry.value;
      return MediaItem(
        id: 'article_$i',
        title: a.title,
        album: AppConstants.appName, // App Name in the system widget
        artist: a.category,
        artUri: Uri.tryParse(a.imageUrl),
      );
    }).toList();
    
    queue.add(mediaItems);
  }

  @override
  Future<void> play() async {
    if (_articles.isEmpty) return;
    if (_currentIndex == -1) _currentIndex = 0;
    
    final article = _articles[_currentIndex];
    mediaItem.add(queue.value[_currentIndex]);
    
    // Build full recitation with all headings and content
    final buffer = StringBuffer();
    buffer.writeln('${article.category}.');
    buffer.writeln('${article.title}.');
    
    if (article.fullSummary.isNotEmpty) {
      buffer.writeln(article.fullSummary);
    } else {
      buffer.writeln(article.shortSummary);
    }

    if (article.whyItMatters.isNotEmpty) {
      buffer.writeln('Why it matters.');
      buffer.writeln(article.whyItMatters);
    }

    if (article.bullets.isNotEmpty) {
      buffer.writeln('Key points.');
      for (final bullet in article.bullets) {
        buffer.writeln(bullet);
      }
    }
    await _tts.speak(buffer.toString());
  }

  @override
  Future<void> pause() async {
    await _tts.stop();
    playbackState.add(playbackState.value.copyWith(
      playing: false,
      controls: [
        MediaControl.skipToPrevious,
        MediaControl.play,
        MediaControl.skipToNext,
      ],
      processingState: AudioProcessingState.ready,
    ));
  }

  @override
  Future<void> stop() async {
    await _tts.stop();
    playbackState.add(playbackState.value.copyWith(
      playing: false,
      processingState: AudioProcessingState.idle,
    ));
    super.stop();
  }

  @override
  Future<void> skipToNext() async {
    if (_currentIndex < _articles.length - 1) {
      _currentIndex++;
      play();
    } else {
      stop();
    }
  }

  @override
  Future<void> skipToPrevious() async {
    if (_currentIndex > 0) {
      _currentIndex--;
      play();
    }
  }

  @override
  Future<void> skipToQueueItem(int index) async {
    if (index >= 0 && index < _articles.length) {
      _currentIndex = index;
      play();
    }
  }

  Future<void> setSpeechRate(double rate) async {
    await _tts.setSpeechRate(rate);
  }

  Future<void> setPitch(double pitch) async {
    await _tts.setPitch(pitch);
  }
}
