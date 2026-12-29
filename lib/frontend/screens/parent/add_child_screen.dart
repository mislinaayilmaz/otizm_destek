import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:otizm_destek/backend/repositories/repository_providers.dart';
import 'package:otizm_destek/backend/state/auth_controller.dart';
import 'package:otizm_destek/backend/state/data_providers.dart';

import 'package:otizm_destek/frontend/widgets/widgets.dart';

import 'widgets/pairing_sheet.dart';

class AddChildScreen extends ConsumerStatefulWidget {
  const AddChildScreen({super.key});

  @override
  ConsumerState<AddChildScreen> createState() => _AddChildScreenState();
}

class _AddChildScreenState extends ConsumerState<AddChildScreen> {
  static const _avatars = ['🦊', '🐻', '🐼', '🐱', '🐶', '🐰', '🦁', '🐢'];
  static const _interestOptions = [
    'Hayvanlar',
    'Trenler',
    'Arabalar',
    'Müzik',
    'Renkler',
    'Sayılar',
    'Uzay',
    'Doğa',
  ];

  final _name = TextEditingController();
  int _age = 5;
  String _avatar = _avatars.first;
  final Set<String> _interests = {};
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final parent = ref.read(authControllerProvider);
    if (parent == null || _name.text.trim().isEmpty) return;

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final child = await ref
          .read(childRepositoryProvider)
          .addChild(
            parentId: parent.id,
            name: _name.text,
            age: _age,
            avatar: _avatar,
            interests: _interests.toList(),
          )
          .timeout(const Duration(seconds: 15));
      if (!mounted) return;
      setState(() => _saving = false);
      ref.read(selectedChildIdProvider.notifier).select(child.id);
      await showPairingSheet(context, child);
      if (mounted) context.pop();
    } on Exception {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = 'Profil kaydedilemedi. İnternet bağlantınızı kontrol edin.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Çocuk Ekle')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Adı'),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 24),
          Text('Yaşı: $_age', style: Theme.of(context).textTheme.titleMedium),
          Slider(
            value: _age.toDouble(),
            min: 2,
            max: 15,
            divisions: 13,
            label: '$_age',
            onChanged: (v) => setState(() => _age = v.round()),
          ),
          const SizedBox(height: 16),
          Text('Profil resmi', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final a in _avatars)
                ChoiceChip(
                  label: Text(a, style: const TextStyle(fontSize: 28)),
                  selected: _avatar == a,
                  onSelected: (_) => setState(() => _avatar = a),
                ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            'İlgi alanları (içerik buna göre kişiselleşir)',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final interest in _interestOptions)
                FilterChip(
                  label: Text(interest),
                  selected: _interests.contains(interest),
                  onSelected: (on) => setState(
                    () => on
                        ? _interests.add(interest)
                        : _interests.remove(interest),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 32),
          PrimaryButton(
            label: 'Kaydet ve eşleştirme kodu al',
            loading: _saving,
            onPressed: _name.text.trim().isEmpty ? null : _save,
          ),
          ErrorText(_error),
        ],
      ),
    );
  }
}
