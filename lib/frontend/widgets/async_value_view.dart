import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/frontend/utils/strings.dart';

/// Bir [AsyncValue] için yükleniyor / hata / veri durumlarını tek yerden çizer.
class AsyncValueView<T> extends StatelessWidget {
  const AsyncValueView({super.key, required this.value, required this.data});

  final AsyncValue<T> value;
  final Widget Function(T data) data;

  @override
  Widget build(BuildContext context) {
    return value.when(
      data: data,
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) {
        debugPrint('Veri alınamadı: $error');
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              context.strings.loadFailed,
              textAlign: TextAlign.center,
            ),
          ),
        );
      },
    );
  }
}
