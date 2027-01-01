import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/local/local_storage.dart';
import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/state/auth_controller.dart';
import 'package:otizm_destek/backend/state/data_providers.dart';
import 'package:otizm_destek/backend/state/device_mode_controller.dart';
import 'package:otizm_destek/backend/state/mode_switcher.dart';
import 'package:otizm_destek/backend/state/pairing_controller.dart';

import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/utils/strings.dart';
import 'package:otizm_destek/frontend/widgets/bulut_character.dart';
import 'package:otizm_destek/frontend/widgets/widgets.dart';

/// İlk ekran; uygulama her açıldığında gelir: "Çocuk mu, ebeveyn mi?"
///
/// Çocuk hiçbir şey sorulmadan kendi ekranına girer. Ebeveyn ilk kez giriş
/// yapar veya hesap açar, sonraki açılışlarda Face ID ya da PIN yeter.
class ChooserScreen extends ConsumerStatefulWidget {
  const ChooserScreen({super.key});

  @override
  ConsumerState<ChooserScreen> createState() => _ChooserScreenState();
}

class _ChooserScreenState extends ConsumerState<ChooserScreen> {
  /// Çocuk modu açılamadıysa nedeni.
  String? _message;
  bool _busy = false;

  void _select(DeviceMode mode) =>
      ref.read(deviceModeProvider.notifier).select(mode);

  Future<void> _openChild() async {
    setState(() {
      _busy = true;
      _message = null;
    });
    final message = await _enterChildMode();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _message = message;
    });
  }

  /// Çocuk modunu açar; açılamazsa ekranda gösterilecek nedeni döner.
  Future<String?> _enterChildMode() async {
    final strings = context.strings;
    final lastChildId = ref.read(pairedChildIdProvider);
    final signedIn = ref.read(authControllerProvider) != null;

    if (ref.read(localStorageProvider).isChildsOwnPhone) {
      _select(DeviceMode.child);
      return null;
    }
    if (!signedIn) {
      // Ebeveynin telefonunda çocuk modu onun oturumuyla çalışır; oturum yoksa
      // Yardım da çalışmaz. Hiç kullanılmamış telefonda ise kod istenir.
      if (lastChildId != null) return strings.childNeedsParent;
      _select(DeviceMode.child);
      return null;
    }

    final children = await _myChildren();
    if (!mounted) return null;
    final String? childId;
    if (children == null) {
      if (lastChildId == null) return strings.loadFailed;
      childId = lastChildId;
    } else if (children.isEmpty) {
      return strings.noChildYet;
    } else if (children.any((child) => child.id == lastChildId)) {
      childId = lastChildId;
    } else if (children.length == 1) {
      childId = children.single.id;
    } else {
      childId = await _askWhichChild(children);
    }
    if (childId != null) {
      await ref.read(modeSwitcherProvider).switchToChild(childId);
    }
    return null;
  }

  /// Bağlantı yoksa çocuk bekletilmez; `null` döner.
  Future<List<ChildProfile>?> _myChildren() async {
    try {
      return await ref
          .read(myChildrenProvider.future)
          .timeout(const Duration(seconds: 3));
    } catch (e) {
      debugPrint('Çocuk listesi alınamadı: $e');
      return null;
    }
  }

  Future<String?> _askWhichChild(List<ChildProfile> children) =>
      showModalBottomSheet<String>(
        context: context,
        builder: (context) => SafeArea(
          child: ListView(
            shrinkWrap: true,
            padding: AppSpacing.page,
            children: [
              Text(
                context.strings.whichChild,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.md),
              for (final child in children)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: AppCard(
                    onTap: () => Navigator.of(context).pop(child.id),
                    child: Row(
                      children: [
                        AvatarBadge(child.avatar),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Text(
                            child.name,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      );

  Future<void> _openParent() async {
    if (!ref.read(localStorageProvider).isChildsOwnPhone) {
      return _select(DeviceMode.parent);
    }
    if (await verifyParent(context, ref)) {
      ref.read(modeSwitcherProvider).switchToParent();
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final text = Theme.of(context).textTheme;
    // Liste şimdiden yüklensin; "Çocuk"a dokunulunca beklenmesin.
    ref.watch(myChildrenProvider);

    final parentDetail = ref.watch(localStorageProvider).isChildsOwnPhone
        ? strings.parentCardPin
        : ref.watch(authControllerProvider) != null
        ? strings.parentCardUnlock
        : strings.parentCardSignIn;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: AppSpacing.page,
          children: [
            const Center(child: LanguageSwitch()),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Autism Support',
              textAlign: TextAlign.center,
              style: text.displaySmall,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              strings.whoWillUse,
              textAlign: TextAlign.center,
              style: text.titleLarge,
            ),
            const SizedBox(height: AppSpacing.xl),
            _ChoiceCard(
              picture: const BulutCharacter(size: 128),
              color: AppColors.sky,
              title: strings.child,
              detail: strings.childCardDetail,
              onTap: _busy ? null : _openChild,
            ),
            const SizedBox(height: AppSpacing.md),
            _ChoiceCard(
              picture: const Icon(
                Icons.supervisor_account_rounded,
                size: 56,
                color: AppColors.primary,
              ),
              color: AppColors.surface,
              title: strings.parent,
              detail: parentDetail,
              onTap: _busy ? null : _openParent,
            ),
            if (_message case final message?) ...[
              const SizedBox(height: AppSpacing.md),
              Text(message, textAlign: TextAlign.center, style: text.bodyLarge),
            ],
          ],
        ),
      ),
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    required this.picture,
    required this.color,
    required this.title,
    required this.detail,
    required this.onTap,
  });

  final Widget picture;
  final Color color;
  final String title;
  final String detail;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: AppCard(
          onTap: onTap,
          color: color,
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              ExcludeSemantics(child: picture),
              const SizedBox(height: AppSpacing.md),
              Text(title, style: text.headlineSmall),
              const SizedBox(height: AppSpacing.xs),
              Text(
                detail,
                textAlign: TextAlign.center,
                style: text.bodyMedium?.copyWith(color: AppColors.textPrimary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
