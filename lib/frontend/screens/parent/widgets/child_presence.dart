import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/models/child_status.dart';
import 'package:otizm_destek/backend/state/data_providers.dart';

import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/utils/strings.dart';
import 'package:otizm_destek/frontend/utils/time_format.dart';
import 'package:otizm_destek/frontend/widgets/widgets.dart';

/// Çocuk cihazının son sinyaline göre: "Şu an aktif", "12 dk önce", "Bağlanmadı".
class ChildPresencePill extends ConsumerWidget {
  const ChildPresencePill({super.key, required this.childId});

  /// Bu süreden yeni sinyal "aktif" sayılır.
  static const activeWindow = Duration(minutes: 3);

  final String childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(childStatusProvider(childId)).value;
    return presencePill(context, status);
  }

  static Widget presencePill(BuildContext context, ChildStatus? status) {
    final seen = status?.lastSeenAt;
    if (seen == null) {
      return StatusPill(
        label: context.strings.notPaired,
        color: AppColors.textSecondary,
        background: AppColors.surfaceMuted,
      );
    }
    final active = DateTime.now().difference(seen) < activeWindow;
    return StatusPill(
      label: active ? context.strings.activeNow : context.strings.ago(seen),
      color: active ? AppColors.success : AppColors.textSecondary,
      background: active ? AppColors.successSoft : AppColors.surfaceMuted,
    );
  }
}

/// "🧩 Oyunlar oynuyor" ya da "Etkinlikte değil".
class ChildActivityText extends ConsumerWidget {
  const ChildActivityText({super.key, required this.childId, this.style});

  final String childId;
  final TextStyle? style;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activity = ref
        .watch(childStatusProvider(childId))
        .value
        ?.currentActivity;
    return Text(
      activity == null
          ? context.strings.noActivity
          : '${activity.emoji}  ${activity.label(context.strings)}',
      style: style,
    );
  }
}
