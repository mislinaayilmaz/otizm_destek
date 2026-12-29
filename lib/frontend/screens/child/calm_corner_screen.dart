import 'package:flutter/material.dart';

import 'package:otizm_destek/backend/models/activity_type.dart';

import 'package:otizm_destek/frontend/screens/child/widgets/child_widgets.dart';
import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';

/// Sakinleşme köşesi: Bulut yavaşça büyüyüp küçülür, çocuk onunla nefes alır.
///
/// Çocuk bu ekrana girdiğinde ebeveyn panelinde "Şu an: Sakinleş" görünür.
/// TODO(ses): İsteğe bağlı beyaz gürültü / yağmur sesi.
class CalmCornerScreen extends StatelessWidget {
  const CalmCornerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChildPage.activity(
      ActivityType.calm,
      body: const Padding(
        padding: EdgeInsets.only(bottom: ChildUi.dockClearance),
        child: Center(child: _BreathingBulut()),
      ),
    );
  }
}

class _BreathingBulut extends StatefulWidget {
  const _BreathingBulut();

  @override
  State<_BreathingBulut> createState() => _BreathingBulutState();
}

class _BreathingBulutState extends State<_BreathingBulut>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: ChildUi.breathHalfCycle,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Ebeveyn animasyonları kapattıysa (ChildShell → MediaQuery) Bulut durur.
    if (MediaQuery.of(context).disableAnimations) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.of(context).disableAnimations;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = Curves.easeInOut.transform(_controller.value);
        final breathingIn = _controller.status == AnimationStatus.forward;
        final label = still
            ? 'Yavaşça nefes al… ve ver.'
            : breathingIn
            ? 'Burnundan nefes al'
            : 'Ağzından yavaşça ver';

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: 320,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Bulut'un arkasında genişleyip daralan yumuşak hale.
                  Container(
                    width: still ? 250 : 180 + 120 * t,
                    height: still ? 250 : 180 + 120 * t,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.aqua.withValues(alpha: 0.6),
                    ),
                  ),
                  Transform.scale(
                    scale: still ? 1 : 0.9 + 0.2 * t,
                    child: const BulutCharacter(
                      size: 190,
                      face: BulutFace.calm,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(label, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: AppSpacing.sm),
            const Text(
              'Bulut büyürken al, küçülürken ver.',
              style: TextStyle(fontSize: 18, color: AppColors.childTextSoft),
            ),
          ],
        );
      },
    );
  }
}
