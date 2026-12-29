import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/repositories/repository_providers.dart';
import 'package:otizm_destek/backend/state/data_providers.dart';

import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/widgets/widgets.dart';

/// Kodu giren telefonu ebeveyne sorar. Kodu tahmin eden bir yabancı da istek
/// açabilir; iki ekrandaki sayının aynı olması telefonun yanınızda olduğunu
/// gösterir.
Future<void> showDeviceApproval(
  BuildContext context, {
  required ChildProfile child,
  required ChildDevice device,
}) => showDialog<void>(
  context: context,
  barrierDismissible: false,
  builder: (_) => _DeviceApprovalDialog(child: child, device: device),
);

class _DeviceApprovalDialog extends ConsumerStatefulWidget {
  const _DeviceApprovalDialog({required this.child, required this.device});

  final ChildProfile child;
  final ChildDevice device;

  @override
  ConsumerState<_DeviceApprovalDialog> createState() =>
      _DeviceApprovalDialogState();
}

class _DeviceApprovalDialogState extends ConsumerState<_DeviceApprovalDialog> {
  bool _saving = false;
  bool _closed = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    ref.listenManual(
      childDevicesProvider(widget.child.id),
      (_, next) => next.whenData(_onDevices),
    );
  }

  /// Cevap verilince (bu telefondan ya da başkasından) veya çocuğun telefonu
  /// vazgeçince pencere kendiliğinden kapanır.
  void _onDevices(List<ChildDevice> devices) {
    final waiting = devices.any(
      (device) =>
          device.id == widget.device.id &&
          !device.approved &&
          device.checkNumber == widget.device.checkNumber,
    );
    if (waiting || _closed || !mounted) return;
    _closed = true;
    closeDialog(context);
  }

  Future<void> _answer({required bool approve}) async {
    setState(() {
      _saving = true;
      _error = null;
    });
    final children = ref.read(childRepositoryProvider);
    try {
      await (approve
              ? children.approveDevice(widget.child.id, widget.device.id)
              : children.removeDevice(widget.child.id, widget.device.id))
          .timeout(const Duration(seconds: 10));
    } on Exception {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = 'Kaydedilemedi. İnternet bağlantınızı kontrol edin.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Yeni telefon bağlanmak istiyor'),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Bir telefon ${widget.child.name} profilinin kodunu girdi. '
            'O telefonun ekranında bu sayı yazıyor mu?',
          ),
          const SizedBox(height: AppSpacing.md),
          BigCode(widget.device.checkNumber ?? ''),
          const SizedBox(height: AppSpacing.md),
          const Text('Kodu siz girmediyseniz reddedin.'),
          ErrorText(_error),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => _answer(approve: false),
          child: const Text('Farklı, reddet'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
          onPressed: _saving ? null : () => _answer(approve: true),
          child: const Text('Aynı, onayla'),
        ),
      ],
    );
  }
}
