import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/services/location_service.dart';
import 'package:otizm_destek/backend/state/location_reporter.dart';
import 'package:otizm_destek/backend/state/location_setup_controller.dart';
import 'package:otizm_destek/backend/state/pairing_controller.dart';
import 'package:otizm_destek/backend/state/parent_pin.dart';

import 'package:otizm_destek/frontend/routes.dart';
import 'package:otizm_destek/frontend/screens/child/widgets/child_widgets.dart';
import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/widgets/widgets.dart';

/// Ayrı çocuk cihazında eşleşmeden sonra bir kez açılan "Konum paylaşımı".
///
/// Metin ebeveyne hitap eder: cihaz o sırada ebeveynin elindedir. iPhone'un
/// izin penceresi yalnızca burada, ebeveynin dokunmasıyla açılır; çocuk
/// modunun başka hiçbir yerinde (Yardım, oyunlar) açılmaz.
class LocationSetupScreen extends ConsumerStatefulWidget {
  const LocationSetupScreen({super.key});

  @override
  ConsumerState<LocationSetupScreen> createState() =>
      _LocationSetupScreenState();
}

class _LocationSetupScreenState extends ConsumerState<LocationSetupScreen>
    with WidgetsBindingObserver {
  bool _needsPin = false;
  LocationAccess? _access;
  bool _busy = false;

  LocationService get _location => ref.read(locationServiceProvider);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _start();
  }

  /// Çocuk modundan çıkış PIN'i yoksa önce o belirlenir.
  Future<void> _start() async {
    final hasPin = await ref.read(parentPinProvider).isSet();
    if (!mounted) return;
    if (hasPin) {
      await _check();
    } else {
      setState(() => _needsPin = true);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Ebeveyn iPhone Ayarları'ndan dönünce izin yeniden okunur.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !_needsPin) _check();
  }

  /// İzin zaten verilmiş ve konum kesinse ekran kendiliğinden kapanır.
  Future<void> _check() async {
    final access = await _location.access();
    if (!mounted) return;
    if (access.granted && await _location.isPrecise() != false) {
      await _finish();
      return;
    }
    setState(() => _access = access);
  }

  Future<void> _allow() async {
    setState(() => _busy = true);
    var access = await _location.requestWhenInUse();
    if (access.granted && await _location.isPrecise() == false) {
      await _location.requestPrecise();
    }
    access = await _location.access();
    if (!mounted) return;
    if (access.granted) {
      await _finish();
    } else {
      setState(() {
        _access = access;
        _busy = false;
      });
    }
  }

  Future<void> _finish() async {
    final childId = ref.read(pairedChildIdProvider);
    if (childId != null) {
      await ref.read(locationReporterProvider.notifier).sendAccess(childId);
    }
    await ref.read(locationSetupNeededProvider.notifier).complete();
    if (mounted) context.go(Routes.childHome);
  }

  void _later() {
    ref.read(locationSetupNeededProvider.notifier).skipForNow();
    context.go(Routes.childHome);
  }

  @override
  Widget build(BuildContext context) {
    if (_needsPin) {
      return _ExitPinStep(
        onSaved: () {
          setState(() => _needsPin = false);
          _check();
        },
      );
    }
    final access = _access;
    final (title, message, primaryLabel, primaryAction) = switch (access) {
      LocationAccess.denied => (
        'Konum izni kapalı',
        'Çocuğunuzun yerini görebilmeniz için iPhone Ayarları\'nda '
            'Otizm Destek → Konum bölümünden "Uygulamayı Kullanırken"i seçin '
            've "Kesin Konum"u açın.',
        'Ayarları aç',
        _location.openSettings,
      ),
      LocationAccess.servicesOff => (
        'Konum Servisleri kapalı',
        'Bu telefonda konum tamamen kapalı. Ayarlar → Gizlilik ve Güvenlik → '
            'Konum Servisleri\'ni açın.',
        'Ayarları aç',
        _location.openSettings,
      ),
      _ => (
        'Ebeveyn için',
        'Çocuğunuzun yerini yalnızca siz görürsünüz. iPhone sorduğunda '
            '"Uygulamayı Kullanırken İzin Ver"i seçin; "Kesin Konum" açık kalsın.',
        'İzinleri ver',
        _allow,
      ),
    };

    return ChildPage(
      title: 'Konum paylaşımı',
      emoji: '📍',
      showBack: false,
      body: access == null
          ? const SizedBox.shrink()
          : Padding(
              // Düğmeler alttaki Yardım çubuğunun arkasında kalmasın.
              padding: const EdgeInsets.only(bottom: ChildUi.dockClearance),
              child: ChildMessage(
                emoji: '🗺️',
                title: title,
                message: message,
                actions: [
                  ChildButton(
                    label: primaryLabel,
                    icon: Icons.location_on_rounded,
                    color: AppColors.sky,
                    onPressed: _busy ? null : primaryAction,
                  ),
                  ChildButton(
                    label: 'Şimdi değil',
                    secondary: true,
                    onPressed: _busy ? null : _later,
                  ),
                ],
              ),
            ),
    );
  }
}

/// Kurulumun ilk adımı: çocuk modundan çıkarken sorulacak PIN.
class _ExitPinStep extends StatelessWidget {
  const _ExitPinStep({required this.onSaved});

  final VoidCallback onSaved;

  @override
  Widget build(BuildContext context) {
    return ChildPage(
      title: 'Ebeveyn için',
      emoji: '🔒',
      showBack: false,
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          ChildUi.dockClearance,
        ),
        child: Column(
          children: [
            const Text(
              'Çocuk modundan çıkarken bu PIN sorulur. Çocuğunuza söylemeyin.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.md),
            NewPinEntry(title: 'Çıkış PIN\'i belirleyin', onSaved: onSaved),
          ],
        ),
      ),
    );
  }
}
