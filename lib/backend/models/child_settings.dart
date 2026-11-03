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

  Map<String, dynamic> toMap() => {
    'dailyLimitMinutes': dailyLimitMinutes,
    'allowedFromHour': allowedFromHour,
    'allowedToHour': allowedToHour,
    'enabledActivities': [for (final a in enabledActivities) a.name],
    'difficulty': difficulty,
    'soundEnabled': soundEnabled,
    'animationsEnabled': animationsEnabled,
  };

  factory ChildSettings.fromMap(Map<String, dynamic> map) {
    return ChildSettings(
      dailyLimitMinutes: map['dailyLimitMinutes'] as int?,
      allowedFromHour: map['allowedFromHour'] as int? ?? 7,
      allowedToHour: map['allowedToHour'] as int? ?? 21,
      enabledActivities: {
        for (final name in (map['enabledActivities'] as List? ?? const []))
          ?ActivityType.tryParse(name as String),
      },
      difficulty: map['difficulty'] as int? ?? 1,
      soundEnabled: map['soundEnabled'] as bool? ?? true,
      animationsEnabled: map['animationsEnabled'] as bool? ?? true,
    );
  }
}
