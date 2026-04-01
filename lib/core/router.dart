import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import '../features/splash/splash_screen.dart';
import '../features/home/home_screen.dart';
import '../features/article/article_screen.dart';
import '../features/about/about_screen.dart';
import '../features/audio/audio_screen.dart';
import '../features/settings/settings_screen.dart';
import '../shared/mini_player.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      ShellRoute(
        builder: (context, state, child) {
          final isSplash = state.uri.path == '/';
          return Stack(
            children: [
              child,
              if (!isSplash)
                const Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: MiniPlayer(),
                ),
            ],
          );
        },
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => const SplashScreen(),
          ),
          GoRoute(
            path: '/home',
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: '/article',
            builder: (context, state) => const ArticleScreen(),
          ),
          GoRoute(
            path: '/about',
            builder: (context, state) => const AboutScreen(),
          ),
          GoRoute(
            path: '/settings',
            builder: (context, state) => const SettingsScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/audio',
        builder: (context, state) {
          final indexStr = state.uri.queryParameters['index'];
          final index = indexStr != null ? int.tryParse(indexStr) : null;
          return AudioScreen(initialIndex: index);
        },
      ),
    ],
  );
});
