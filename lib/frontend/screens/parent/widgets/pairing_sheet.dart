import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/repositories/repository_providers.dart';
import 'package:otizm_destek/backend/state/data_providers.dart';

import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/utils/time_format.dart';
import 'package:otizm_destek/frontend/widgets/widgets.dart';

/// Çocuğun telefonunu bağlamak için kod verir, bağlı telefonları listeler.
/// Telefonun onayı ayrı pencerede istenir (bkz. `device_approval.dart`).
Future<void> showPairingSheet(BuildContext context, ChildProfile child) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _PairingSheet(child: child),
    );

class _PairingSheet extends ConsumerStatefulWidget {
  const _PairingSheet({required this.child});

  final ChildProfile child;

  @override
  ConsumerState<_PairingSheet> createState() => _PairingSheetState();
}

class _PairingSheetState extends ConsumerState<_PairingSheet> {
  static const _patience = Duration(seconds: 10);

  /// Telefon uykudayken sayaç durur; uygulamaya dönünce süreye yeniden bakılır.
  late final _lifecycle = AppLifecycleListener(onResume: _watchExpiry);

  Timer? _expiry;
  PairingCode? _code;
  bool _expired = false;
  bool _connected = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _lifecycle;
    ref.listenManual(childDevicesProvider(widget.child.id), (previous, next) {
      final before = _approvedIds(previous?.value);
      final now = _approvedIds(next.value);
      if (previous?.value != null && now.difference(before).isNotEmpty) {
        setState(() => _connected = true);
      }
    });
    _newCode();
  }

  @override
  void dispose() {
    _expiry?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  Set<String> _approvedIds(List<ChildDevice>? devices) => {
    for (final device in devices ?? const <ChildDevice>[])
      if (device.approved) device.id,
  };

  Future<void> _newCode() async {
    setState(() {
      _code = null;
      _expired = false;
      _connected = false;
      _error = null;
    });
    try {
      final code = await ref
          .read(childRepositoryProvider)
          .createPairingCode(widget.child.id)
          .timeout(_patience);
      if (!mounted) return;
      setState(() => _code = code);
      _watchExpiry();
    } on Exception {
      if (!mounted) return;
      setState(
        () => _error = 'Kod alınamadı. İnternet bağlantınızı kontrol edin.',
      );
    }
  }

  void _watchExpiry() {
    _expiry?.cancel();
    final code = _code;
    if (code == null) return;
    final left = code.expiresAt.difference(DateTime.now());
    if (left.isNegative) {
      setState(() => _expired = true);
    } else {
      _expiry = Timer(left, () => setState(() => _expired = true));
    }
  }

  Future<void> _remove(ChildDevice device) async {
    final name = widget.child.name;
    final confirmed = await showConfirmDialog(
      context,
      title: 'Telefon kaldırılsın mı?',
      message:
          'Bu telefon $name profilinden çıkar ve artık yardım çağrısı '
          'gönderemez. Yeniden bağlamak için yeni kod gerekir.',
      confirmLabel: 'Kaldır',
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    try {
      await ref
          .read(childRepositoryProvider)
          .removeDevice(widget.child.id, device.id)
          .timeout(_patience);
    } on Exception {
      if (!mounted) return;
      setState(
        () => _error =
            'Telefon henüz kaldırılamadı. İnternet bağlantınızı kontrol edin.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final devices =
        ref.watch(childDevicesProvider(widget.child.id)).value ?? const [];
    final phones = [
      for (final device in devices)
        if (device.approved) device,
    ];

    return SafeArea(
      child: SingleChildScrollView(
        padding: AppSpacing.page,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${widget.child.name} · Telefon bağla',
              style: text.titleLarge,
            ),
            const SizedBox(height: AppSpacing.md),
            ..._codeArea(text),
            ErrorText(_error),
            if (phones.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              const Divider(),
              for (final phone in phones)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.smartphone_rounded),
                  title: const Text('Bağlı telefon'),
                  subtitle: Text('${TimeFormat.day(phone.pairedAt)} bağlandı'),
                  trailing: TextButton(
                    onPressed: () => _remove(phone),
                    child: const Text('Kaldır'),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _codeArea(TextTheme text) {
    if (_connected) {
      return [
        const Icon(
          Icons.check_circle_rounded,
          size: 56,
          color: AppColors.success,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text('Telefon bağlandı', style: text.titleMedium),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Kuruluma çocuğun telefonunda devam edin.',
          textAlign: TextAlign.center,
          style: text.bodyMedium,
        ),
        const SizedBox(height: AppSpacing.md),
        PrimaryButton(
          label: 'Tamam',
          onPressed: () => Navigator.of(context).pop(),
        ),
      ];
    }
    if (_error != null && _code == null) {
      return [
        OutlinedButton(onPressed: _newCode, child: const Text('Tekrar dene')),
      ];
    }
    if (_expired) {
      return [
        Text(
          'Kodun süresi doldu.',
          textAlign: TextAlign.center,
          style: text.bodyMedium,
        ),
        const SizedBox(height: AppSpacing.md),
        PrimaryButton(label: 'Yeni kod al', onPressed: _newCode),
      ];
    }
    final code = _code;
    if (code == null) {
      return const [
        Padding(
          padding: EdgeInsets.all(AppSpacing.lg),
          child: CircularProgressIndicator(),
        ),
      ];
    }
    return [
      Text(
        'Çocuğun telefonunda giriş ekranındaki "Bu telefonu çocuğum '
        'kullanacak" düğmesine dokunup bu kodu girin. Sonra bağlantıyı buradan onaylayın.',
        textAlign: TextAlign.center,
        style: text.bodyMedium,
      ),
      const SizedBox(height: AppSpacing.md),
      BigCode(code.code),
      const SizedBox(height: AppSpacing.xs),
      CopyButton(text: code.code),
      Text(
        'Kod 10 dakika geçerli ve tek kullanımlıktır.',
        textAlign: TextAlign.center,
        style: text.bodyMedium,
      ),
    ];
  }
}
