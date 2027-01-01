import 'package:flutter/material.dart';

import 'package:otizm_destek/backend/content/interests.dart';

import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/utils/strings.dart';
import 'package:otizm_destek/frontend/widgets/widgets.dart';

import 'interest_label.dart';

/// Kaydırarak veya arayarak ilgi alanı seçme. Listede olmayan yazılıp
/// eklenir. Her seçim [onChanged] ile forma hemen işlenir.
class InterestsScreen extends StatefulWidget {
  const InterestsScreen({
    super.key,
    required this.initial,
    required this.onChanged,
  });

  final List<String> initial;
  final ValueChanged<List<String>> onChanged;

  @override
  State<InterestsScreen> createState() => _InterestsScreenState();
}

class _InterestsScreenState extends State<InterestsScreen> {
  final _search = TextEditingController();
  late List<String> _chosen = [...widget.initial];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool get _full => _chosen.length >= Interests.maxCount;

  void _toggle(String name) {
    final chosen = _chosen.contains(name);
    if (!chosen && _full) return;
    setState(
      () => _chosen = [
        for (final other in _chosen)
          if (other != name) other,
        if (!chosen) name,
      ],
    );
    widget.onChanged(_chosen);
  }

  void _addOwn(String name) {
    _search.clear();
    if (!_chosen.contains(name)) _toggle(name);
  }

  Widget _chips(Iterable<String> names) => Wrap(
    spacing: AppSpacing.sm,
    children: [
      for (final name in names)
        FilterChip(
          label: InterestLabel(name),
          showCheckmark: false,
          selectedColor: AppColors.primarySoft,
          selected: _chosen.contains(name),
          onSelected: _full && !_chosen.contains(name)
              ? null
              : (_) => _toggle(name),
        ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final language = Localizations.localeOf(context).languageCode;
    return Scaffold(
      appBar: AppBar(title: Text(strings.interests)),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(AppSpacing.md),
        child: PrimaryButton(
          label: strings.interestsDone(_chosen.length),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.sm,
            ),
            child: TextField(
              controller: _search,
              textInputAction: TextInputAction.search,
              textCapitalization: TextCapitalization.sentences,
              inputFormatters: Typing.title(max: Interests.maxLength),
              decoration: InputDecoration(
                labelText: strings.interestsSearch,
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: ListenableBuilder(
                  listenable: _search,
                  builder: (_, _) => _search.text.isEmpty
                      ? const SizedBox.shrink()
                      : IconButton(
                          tooltip: strings.clearSearch,
                          onPressed: () => setState(_search.clear),
                          icon: const Icon(Icons.close_rounded),
                        ),
                ),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          Expanded(
            child: ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              children: [
                if (_full)
                  Text(
                    strings.interestsFull(Interests.maxCount),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                if (_search.text.trim().isEmpty) ...[
                  // Ailenin kendi yazdıkları listede yoktur; burada durur.
                  if (_chosen.any((name) => Interests.byName(name) == null))
                    _chips(
                      _chosen.where((name) => Interests.byName(name) == null),
                    ),
                  for (final group in Interests.groups) ...[
                    SectionHeader(group.label(language)),
                    _chips([for (final i in group.interests) i.tr]),
                  ],
                ] else
                  ..._results(context, _search.text.trim()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _results(BuildContext context, String query) {
    final strings = context.strings;
    final found = Interests.search(query);
    return [
      if (found.isEmpty)
        Text(
          strings.interestsNotFound,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      _chips([for (final interest in found) interest.tr]),
      if (!Interests.contains(query) && !_full) ...[
        const SizedBox(height: AppSpacing.sm),
        OutlinedButton.icon(
          onPressed: () => setState(() => _addOwn(query)),
          icon: const Icon(Icons.add_rounded),
          label: Text(strings.interestsAddOwn(query)),
        ),
      ],
    ];
  }
}
