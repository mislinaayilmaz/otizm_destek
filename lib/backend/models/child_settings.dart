import 'package:flutter/foundation.dart';

import 'package:otizm_destek/backend/utils/read_map.dart';

import 'activity_type.dart';

/// Ebeveynin bir çocuk için belirlediği kısıtlamalar ve tercihler.
class ChildSettings {
  const ChildSettings({
    this.dailyLimitMinutes,
    this.allowedFromHour = 7,
    this.allowedToHour = 21,
    this.enabledActivities = const {...ActivityType.values},
    this.difficulty = 1,
    this.soundEnabled = true,
    this.animationsEnabled = true,
  });

  /// Günlük kullanım sınırı; `null` ise sınır yok.
  final int? dailyLimitMinutes;

  /// Kullanıma izin verilen saat aralığı: [allowedFromHour, allowedToHour).
  final int allowedFromHour;
  final int allowedToHour;

  /// Çocuk ana ekranında görünen etkinlikler.
  final Set<ActivityType> enabledActivities;

  /// Oyunların zorluk seviyesi: 1 (kolay) – 3 (zor).
  final int difficulty;

  /// Duyusal hassasiyet ayarları.
  final bool soundEnabled;
  final bool animationsEnabled;

  ChildSettings copyWith({
    int? dailyLimitMinutes,
    bool clearDailyLimit = false,
    int? allowedFromHour,
    int? allowedToHour,
    Set<ActivityType>? enabledActivities,
    int? difficulty,
    bool? soundEnabled,
    bool? animationsEnabled,
  }) {
    return ChildSettings(
      dailyLimitMinutes: clearDailyLimit
          ? null
          : dailyLimitMinutes ?? this.dailyLimitMinutes,
      allowedFromHour: allowedFromHour ?? this.allowedFromHour,
      allowedToHour: allowedToHour ?? this.allowedToHour,
      enabledActivities: enabledActivities ?? this.enabledActivities,
      difficulty: difficulty ?? this.difficulty,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      animationsEnabled: animationsEnabled ?? this.animationsEnabled,
    );
  }

  /// "Değişiklik var mı?" sorusu için; bölümlerin sırası önemsizdir.
  @override
  bool operator ==(Object other) =>
      other is ChildSettings &&
      other.dailyLimitMinutes == dailyLimitMinutes &&
      other.allowedFromHour == allowedFromHour &&
      other.allowedToHour == allowedToHour &&
      setEquals(other.enabledActivities, enabledActivities) &&
      other.difficulty == difficulty &&
      other.soundEnabled == soundEnabled &&
      other.animationsEnabled == animationsEnabled;

  @override
  int get hashCode => Object.hash(
    dailyLimitMinutes,
    allowedFromHour,
    allowedToHour,
    Object.hashAllUnordered(enabledActivities),
    difficulty,
    soundEnabled,
    animationsEnabled,
  );

  Map<String, dynamic> toMap() => {
    'dailyLimitMinutes': dailyLimitMinutes,
    'allowedFromHour': allowedFromHour,
    'allowedToHour': allowedToHour,
    'enabledActivities': [for (final a in enabledActivities) a.name],
    'activitiesVersion': _activitiesVersion,
    'difficulty': difficulty,
    'soundEnabled': soundEnabled,
    'animationsEnabled': animationsEnabled,
  };

  /// Bölüm listesinin biçim sürümü; v2'de Konuşalım, Oyunlar, Videolar ve Telsiz geldi.
  static const _activitiesVersion = 2;

  factory ChildSettings.fromMap(Map<String, dynamic> map) {
    final stored = map.read<List<dynamic>>('enabledActivities');
    final enabled = stored == null
        ? {...ActivityType.values}
        : {
            for (final name in stored.whereType<String>())
              ?ActivityType.tryParse(name),
          };
    // İlk sürümde kaydedilmiş ayarlar yeni bölümleri bilmiyordu: onları açık say.
    if (stored != null && map['activitiesVersion'] == null) {
      enabled.addAll(ActivityType.addedInV2);
    }
    const defaults = ChildSettings();
    return ChildSettings(
      dailyLimitMinutes: map.readInt('dailyLimitMinutes', min: 0, max: 1440),
      allowedFromHour:
          map.readInt('allowedFromHour', min: 0, max: 23) ??
          defaults.allowedFromHour,
      allowedToHour:
          map.readInt('allowedToHour', min: 1, max: 24) ??
          defaults.allowedToHour,
      enabledActivities: enabled,
      difficulty:
          map.readInt('difficulty', min: 1, max: 3) ?? defaults.difficulty,
      soundEnabled: map.read<bool>('soundEnabled') ?? defaults.soundEnabled,
      animationsEnabled:
          map.read<bool>('animationsEnabled') ?? defaults.animationsEnabled,
    );
  }
}
