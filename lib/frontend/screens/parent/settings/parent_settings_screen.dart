import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:otizm_destek/backend/local/local_storage.dart';
import 'package:otizm_destek/backend/services/biometric_service.dart';
import 'package:otizm_destek/backend/state/auth_controller.dart';
import 'package:otizm_destek/backend/state/data_providers.dart';
import 'package:otizm_destek/backend/state/mode_switcher.dart';

import 'package:otizm_destek/frontend/routes.dart';
import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/utils/strings.dart';
import 'package:otizm_destek/frontend/widgets/widgets.dart';

import 'package:otizm_destek/frontend/screens/parent/widgets/help_phone.dart';
import 'package:otizm_destek/frontend/screens/parent/widgets/parent_tab_header.dart';

class ParentSettingsScreen extends ConsumerStatefulWidget {
  const ParentSettingsScreen({super.key});

  @override
  ConsumerState<ParentSettingsScreen> createState() =>
      _ParentSettingsScreenState();
}

class _ParentSettingsScreenState extends ConsumerState<ParentSettingsScreen> {
  late bool _biometric = ref.read(localStorageProvider).biometricEnabled;

  Future<void> _toggleBiometric(bool enable) async {
    if (enable) {
      // Açarken Face ID'nin gerçekten çalıştığını doğrula.
      final ok = await ref
          .read(biometricAuthProvider)
          .authenticate(context.strings.faceIdEnableReason);
      if (!ok) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(context.strings.faceIdFailed)));
        }
        return;
      }
    }
    await ref.read(localStorageProvider).setBiometricEnabled(enable);
    setState(() => _biometric = enable);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final parent = ref.watch(authControllerProvider);
    final child = ref.watch(selectedChildProvider);
    final children = ref.watch(myChildrenProvider).value ?? const [];
    final initial = parent?.name.characters.firstOrNull ?? '?';

    return SafeArea(
      child: ListView(
        padding: AppSpacing.page,
        children: [
          ParentTabHeader(context.strings.settings),
          const SizedBox(height: AppSpacing.lg),
          AppCard(
            onTap: () => context.push(Routes.parentProfile),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: AppColors.primarySoft,
                  child: Text(
                    initial,
                    style: text.titleLarge?.copyWith(color: AppColors.primary),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(parent?.name ?? '', style: text.titleMedium),
                      Text(parent?.email ?? '', style: text.bodyMedium),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: ListTile(
              leading: const Icon(Icons.manage_accounts_outlined),
              title: Text(context.strings.updateMyDetails),
              subtitle: Text(context.strings.updateMyDetailsHint),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push(Routes.parentProfile),
            ),
          ),
          SectionHeader(context.strings.childrenTitle),
          _Group(
            children: [
              for (final child in children)
                ListTile(
                  leading: Text(
                    child.avatar,
                    style: const TextStyle(fontSize: 24),
                  ),
                  title: Text(child.name),
                  subtitle: Text(context.strings.childYears(child.age)),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push(Routes.childEdit(child.id)),
                ),
              ListTile(
                leading: const Icon(Icons.add_rounded),
                title: Text(context.strings.childAdd),
                onTap: () => context.push(Routes.addChild),
              ),
            ],
          ),
          if (child != null) ...[
            SectionHeader(context.strings.help),
            _Group(children: [HelpPhoneTile(child: child)]),
          ],
          SectionHeader(context.strings.security),
          _Group(
            children: [
              SwitchListTile(
                secondary: const Icon(Icons.face_rounded),
                title: Text(context.strings.faceIdLock),
                subtitle: Text(context.strings.faceIdLockHint),
                value: _biometric,
                onChanged: _toggleBiometric,
              ),
              ListTile(
                leading: const Icon(Icons.pin_outlined),
                title: Text(context.strings.changePin),
                subtitle: Text(context.strings.changePinHint),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => showDialog<void>(
                  context: context,
                  builder: (_) => const _ChangePinDialog(),
                ),
              ),
            ],
          ),
          SectionHeader(context.strings.language),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const LanguageSwitch(),
                const SizedBox(height: AppSpacing.sm),
                Text(context.strings.languageHint, style: text.bodyMedium),
              ],
            ),
          ),
          SectionHeader(context.strings.thisDevice),
          _Group(
            children: [
              if (child != null)
                ListTile(
                  leading: const Icon(Icons.child_care_rounded),
                  title: Text(context.strings.switchToChildFor(child.name)),
                  subtitle: Text(context.strings.faceIdToReturn),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () =>
                      ref.read(modeSwitcherProvider).switchToChild(child.id),
                ),
              ListTile(
                leading: const Icon(Icons.swap_horiz_rounded),
                title: Text(context.strings.makeChildsPhone),
                subtitle: Text(context.strings.makeChildsPhoneHint),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () async {
                  final ok = await showConfirmDialog(
                    context,
                    title: context.strings.makeChildsPhoneAsk,
                    message: context.strings.makeChildsPhoneDetail,
                    confirmLabel: context.strings.change,
                  );
                  if (ok) {
                    await ref.read(modeSwitcherProvider).makeChildPhone();
                  }
                },
              ),
            ],
          ),
          SectionHeader(context.strings.privacy),
          AppCard(
            child: Text(context.strings.privacyDetail, style: text.bodyMedium),
          ),
          const SizedBox(height: AppSpacing.lg),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(foregroundColor: AppColors.danger),
            onPressed: () async {
              final ok = await showConfirmDialog(
                context,
                title: context.strings.signOutAsk,
                message: context.strings.signOutDetail,
                confirmLabel: context.strings.signOut,
                destructive: true,
              );
              if (!ok) return;
              await ref.read(modeSwitcherProvider).signOut();
            },
            icon: const Icon(Icons.logout_rounded),
            label: Text(context.strings.signOut),
          ),
        ],
      ),
    );
  }
}

/// Ayarlarda birbiriyle ilgili satırları tek kartta toplar.
class _Group extends StatelessWidget {
  const _Group({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const Divider(indent: 56),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// PIN değiştirme: önce şimdiki PIN, sonra iki kez yenisi.
class _ChangePinDialog extends StatefulWidget {
  const _ChangePinDialog();

  @override
  State<_ChangePinDialog> createState() => _ChangePinDialogState();
}

class _ChangePinDialogState extends State<_ChangePinDialog> {
  bool _verified = false;

  void _next() => setState(() => _verified = true);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        _verified ? context.strings.newPin : context.strings.currentPin,
        textAlign: TextAlign.center,
      ),
      scrollable: true,
      content: _verified
          ? NewPinEntry(onSaved: () => Navigator.of(context).pop())
          : PinEntry(onCorrect: _next, onForgot: _next),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.strings.cancel),
        ),
      ],
    );
  }
}
