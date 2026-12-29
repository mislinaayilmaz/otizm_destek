import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/config/app_config.dart';
import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/state/data_providers.dart';

import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/widgets/live_walkie.dart';
import 'package:otizm_destek/frontend/widgets/widgets.dart';

import 'widgets/parent_tab_header.dart';

/// Ebeveyn telsizi: seçili çocukla canlı bas-konuş.
///
/// Bu ekran açıkken ebeveyn kanaldadır; çocuk da kendi telsiz ekranını
/// açınca ses anında iki yöne akar (sırayla, gerçek telsiz gibi).
class ParentWalkieScreen extends ConsumerWidget {
  const ParentWalkieScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final child = ref.watch(selectedChildProvider);

    if (child == null) {
      return const SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.sm,
                AppSpacing.md,
                AppSpacing.lg,
                0,
              ),
              child: ParentTabHeader('Telsiz'),
            ),
            Expanded(
              child: EmptyState(
                emoji: '📻',
                message: 'Önce bir çocuk ekleyin.',
              ),
            ),
          ],
        ),
      );
    }

    return LiveWalkie(
      key: ValueKey(child.id),
      childId: child.id,
      role: WalkieRole.parent,
      builder: (context, state, link) => _ParentWalkieView(
        child: child,
        state: state,
        talkButton: LiveTalkButton(
          link: link,
          state: state,
          size: 92,
          color: AppColors.primary,
          activeColor: const Color(0xFFD9488F),
          labelStyle: Theme.of(context).textTheme.bodyLarge,
          labels: WalkieLabels(
            waiting: '${child.name} telsizi açınca konuşabilirsiniz',
            peerTalking: '${child.name} konuşuyor…',
            talking: 'Konuşuyorsunuz… bırakınca biter',
            noMicrophone:
                'Mikrofon izni yok · yalnızca dinleyebilirsiniz '
                '(Ayarlar → Otizm Destek → Mikrofon)',
          ),
        ),
      ),
    );
  }
}

class _ParentWalkieView extends StatelessWidget {
  const _ParentWalkieView({
    required this.child,
    required this.state,
    required this.talkButton,
  });

  final ChildProfile child;
  final WalkieState state;
  final Widget talkButton;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final (title, detail) = _describe();

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.sm,
            ),
            child: ParentTabHeader(
              'Telsiz',
              subtitle: child.name,
              trailing: _ChannelPill(state),
            ),
          ),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: AppSpacing.page,
                child: Column(
                  children: [
                    AvatarBadge(child.avatar, size: 96),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      title,
                      style: text.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      detail,
                      style: text.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                    if (!AppConfig.usesFirebase) ...[
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'Demo modu: canlı ses için iki telefon ve Firebase '
                        'bağlantısı gerekir.',
                        style: text.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(
              top: AppSpacing.sm,
              bottom: AppSpacing.md,
            ),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: talkButton,
          ),
        ],
      ),
    );
  }

  (String, String) _describe() {
    final name = child.name;
    if (state.talking) {
      return ('Sizi duyuyor', 'Sesiniz $name\'in telefonundan anında çıkıyor.');
    }
    if (state.peerTalking) {
      return ('$name konuşuyor', 'Dinleyin; bitince siz konuşabilirsiniz.');
    }
    return switch (state.status) {
      WalkieStatus.joining ||
      WalkieStatus.connecting => ('Bağlanıyor…', 'Ses bağlantısı kuruluyor.'),
      WalkieStatus.waitingForPeer => (
        '$name henüz telsizde değil',
        '$name\'in ekranında "Ailen telsizde" yazısı çıktı. Telsizi açınca '
            'ikiniz de anında konuşabilirsiniz.',
      ),
      WalkieStatus.connected => (
        'Kanal açık',
        'Düğmeye basılı tutup konuşun; $name sizi anında duyar. '
            'Bırakınca $name cevap verebilir.',
      ),
      WalkieStatus.unavailable => (
        'Ses bağlantısı kurulamadı',
        'İki telefonun da internete bağlı olduğunu kontrol edin. Telsiz '
            'denemeyi sürdürüyor.',
      ),
    };
  }
}

class _ChannelPill extends StatelessWidget {
  const _ChannelPill(this.state);

  final WalkieState state;

  @override
  Widget build(BuildContext context) {
    final connected = state.status == WalkieStatus.connected;
    return StatusPill(
      label: switch (state.status) {
        WalkieStatus.connected => 'Bağlı',
        WalkieStatus.waitingForPeer => 'Bekleniyor',
        WalkieStatus.unavailable => 'Bağlanamadı',
        _ => 'Bağlanıyor',
      },
      color: connected ? AppColors.success : AppColors.textSecondary,
      background: connected ? AppColors.successSoft : AppColors.surfaceMuted,
    );
  }
}
