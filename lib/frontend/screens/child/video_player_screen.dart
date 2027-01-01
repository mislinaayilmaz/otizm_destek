import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_player/video_player.dart';

import 'package:otizm_destek/backend/content/video_catalog.dart';
import 'package:otizm_destek/backend/local/language.dart';
import 'package:otizm_destek/backend/models/activity_type.dart';
import 'package:otizm_destek/backend/state/data_providers.dart';

import 'package:otizm_destek/frontend/screens/child/widgets/child_widgets.dart';
import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/utils/strings.dart';

/// Tek bir eğitici videonun oynatıcısı.
///
/// Büyük ve az sayıda düğme; video bitince sonraki kendiliğinden başlamaz
/// (sürpriz geçiş olmasın).
class VideoPlayerScreen extends ConsumerStatefulWidget {
  const VideoPlayerScreen({super.key, required this.videoId});

  final String videoId;

  @override
  ConsumerState<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends ConsumerState<VideoPlayerScreen> {
  late final _video = videoById(widget.videoId);
  VideoPlayerController? _controller;

  @override
  void initState() {
    super.initState();
    final video = _video;
    if (video == null) return;
    // Ebeveyn "Sesler"i kapattıysa video sessiz oynar.
    final volume = ref.read(soundEnabledProvider) ? 1.0 : 0.0;
    _controller =
        VideoPlayerController.asset(video.videoAsset(ref.read(stringsProvider)))
          ..setVolume(volume)
          ..addListener(_onTick)
          ..initialize().then((_) {
            if (mounted) setState(() {});
            _controller?.play();
          });
  }

  void _onTick() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller?.removeListener(_onTick);
    _controller?.dispose();
    super.dispose();
  }

  void _togglePlay() {
    final c = _controller;
    if (c == null || !c.value.isInitialized) return;
    if (c.value.isCompleted) {
      c.seekTo(Duration.zero);
      c.play();
    } else if (c.value.isPlaying) {
      c.pause();
    } else {
      c.play();
    }
  }

  @override
  Widget build(BuildContext context) {
    final video = _video;
    final c = _controller;
    final ready = c != null && c.value.isInitialized;
    final playing = ready && c.value.isPlaying;
    final done = ready && c.value.isCompleted;

    return ChildPage(
      title:
          video?.title(context.strings) ??
          ActivityType.videos.label(context.strings),
      emoji: video?.emoji ?? ActivityType.videos.emoji,
      trackAs: ActivityType.videos,
      trackItem: video?.id,
      body: video == null
          ? ChildMessage(emoji: '🎬', title: context.strings.videoMissing)
          : ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                ChildUi.dockClearance,
              ),
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                  child: AspectRatio(
                    aspectRatio: ready ? c.value.aspectRatio : 16 / 9,
                    child: ready
                        ? GestureDetector(
                            onTap: _togglePlay,
                            child: VideoPlayer(c),
                          )
                        : Image.asset(
                            video.thumbnailAsset(context.strings),
                            fit: BoxFit.cover,
                          ),
                  ),
                ),
                if (ready) ...[
                  const SizedBox(height: AppSpacing.md),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: VideoProgressIndicator(
                      c,
                      allowScrubbing: false,
                      padding: EdgeInsets.zero,
                      colors: const VideoProgressColors(
                        playedColor: AppColors.childText,
                        bufferedColor: AppColors.sky,
                        backgroundColor: AppColors.childSurface,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    Expanded(
                      child: ChildButton(
                        label: done
                            ? context.strings.videoAgain
                            : playing
                            ? context.strings.videoPause
                            : context.strings.videoPlay,
                        icon: done
                            ? Icons.replay_rounded
                            : playing
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        color: AppColors.peach,
                        onPressed: ready ? _togglePlay : null,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    ChildRoundButton(
                      icon: Icons.replay_rounded,
                      label: context.strings.videoRestart,
                      onTap: ready
                          ? () {
                              c.seekTo(Duration.zero);
                              c.play();
                            }
                          : null,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  video.summary(context.strings),
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ],
            ),
    );
  }
}
