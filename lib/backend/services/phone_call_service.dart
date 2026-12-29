import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

/// Telefonla arama; internet gerektirmez.
abstract class PhoneCaller {
  /// iPhone'un arama penceresini açar. Cihaz arama yapamıyorsa `false` döner.
  Future<bool> call(String number);
}

class DevicePhoneCaller implements PhoneCaller {
  @override
  Future<bool> call(String number) async {
    try {
      return await launchUrl(Uri(scheme: 'tel', path: number));
    } on PlatformException {
      return false;
    }
  }
}

/// Testler için: aranan numaraları biriktirir.
class FakePhoneCaller implements PhoneCaller {
  final called = <String>[];
  bool succeeds = true;

  @override
  Future<bool> call(String number) async {
    if (succeeds) called.add(number);
    return succeeds;
  }
}

final phoneCallerProvider = Provider<PhoneCaller>((ref) => DevicePhoneCaller());
