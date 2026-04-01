import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:audio_service/audio_service.dart';
import '../../core/theme.dart';
import '../../shared/widgets.dart';
import '../../services/audio_provider.dart';
import '../../services/edition_provider.dart';

class AudioScreen extends ConsumerWidget {
  final int? initialIndex;
  const AudioScreen({super.key, this.initialIndex});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final handler = ref.watch(audioHandlerProvider);
    final editionState = ref.watch(editionProvider);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.close, color: theme.colorScheme.onSurface),
          onPressed: () => context.pop(),
        ),
        title: Text(
          "Evening Broadcast",
          style: AppTheme.textTheme.labelSmall?.copyWith(
            fontWeight: FontWeight.bold,
            letterSpacing: 2.0,
            fontSize: 14,
            color: theme.colorScheme.onSurface,
          ),
        ),
        centerTitle: true,
      ),
      body: StreamBuilder<MediaItem?>(
        stream: handler.mediaItem,
        builder: (context, mediaSnapshot) {
          final mediaItem = mediaSnapshot.data;

          return StreamBuilder<PlaybackState>(
            stream: handler.playbackState,
            builder: (context, stateSnapshot) {
              final playbackState = stateSnapshot.data;
              final isPlaying = playbackState?.playing ?? false;

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const DoubleVintageDivider(),
                    const SizedBox(height: 32),
                    Container(
                      padding: const EdgeInsets.all(48.0),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: theme.dividerTheme.color ?? AppTheme.borders,
                          width: 2.0,
                        ),
                      ),
                      child: Icon(
                        Icons.podcasts,
                        size: 64,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 48),
                    Text(
                      "Now Playing",
                      style: AppTheme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2.0,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      mediaItem?.title.toTitleCase() ?? "Select a Dispatch",
                      textAlign: TextAlign.center,
                      style: AppTheme.textTheme.displayMedium?.copyWith(
                        fontSize: 24,
                        height: 1.2,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 48),
                    const VintageDivider(thickness: 1.0, spacing: 0),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.skip_previous),
                          iconSize: 36,
                          color: theme.colorScheme.onSurface,
                          onPressed: () => handler.skipToPrevious(),
                        ),
                        IconButton(
                          icon: Icon(isPlaying
                              ? Icons.pause_circle_outline
                              : Icons.play_circle_outline),
                          iconSize: 64,
                          color: theme.colorScheme.onSurface,
                          onPressed: () {
                            if (isPlaying) {
                              handler.pause();
                            } else {
                              editionState.whenData((articles) async {
                                await handler.setArticles(articles);
                                if (initialIndex != null && initialIndex! < articles.length) {
                                  await handler.skipToQueueItem(initialIndex!);
                                } else {
                                  handler.play();
                                }
                              });
                            }
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.skip_next),
                          iconSize: 36,
                          color: theme.colorScheme.onSurface,
                          onPressed: () => handler.skipToNext(),
                        ),
                      ],
                    ),
                    const VintageDivider(thickness: 1.0, spacing: 0),
                    const SizedBox(height: 32),
                    Text(
                      "Global Background Dispatch",
                      style: AppTheme.textTheme.bodyMedium?.copyWith(
                        fontStyle: FontStyle.italic,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
