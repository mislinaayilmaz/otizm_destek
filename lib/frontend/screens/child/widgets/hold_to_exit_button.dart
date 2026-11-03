import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/models/device_mode.dart';
import 'package:otizm_destek/backend/state/device_mode_controller.dart';

import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/widgets/widgets.dart';

/// Çocuk modundan çıkış: kilide 3 saniye basılı tutulur, ardından PIN sorulur.
///
/// İki adımlı olması, çocuğun yanlışlıkla çıkmasını engeller.
class HoldToExitButton extends ConsumerStatefulWidget {
  const HoldToExitButton({super.key});

  @override
  ConsumerState<HoldToExitButton> createState() => _HoldToExitButtonState();
}

class _HoldToExitButtonState extends ConsumerState<HoldToExitButton>
    with SingleTickerProviderStateMixin {
  late final _hold = AnimationController(
    vsync: this,
    duration: ChildUi.exitHoldDuration,
  )..addStatusListener(_onHoldStatus);

  Future<void> _onHoldStatus(AnimationStatus status) async {
    if (status != AnimationStatus.completed) return;
    _hold.reset();
    final unlocked = await showParentPinDialog(context);
    if (unlocked) {
      await ref.read(deviceModeProvider.notifier).select(DeviceMode.unset);
    }
  }

  @override
  void dispose() {
    _hold.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Ebeveyn çıkışı, basılı tutun',
      child: GestureDetector(
        onTapDown: (_) => _hold.forward(),
        onTapUp: (_) => _hold.reverse(),
        onTapCancel: () => _hold.reverse(),
        child: SizedBox.square(
          dimension: 48,
          child: AnimatedBuilder(
            animation: _hold,
            builder: (_, _) => Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: _hold.value,
                  strokeWidth: 3,
                  color: AppColors.childTextSoft,
                  backgroundColor: Colors.transparent,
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
