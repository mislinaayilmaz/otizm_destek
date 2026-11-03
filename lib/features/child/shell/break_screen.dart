import 'package:flutter/material.dart';

import '../logic/screen_time_policy.dart';
import '../widgets/hold_to_exit_button.dart';

/// Ekran süresi dolduğunda veya izinli saatlerin dışında gösterilir.
///
/// Ani bir "kapandı" yerine sakin, açıklayıcı bir mola ekranı sunar.
class BreakScreen extends StatelessWidget {
  const BreakScreen({super.key, required this.status});

  final ScreenTimeStatus status;

  @override
  Widget build(BuildContext context) {
    final message = status == ScreenTimeStatus.limitReached
        ? 'Bugünlük oyun süresi bitti.\nYarın yine görüşürüz!'
        : 'Şimdi dinlenme zamanı.';

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            const Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: EdgeInsets.all(16),
                child: HoldToExitButton(),
              ),
            ),
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('🌙', style: TextStyle(fontSize: 96)),
                    const SizedBox(height: 24),
                    Text(
                      'Mola zamanı',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
