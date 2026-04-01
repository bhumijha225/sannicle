import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:audio_service/audio_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/theme.dart';
import 'core/router.dart';
import 'services/notification_service.dart';
import 'services/theme_provider.dart';
import 'services/audio_handler.dart';
import 'services/audio_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  SannicleAudioHandler? audioHandler;
  try {
    // Load environment variables FIRST (blocking, needed for API keys)
    await dotenv.load(fileName: ".env");
    
    // Setup Audio
    audioHandler = await AudioService.init(
      builder: () => SannicleAudioHandler(),
      config: const AudioServiceConfig(
        androidNotificationChannelId: 'com.sannicle.news.audio',
        androidNotificationChannelName: 'Sannicle News Broadcast',
        androidNotificationOngoing: true,
        androidStopForegroundOnPause: true,
      ),
    );

    // Setup Notifications
    final notificationSvc = NotificationService();
    await notificationSvc.init();

    // Request permissions and WAIT before trying to show notification
    await notificationSvc.requestPermissions();
    notificationSvc.scheduleDailyEditions();

    // First-run birthday notification
    final prefs = await SharedPreferences.getInstance();
    final hasShownBirthdayNotif = prefs.getBool('birthday_notif_shown') ?? false;
    if (!hasShownBirthdayNotif) {
      // Small delay to ensure notification channel is ready
      await Future.delayed(const Duration(seconds: 1));
      await notificationSvc.showTestNotification();
      await prefs.setBool('birthday_notif_shown', true);
    }

    // Clear stale edition cache so fresh news is fetched
    final cachedEdition = prefs.getString('editionId') ?? '';
    final now = DateTime.now();
    final hour = now.hour;
    final dateStr = now.toIso8601String().split('T')[0];
    String currentEditionId;
    if (hour >= 7 && hour < 19) {
      currentEditionId = '$dateStr-Morning';
    } else if (hour < 7) {
      final yesterday = now.subtract(const Duration(days: 1));
      final yesterdayStr = yesterday.toIso8601String().split('T')[0];
      currentEditionId = '$yesterdayStr-Evening';
    } else {
      currentEditionId = '$dateStr-Evening';
    }
    if (cachedEdition != currentEditionId) {
      await prefs.remove('editionId');
      await prefs.remove('editionArticles');
      debugPrint('Cleared stale edition cache. Current: $currentEditionId, Cached: $cachedEdition');
    }

  } catch (e) {
    debugPrint('App Setup Error: $e');
  }

  runApp(
    ProviderScope(
      overrides: [
        if (audioHandler != null)
          audioHandlerProvider.overrideWithValue(audioHandler),
      ],
      child: const SannicleApp(),
    ),
  );
}

class SannicleApp extends ConsumerWidget {
  const SannicleApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(themeProvider);

    return MaterialApp.router(
      title: 'Sannicle',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
      builder: (context, child) {
        return child ?? const SizedBox.shrink();
      },
    );
  }
}
