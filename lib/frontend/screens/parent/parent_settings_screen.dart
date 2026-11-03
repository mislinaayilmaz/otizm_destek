import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/local/local_storage.dart';
import 'package:otizm_destek/backend/models/device_mode.dart';
import 'package:otizm_destek/backend/state/auth_controller.dart';
import 'package:otizm_destek/backend/state/device_mode_controller.dart';

import 'package:otizm_destek/frontend/widgets/widgets.dart';

class ParentSettingsScreen extends ConsumerWidget {
  const ParentSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final parent = ref.watch(authControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Ayarlar')),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: Text(parent?.name ?? ''),
            subtitle: Text(parent?.email ?? ''),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.pin_outlined),
            title: const Text('Ebeveyn PIN\'ini değiştir'),
            subtitle: const Text('Çocuk modundan çıkarken sorulur'),
            onTap: () => showDialog<void>(
              context: context,
              builder: (_) => const _ChangePinDialog(),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.child_care),
            title: const Text('Bu cihazı çocuk cihazı yap'),
            subtitle: const Text('Cihaz bir çocuk profiline eşleştirilir'),
            onTap: () =>
                ref.read(deviceModeProvider.notifier).select(DeviceMode.child),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Çıkış yap'),
            onTap: () => ref.read(authControllerProvider.notifier).signOut(),
          ),
        ],
      ),
    );
  }
}

class _ChangePinDialog extends ConsumerStatefulWidget {
  const _ChangePinDialog();

  @override
  ConsumerState<_ChangePinDialog> createState() => _ChangePinDialogState();
}

class _ChangePinDialogState extends ConsumerState<_ChangePinDialog> {
  String? _firstEntry;
  String? _error;

  Future<void> _onPin(String pin) async {
    if (_firstEntry == null) {
      setState(() {
        _firstEntry = pin;
        _error = null;
      });
      return;
    }
    if (pin != _firstEntry) {
      setState(() {
        _firstEntry = null;
        _error = 'PIN\'ler eşleşmedi, baştan girin.';
      });
      return;
    }
    await ref.read(localStorageProvider).setParentPin(pin);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        _firstEntry == null ? 'Yeni PIN' : 'Yeni PIN (tekrar)',
        textAlign: TextAlign.center,
      ),
      content: PinPad(onCompleted: _onPin, errorText: _error),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Vazgeç'),
        ),
      ],
    );
  }
}
