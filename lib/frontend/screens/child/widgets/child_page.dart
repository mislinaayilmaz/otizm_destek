import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:otizm_destek/backend/models/activity_type.dart';

import 'package:otizm_destek/frontend/routes.dart';
import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/utils/strings.dart';

import 'activity_scope.dart';

/// Tüm çocuk ekranlarının ortak iskeleti.
///
/// Geri düğmesi ve başlık her ekranda aynı yerde durur (öngörülebilirlik).
/// [trackAs] verilirse ekran [ActivityScope] ile izlenir: ebeveyn "şu an ne
/// yapıyor" bilgisini görür ve çıkışta oturum kaydedilir.
class ChildPage extends StatelessWidget {
  const ChildPage({
    super.key,
    required String this.title,
    required this.emoji,
    required this.body,
    this.trackAs,
    this.trackItem,
    this.trailing,
    this.showBack = true,
  });

  /// Bir ana bölümün sayfası: başlık ve emoji bölümden gelir, izlenir.
  ChildPage.activity(
    ActivityType activity, {
    super.key,
    required this.body,
    this.trailing,
  }) : title = null,
       emoji = activity.emoji,
       trackAs = activity,
       trackItem = null,
       showBack = true;

  /// Verilmezse [trackAs] bölümünün adı yazılır.
  final String? title;
  final String emoji;
  final Widget body;
  final ActivityType? trackAs;

  /// Bölümün içinde açılan oyun veya videonun kimliği (rapor için).
  final String? trackItem;
  final Widget? trailing;

  /// Kurulum gibi geri dönülecek bir yeri olmayan ekranlarda kapatılır.
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final page = Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.md,
                AppSpacing.sm,
              ),
              child: Row(
                children: [
                  if (showBack)
                    ChildRoundButton(
                      icon: Icons.arrow_back_rounded,
                      label: context.strings.back,
                      onTap: () => context.canPop()
                          ? context.pop()
                          : context.go(Routes.childHome),
                    )
                  else
                    const SizedBox(width: ChildUi.minTouchSize),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '$emoji  ${title ?? trackAs!.label(context.strings)}',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleLarge,
                        maxLines: 1,
                      ),
                    ),
                  ),
                  trailing ?? const SizedBox(width: ChildUi.minTouchSize),
                ],
              ),
            ),
            Expanded(child: body),
          ],
        ),
      ),
    );
    final activity = trackAs;
    return activity == null
        ? page
        : ActivityScope(activity: activity, item: trackItem, child: page);
  }
}

/// Çocuk ekranlarındaki yuvarlak, beyaz ikon düğmesi (geri, tekrar dinle…).
class ChildRoundButton extends StatelessWidget {
  const ChildRoundButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: AppColors.childSurface,
        shape: const CircleBorder(),
        elevation: 0,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox.square(
            dimension: ChildUi.minTouchSize,
            child: Icon(icon, size: 32, color: AppColors.childText),
          ),
        ),
      ),
    );
  }
}
