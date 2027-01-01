import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/repositories/repository_providers.dart';
import 'package:otizm_destek/backend/state/auth_controller.dart';
import 'package:otizm_destek/backend/state/data_providers.dart';

import 'package:otizm_destek/frontend/screens/parent/widgets/pairing_sheet.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/utils/strings.dart';
import 'package:otizm_destek/frontend/widgets/widgets.dart';

import 'interest_label.dart';
import 'interests_screen.dart';

/// Çocuk profili: yeni çocuk eklenir ya da [childId] düzenlenir.
class ChildFormScreen extends ConsumerWidget {
  const ChildFormScreen({super.key, this.childId});

  final String? childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = childId;
    if (id == null) return const _ChildForm();
    final value = ref.watch(childProvider(id));
    final child = value.value;
    if (child != null) return _ChildForm(child: child);
    return Scaffold(
      appBar: AppBar(title: Text(context.strings.childEdit)),
      body: AsyncValueView(value: value, data: (_) => const SizedBox.shrink()),
    );
  }
}

class _ChildForm extends ConsumerStatefulWidget {
  const _ChildForm({this.child});

  /// Düzenlenen profilin kayıtlı hâli; yeni çocukta `null`.
  final ChildProfile? child;

  @override
  ConsumerState<_ChildForm> createState() => _ChildFormState();
}

class _ChildFormState extends ConsumerState<_ChildForm> with FormSubmit {
  static const _pictures = [
    '🦊', '🐻', '🐼', '🐱', '🐶', '🐰', '🦁', '🐢', //
  ];
  static const _youngest = 2;
  static const _oldest = 18;

  late final _name = TextEditingController(text: widget.child?.name);
  late final _avatar = TextEditingController(
    text: widget.child?.avatar ?? _pictures.first,
  );
  late int _age = widget.child?.age ?? 5;
  late List<String> _interests = widget.child?.interests ?? const [];

  @override
  void dispose() {
    _name.dispose();
    _avatar.dispose();
    super.dispose();
  }

  void _refresh() => setState(() {});

  bool get _changed {
    final child = widget.child;
    final name = _name.text.trim();
    if (child == null) return name.isNotEmpty || _interests.isNotEmpty;
    return name != child.name ||
        _avatar.text != child.avatar ||
        _age != child.age ||
        !setEquals(_interests.toSet(), child.interests.toSet());
  }

  Future<void> _add() async {
    final parent = ref.read(authControllerProvider);
    if (parent == null) return;
    final children = ref.read(childRepositoryProvider);
    ChildProfile? added;
    await save(() async {
      added = await children.addChild(
        parentId: parent.id,
        name: _name.text,
        age: _age,
        avatar: _avatar.text,
        interests: _interests,
      );
    });
    final child = added;
    if (child == null || !mounted) return;
    ref.read(selectedChildIdProvider.notifier).select(child.id);
    await showPairingSheet(context, child);
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _update(ChildProfile child) async {
    final children = ref.read(childRepositoryProvider);
    final saved = await save(
      () => children.updateProfile(
        child.id,
        name: _name.text,
        age: _age,
        avatar: _avatar.text,
        interests: _interests,
      ),
    );
    if (!saved || !mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(context.strings.childSaved)));
    Navigator.of(context).pop();
  }

  Future<void> _pickInterests() => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => InterestsScreen(
        initial: _interests,
        onChanged: (interests) => setState(() => _interests = interests),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final text = Theme.of(context).textTheme;
    final child = widget.child;
    final canSave = _name.text.trim().isNotEmpty && _changed;

    return UnsavedGuard(
      changed: _changed && !loading,
      child: Scaffold(
        appBar: AppBar(
          title: Text(child == null ? strings.childAdd : strings.childEdit),
        ),
        bottomNavigationBar: SaveBar(
          label: child == null ? strings.childSaveAndPair : null,
          loading: loading,
          error: error,
          onSave: !canSave
              ? null
              : child == null
              ? _add
              : () => _update(child),
        ),
        body: ListView(
          padding: AppSpacing.page,
          children: [
            TextField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              inputFormatters: Typing.name,
              decoration: InputDecoration(labelText: strings.childName),
              onChanged: (_) => _refresh(),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(strings.childAge(_age), style: text.titleMedium),
            Slider(
              value: _age.clamp(_youngest, _oldest).toDouble(),
              min: _youngest.toDouble(),
              max: _oldest.toDouble(),
              divisions: _oldest - _youngest,
              label: '$_age',
              onChanged: (age) => setState(() => _age = age.round()),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(strings.childPicture, style: text.titleMedium),
            const SizedBox(height: AppSpacing.md),
            EmojiField(
              controller: _avatar,
              suggestions: _pictures,
              hint: strings.emojiHint,
              onChanged: _refresh,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(strings.interests, style: text.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            Text(strings.interestsHint, style: text.bodyMedium),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                for (final name in _interests) Chip(label: InterestLabel(name)),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton.icon(
              onPressed: _pickInterests,
              icon: const Icon(Icons.search_rounded),
              label: Text(strings.interestsPick),
            ),
          ],
        ),
      ),
    );
  }
}
