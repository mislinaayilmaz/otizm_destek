import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/models/device_mode.dart';
import 'package:otizm_destek/backend/state/device_mode_controller.dart';

import 'package:otizm_destek/frontend/screens/child/widgets/bulut_character.dart';
import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/widgets/widgets.dart';

/// İlk açılış: bu cihaz ebeveynin mi, çocuğun mu?
class ModeSelectScreen extends ConsumerWidget {
  const ModeSelectScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;

    void select(DeviceMode mode) =>
        ref.read(deviceModeProvider.notifier).select(mode);

    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.primarySoft, AppColors.background],
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: AppSpacing.page,
            children: [
              const SizedBox(height: AppSpacing.xl),
              const Center(child: BulutCharacter(size: 150)),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Otizm Destek',
                textAlign: TextAlign.center,
                style: text.displaySmall,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Bu cihazı kim kullanacak?',
                textAlign: TextAlign.center,
                style: text.titleMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              _ModeCard(
                icon: Icons.family_restroom_rounded,
                tint: AppColors.primary,
                title: 'Ebeveyn telefonu',
                subtitle:
                    'Çocuğunuzu takip edin, program ve kısıtlamaları yönetin.',
                onTap: () => select(DeviceMode.parent),
              ),
              const SizedBox(height: AppSpacing.md),
              _ModeCard(
                icon: Icons.child_care_rounded,
                tint: AppColors.success,
                title: 'Çocuğun cihazı',
                subtitle: 'Ebeveyn hesabındaki kodla eşleştirin; cihaz çocuk modunda açılır.',
                onTap: () => select(DeviceMode.child),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Tek telefon mu kullanacaksınız? Ebeveyn telefonunu seçin; '
                'ana sayfadan çocuk moduna geçebilirsiniz.',
                textAlign: TextAlign.center,
                style: text.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.icon,
    required this.tint,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color tint;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: tint.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(icon, color: tint, size: 30),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: text.titleLarge),
                const SizedBox(height: 2),
                Text(subtitle, style: text.bodyMedium),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: AppColors.textSecondary,
          ),
        ],
      ),
    );
  }
}
