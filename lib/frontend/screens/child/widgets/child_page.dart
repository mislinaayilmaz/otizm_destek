import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:otizm_destek/backend/models/activity_type.dart';

import 'package:otizm_destek/frontend/routes.dart';

import 'activity_scope.dart';

/// Tüm çocuk etkinlik ekranlarının ortak iskeleti.
///
/// Her etkinlikte başlık ve geri butonu aynı yerde durur (öngörülebilirlik),
/// ve ekran otomatik olarak [ActivityScope] ile izlenir.
class ChildPage extends StatelessWidget {
  const ChildPage({super.key, required this.activity, required this.body});

  final ActivityType activity;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    return ActivityScope(
      activity: activity,
      child: Scaffold(
        appBar: AppBar(
          toolbarHeight: 72,
          leading: IconButton(
            iconSize: 36,
            tooltip: 'Ana ekran',
            icon: const Icon(Icons.home_rounded),
            onPressed: () => context.go(Routes.childHome),
          ),
          title: Text('${activity.emoji}  ${activity.label}'),
        ),
        body: SafeArea(top: false, child: body),
      ),
    );
  }
}
