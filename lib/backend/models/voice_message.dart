import 'dart:typed_data';

/// Telsiz mesajını kimin gönderdiği.
enum MessageSender { parent, child }

/// Telsizdeki bir bas-konuş ses mesajı.
///
/// Ses, Firestore belgesinde doğrudan saklanır (kısa AAC kaydı, ~50 KB);
/// böylece ücretsiz planda ayrıca dosya depolama gerekmez.
class VoiceMessage {
  const VoiceMessage({
    required this.id,
    required this.childId,
    required this.from,
    required this.audio,
    required this.durationMs,
    required this.createdAt,
    this.heard = false,
  });

  /// Bir mesajın en uzun süresi; kayıt bu sürede kendiliğinden durur.
  static const maxDuration = Duration(seconds: 20);

  final String id;
  final String childId;
  final MessageSender from;
  final Uint8List audio;
  final int durationMs;
  final DateTime createdAt;

  /// Karşı taraf dinledi mi?
  final bool heard;

  Duration get duration => Duration(milliseconds: durationMs);

  VoiceMessage copyWith({bool? heard}) => VoiceMessage(
    id: id,
    childId: childId,
    from: from,
    audio: audio,
    durationMs: durationMs,
    createdAt: createdAt,
    heard: heard ?? this.heard,
  );
}
