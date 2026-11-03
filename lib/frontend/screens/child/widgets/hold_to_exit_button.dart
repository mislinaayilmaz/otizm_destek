import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/models/device_mode.dart';
import 'package:otizm_destek/backend/state/device_mode_controller.dart';

import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/widgets/widgets.dart';

/// Çocuk modundan ebeveyn moduna dönüş: kilide 3 saniye basılı tutulur,
/// ardından ebeveyn PIN'i sorulur.
///
/// İki adımlı olması çocuğun yanlışlıkla çıkmasını engeller. Kısa dokunuşta
/// ebeveyne ne yapacağını söyleyen sakin bir ipucu çıkar.
class HoldToExitButton extends ConsumerStatefulWidget {
  const HoldToExitButton({super.key});

  @override
  ConsumerState<HoldToExitButton> createState() => _HoldToExitButtonState();
}

class _HoldToExitButtonState extends ConsumerState<HoldToExitButton>
    with SingleTickerProviderStateMixin {
  /// Bundan kısa basışlar "dokunma" sayılır ve ipucu gösterilir.
  static const _tapThreshold = 0.15;

  late final AnimationController _hold;

  @override
  void initState() {
    super.initState();
    _hold = AnimationController(vsync: this, duration: ChildUi.exitHoldDuration)
      ..addStatusListener(_onHoldStatus);
  }

  @override
  void dispose() {
    _hold.dispose();
    super.dispose();
  }

  Future<void> _onHoldStatus(AnimationStatus status) async {
    if (status != AnimationStatus.completed) return;
    _hold.reset();
    final unlocked = await showParentPinDialog(context);
    if (unlocked) {
      // Ebeveyn oturumu açıksa doğrudan ebeveyn ana sayfasına, değilse girişe gider.
      await ref.read(deviceModeProvider.notifier).select(DeviceMode.parent);
    }
  }

  void _onRelease() {
    if (_hold.isCompleted) return;
    // Sayaç ilk karesini çizmeden bırakılsa bile (çok kısa dokunuş) durdurulur;
    // yoksa kendi kendine tamamlanıp PIN penceresini açardı.
    if (_hold.value < _tapThreshold) _showHint();
    _hold.reverse();
  }

  void _showHint() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Ebeveyn: çıkmak için kilide 3 saniye basılı tutun.'),
          duration: Duration(seconds: 3),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Ebeveyn çıkışı. Üç saniye basılı tutun.',
      // GestureDetector yerine Listener: parmak/fare biraz kaysa bile
      // basılı tutma iptal olmaz ve sayaç gecikmeden başlar.
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (_) => _hold.forward(),
        onPointerUp: (_) => _onRelease(),
        onPointerCancel: (_) => _onRelease(),
        child: SizedBox.square(
          dimension: ChildUi.minTouchSize,
          child: AnimatedBuilder(
            animation: _hold,
            builder: (_, _) => Stack(
              alignment: Alignment.center,
              children: [
                SizedBox.square(
                  dimension: 44,
                  child: CircularProgressIndicator(
                    value: _hold.value,
                    strokeWidth: 3,
                    color: AppColors.childTextSoft,
                    backgroundColor: AppColors.childTextSoft.withValues(
                      alpha: 0.15,
                    ),
                  ),
                ),
                const Icon(Icons.lock_outline, color: AppColors.childTextSoft),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
