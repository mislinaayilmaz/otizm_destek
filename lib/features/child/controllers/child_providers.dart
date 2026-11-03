import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/child_profile.dart';
import '../../../data/repositories/repository_providers.dart';
import '../../pairing/controllers/pairing_controller.dart';

/// Bu cihazın eşleştiği çocuğun profili (ayarlar dahil, canlı).
final currentChildProvider = StreamProvider<ChildProfile?>((ref) {
  final childId = ref.watch(pairedChildIdProvider);
  if (childId == null) return Stream.value(null);
  return ref.watch(childRepositoryProvider).watchChild(childId);
});
