import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/models/device_mode.dart';
import 'package:otizm_destek/backend/state/device_mode_controller.dart';

/// İlk açılış: bu cihaz ebeveynin mi, çocuğun mu?
class ModeSelectScreen extends ConsumerWidget {
  const ModeSelectScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;

    void select(DeviceMode mode) =>
        ref.read(deviceModeProvider.notifier).select(mode);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              const Text(
                '🧩',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 64),
              ),
              const SizedBox(height: 16),
              Text(
                'Otizm Destek',
                textAlign: TextAlign.center,
                style: textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Bu cihazı kim kullanacak?',
                textAlign: TextAlign.center,
                style: textTheme.titleMedium,
              ),
              const Spacer(),
              _ModeCard(
                icon: Icons.family_restroom,
                title: 'Ebeveyn telefonu',
                subtitle:
                    'Çocuğunuzu takip edin, program ve kısıtlamaları yönetin.',
                onTap: () => select(DeviceMode.parent),
              ),
              const SizedBox(height: 16),
              _ModeCard(
                icon: Icons.child_care,
                title: 'Çocuğun cihazı',
                subtitle: 'Ebeveyn hesabındaki kodla eşleştirin; cihaz çocuk modunda açılır.',
                onTap: () => select(DeviceMode.child),
              ),
              const Spacer(),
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
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Icon(icon, size: 40),
        title: Text(title, style: Theme.of(context).textTheme.titleLarge),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
