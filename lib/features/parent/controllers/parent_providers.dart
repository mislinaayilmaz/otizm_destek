import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/child_profile.dart';
import '../../../data/repositories/repository_providers.dart';
import '../../auth/controllers/auth_controller.dart';

/// Giriş yapmış ebeveynin çocukları.
final myChildrenProvider = StreamProvider<List<ChildProfile>>((ref) {
  final parent = ref.watch(authControllerProvider);
  if (parent == null) return Stream.value(const []);
  return ref.watch(childRepositoryProvider).watchChildren(parent.id);
});
