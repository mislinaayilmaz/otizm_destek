import 'package:flutter/material.dart';

import 'package:otizm_destek/backend/models/activity_type.dart';

import 'package:otizm_destek/frontend/screens/child/widgets/child_widgets.dart';
import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';

/// Sakinleşme köşesi: yavaşça büyüyüp küçülen nefes balonu.
///
/// Çocuk bu ekrana girdiğinde ebeveyn panelinde "Şu an: Sakinleşme" görünür.
/// TODO(ses): İsteğe bağlı beyaz gürültü / yağmur sesi.
/// TODO(bildirim): Ebeveyne anlık bildirim (FCM).
class CalmCornerScreen extends StatelessWidget {
  const CalmCornerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ChildPage(
      activity: ActivityType.calm,
      body: Center(child: _BreathingBubble()),
    );
  }
}

class _BreathingBubble extends StatefulWidget {
  const _BreathingBubble();

  @override
  State<_BreathingBubble> createState() => _BreathingBubbleState();
}

class _BreathingBubbleState extends State<_BreathingBubble>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: ChildUi.breathHalfCycle,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Ebeveyn animasyonları kapattıysa (ChildShell -> MediaQuery) balon durur.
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
        final size = still ? 200.0 : 140 + 120 * t;
        final breathingIn = _controller.status == AnimationStatus.forward;
        final label = still
            ? 'Yavaşça nefes al… ve ver.'
            : breathingIn
            ? 'Nefes al'
            : 'Nefes ver';

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: 280,
              child: Center(
                child: Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.calmTeal.withValues(alpha: 0.7),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),
            Text(label, style: Theme.of(context).textTheme.headlineMedium),
          ],
        );
      },
    );
  }
}
