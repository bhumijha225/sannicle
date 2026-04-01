import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:audio_service/audio_service.dart';
import '../../core/router.dart';
import '../../core/theme.dart';
import '../../core/constants.dart';
import '../../services/audio_provider.dart';
import 'widgets.dart';

class MiniPlayer extends ConsumerStatefulWidget {
  const MiniPlayer({super.key});

  @override
  ConsumerState<MiniPlayer> createState() => _MiniPlayerState();
}

class _MiniPlayerState extends ConsumerState<MiniPlayer> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final handler = ref.watch(audioHandlerProvider);
    final theme = Theme.of(context);

    return StreamBuilder<MediaItem?>(
      stream: handler.mediaItem,
      builder: (context, mediaSnapshot) {
        final mediaItem = mediaSnapshot.data;
        if (mediaItem == null) return const SizedBox.shrink();

        return StreamBuilder<PlaybackState>(
          stream: handler.playbackState,
          builder: (context, stateSnapshot) {
            final playbackState = stateSnapshot.data;
            final isPlaying = playbackState?.playing ?? false;
            final isIdle = playbackState?.processingState == AudioProcessingState.idle;

            if (isIdle) return const SizedBox.shrink();

            if (isPlaying && !_pulseController.isAnimating) {
              _pulseController.repeat(reverse: true);
            } else if (!isPlaying && _pulseController.isAnimating) {
              _pulseController.stop();
            }

            return Material(
              type: MaterialType.transparency,
              child: GestureDetector(
                onTap: () => ref.read(routerProvider).push('/audio'),
                child: Container(
                decoration: BoxDecoration(
                  color: theme.scaffoldBackgroundColor,
                  border: Border(
                    top: BorderSide(
                      color: theme.dividerTheme.color ?? AppTheme.borders,
                      width: 2.5,
                    ),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.15),
                      blurRadius: 12,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: SafeArea(
                  top: false,
                  bottom: true,
                  child: SizedBox(
                    height: 84,
                    width: double.infinity,
                    child: Row(
                      children: [
                        Container(
                          width: 84,
                          height: 84,
                          decoration: BoxDecoration(
                            border: Border(
                              right: BorderSide(
                                color: theme.dividerTheme.color ?? AppTheme.borders,
                                width: 1.5,
                              ),
                            ),
                            color: theme.colorScheme.primary.withValues(alpha: 0.05),
                          ),
                          child: mediaItem.artUri != null
                              ? ClipRRect(
                                  borderRadius: const BorderRadius.only(topRight: Radius.circular(4.0)),
                                  child: ColorFiltered(
                                    colorFilter: const ColorFilter.matrix([
                                      0.2126, 0.7152, 0.0722, 0, 0,
                                      0.2126, 0.7152, 0.0722, 0, 0,
                                      0.2126, 0.7152, 0.0722, 0, 0,
                                      0,      0,      0,      1, 0,
                                    ]),
                                    child: CachedNetworkImage(
                                      imageUrl: mediaItem.artUri.toString(),
                                      fit: BoxFit.cover,
                                      width: 84,
                                      height: 84,
                                      placeholder: (context, url) => Container(
                                        color: theme.colorScheme.onSurface.withValues(alpha: 0.1),
                                        child: const Center(child: CircularProgressIndicator(strokeWidth: 1)),
                                      ),
                                      errorWidget: (context, url, error) => const Icon(Icons.music_note),
                                    ),
                                  ),
                                )
                              : Center(
                                  child: Text(
                                    AppConstants.appName[0],
                                    style: AppTheme.textTheme.displayLarge?.copyWith(fontSize: 32),
                                  ),
                                ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  ScaleTransition(
                                    scale: Tween(begin: 0.8, end: 1.2).animate(_pulseController),
                                    child: Icon(
                                      Icons.radio, 
                                      size: 10, 
                                      color: isPlaying ? theme.colorScheme.primary : Colors.grey
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    AppConstants.appName.toUpperCase(),
                                    style: TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 2.0,
                                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                mediaItem.title.toTitleCase(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTheme.textTheme.bodyLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: theme.colorScheme.onSurface,
                                ),
                              ),
                              Text(
                                mediaItem.artist?.toTitleCase() ?? "Dispatch",
                                style: AppTheme.textTheme.labelSmall?.copyWith(
                                  fontSize: 10,
                                  fontStyle: FontStyle.italic,
                                  color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.skip_previous),
                          onPressed: () => handler.skipToPrevious(),
                        ),
                        IconButton(
                          icon: Icon(isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled),
                          iconSize: 52,
                          color: theme.colorScheme.primary,
                          onPressed: () => isPlaying ? handler.pause() : handler.play(),
                        ),
                        IconButton(
                          icon: const Icon(Icons.skip_next),
                          onPressed: () => handler.skipToNext(),
                        ),
                        const SizedBox(width: 8),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      );
    },
  );
}
}
