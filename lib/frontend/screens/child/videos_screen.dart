import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:otizm_destek/backend/content/video_catalog.dart';
import 'package:otizm_destek/backend/models/activity_type.dart';

import 'package:otizm_destek/frontend/routes.dart';
import 'package:otizm_destek/frontend/screens/child/widgets/child_widgets.dart';
import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/utils/strings.dart';
import 'package:otizm_destek/frontend/utils/time_format.dart';

/// Eğitici videolar listesi.
class VideosScreen extends StatelessWidget {
  const VideosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChildPage(
      title: ActivityType.videos.label(context.strings),
      emoji: ActivityType.videos.emoji,
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          ChildUi.dockClearance,
        ),
        itemCount: videoCatalog.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
        itemBuilder: (context, i) {
          final video = videoCatalog[i];
          return Semantics(
            button: true,
            label: video.title(context.strings),
            child: Material(
              color: AppColors.childSurface,
              borderRadius: BorderRadius.circular(AppRadius.xl),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => context.go(Routes.video(video.id)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Stack(
                      children: [
                        AspectRatio(
                          aspectRatio: 16 / 9,
                          child: Image.asset(
                            video.thumbnailAsset(context.strings),
                            fit: BoxFit.cover,
                          ),
                        ),
                        // Oynat düğmesi köşede: küçük resmin içeriğini kapatmaz.
                        Positioned(
                          right: AppSpacing.md,
                          bottom: AppSpacing.md,
                          child: Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: AppColors.childSurface,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.childText.withValues(
                                    alpha: 0.18,
                                  ),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.play_arrow_rounded,
                              size: 40,
                              color: AppColors.childText,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Row(
                        children: [
                          Text(
                            video.emoji,
                            style: const TextStyle(fontSize: 36),
                          ),
                          const SizedBox(width: AppSpacing.sm + 4),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  video.title(context.strings),
                                  style: const TextStyle(
                                    fontSize: 21,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.childText,
                                  ),
                                ),
                                Text(
                                  '${video.skill(context.strings)} · ${TimeFormat.clock(video.duration(context.strings))}',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    color: AppColors.childTextSoft,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
