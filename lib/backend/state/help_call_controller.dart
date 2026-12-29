import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/logic/help_call_policy.dart';
import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/repositories/repository_providers.dart';
import 'package:otizm_destek/backend/services/location_service.dart';

import 'data_providers.dart';
import 'pairing_controller.dart';

/// Çocuğun yardım çağrısını başlatır ve iptal eder.
///
/// Yardım ekranından bağımsız yaşar: çocuk düğmeye basıp ekrandan hemen
/// çıksa da çağrı gider.
class HelpCallController {
  HelpCallController(this._ref);

  final Ref _ref;

  /// Çağrıya eklenecek konum en fazla bu kadar eski olabilir.
  static const _maxLocationAge = Duration(minutes: 10);

  /// Çağrıdan önceki kısa sorgular en fazla bu kadar bekletir.
  static const _lookupLimit = Duration(milliseconds: 500);

  Future<EmergencyAlert?>? _starting;
  bool _cancelled = false;

  /// Süren bir çağrı varsa onu döner, yoksa yenisini gönderir.
  Future<EmergencyAlert?> start() {
    _cancelled = false;
    return _starting ??= _start().whenComplete(() => _starting = null);
  }

  /// "Yanlışlıkla bastım". İnternet yokken de beklemez.
  void cancel(EmergencyAlert? alert) {
    if (alert == null) {
      _cancelled = true;
      return;
    }
    _ref
        .read(communicationRepositoryProvider)
        .updateAlertStatus(alert.childId, alert.id, AlertStatus.cancelled)
        .ignore();
  }

  /// Çağrı konum ölçümünü beklemeden gider: GPS birkaç saniye sürebilir ve
  /// ebeveynin haber alması gecikmemeli. Cihazın yakın zamanda bildiği bir
  /// konum varsa çağrıya eklenir; taze ölçüm ardından anlık duruma yazılır ve
  /// ebeveynin uyarısı ikisinden yeni olanı gösterir.
  Future<EmergencyAlert?> _start() async {
    final childId = _ref.read(pairedChildIdProvider);
    if (childId == null) return null;
    final location = _ref.read(locationServiceProvider);

    final (open, last) = await (
      _quick(_ref.read(openAlertsProvider(childId).future)),
      _quick(location.lastKnown()),
    ).wait;
    if (_cancelled) return null;

    final ongoing = HelpCallPolicy.ongoing(open ?? const [], DateTime.now());
    if (ongoing != null) return ongoing;

    final recent = last != null && last.isNewerThan(_maxLocationAge)
        ? last
        : null;
    final alert = await _ref
        .read(communicationRepositoryProvider)
        .raiseAlert(
          childId,
          latitude: recent?.latitude,
          longitude: recent?.longitude,
        );
    _reportFreshLocation(childId).ignore();
    return alert;
  }

  /// Geciken veya hata veren sorgu çağrıyı durdurmaz; sonucu yok sayılır.
  static Future<T?> _quick<T>(Future<T> lookup) => lookup
      .then<T?>((value) => value)
      .timeout(_lookupLimit, onTimeout: () => null)
      .catchError((Object _) => null);

  Future<void> _reportFreshLocation(String childId) async {
    final children = _ref.read(childRepositoryProvider);
    final fix = await _ref.read(locationServiceProvider).current();
    if (fix == null) return;
    await children.updateLocation(
      childId,
      fix.latitude,
      fix.longitude,
      accuracyM: fix.accuracyM,
    );
  }
}

final helpCallControllerProvider = Provider<HelpCallController>(
  HelpCallController.new,
);
