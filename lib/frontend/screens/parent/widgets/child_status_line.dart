import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/state/data_providers.dart';

import 'package:otizm_destek/frontend/utils/time_format.dart';

/// "Şu an: 🧩 Eşleştirme · 2 dk önce" biçiminde çocuğun anlık durumu.
class ChildStatusLine extends ConsumerWidget {
  const ChildStatusLine({super.key, required this.childId});

  final String childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(childStatusProvider(childId)).value;
    if (status == null) return const Text('Durum bekleniyor…');

    final activity = status.currentActivity;
    final doing = activity == null
        ? 'Etkinlikte değil'
        : 'Şu an: ${activity.emoji} ${activity.label}';
    final seen = status.lastSeenAt == null
        ? 'henüz bağlanmadı'
        : TimeFormat.ago(status.lastSeenAt!);

    return Text('$doing · $seen');
  }
}
