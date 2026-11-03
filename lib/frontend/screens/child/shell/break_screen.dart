import 'package:flutter/material.dart';

import 'package:otizm_destek/backend/logic/screen_time_policy.dart';

import 'package:otizm_destek/frontend/screens/child/widgets/child_widgets.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';

/// Ekran süresi dolduğunda veya izinli saatlerin dışında gösterilir.
///
/// Ani bir "kapandı" yerine sakin, açıklayıcı bir mola ekranı sunar.
/// Alttaki Yardım düğmesi bu ekranda da çalışır.
class BreakScreen extends StatelessWidget {
  const BreakScreen({super.key, required this.status});

  final ScreenTimeStatus status;

  @override
  Widget build(BuildContext context) {
    final message = status == ScreenTimeStatus.limitReached
        ? 'Bugünlük ekran süresi bitti.\nYarın yine görüşürüz!'
        : 'Şimdi dinlenme zamanı.';

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: ChildUi.dockClearance),
              child: ChildMessage(
                emoji: '🌙',
                title: 'Mola zamanı',
                message: message,
              ),
            ),
            const Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.md),
                child: ParentSwitchButton(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
