import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/logic/alert_location.dart';
import 'package:otizm_destek/backend/logic/geo.dart';
import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/repositories/repository_providers.dart';
import 'package:otizm_destek/backend/services/location_service.dart';
import 'package:otizm_destek/backend/services/map_service.dart';
import 'package:otizm_destek/backend/state/data_providers.dart';
import 'package:otizm_destek/backend/utils/id_generator.dart';

import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/utils/strings.dart';
import 'package:otizm_destek/frontend/widgets/widgets.dart';

/// Ev, okul gibi bir yeri haritada seçip kaydetme.
class PlaceEditorScreen extends ConsumerStatefulWidget {
  const PlaceEditorScreen({super.key, required this.childId, this.placeId});

  final String childId;

  /// `null`: yeni yer.
  final String? placeId;

  @override
  ConsumerState<PlaceEditorScreen> createState() => _PlaceEditorScreenState();
}

class _PlaceEditorScreenState extends ConsumerState<PlaceEditorScreen>
    with FormSubmit {
  /// Hiç konum bilinmiyorken harita bütün Türkiye'yi gösterir.
  static const _turkey = [(lat: 36.0, lng: 26.0), (lat: 42.0, lng: 45.0)];

  final _name = TextEditingController();
  final _search = TextEditingController();

  /// Kayıtlı hâli; yeni yer için `null`.
  SavedPlace? _original;
  SavedPlace? _draft;

  List<FoundPlace>? _found;
  bool _searching = false;

  /// Yer listeden veya düğmeyle seçilince harita oraya ortalanır; haritaya
  /// dokununca yerinde kalır.
  int _jump = 0;

  /// Çocuk listesi ebeveyn alanı açıkken hep dinlenir (bkz. ParentWatchers),
  /// bu yüzden burada güncel hâli hemen okunabilir.
  List<SavedPlace> get _places => [
    for (final child in ref.read(myChildrenProvider).value ?? const [])
      if (child.id == widget.childId) ...child.places,
  ];

  GeoPoint? get _childAt {
    final place = lastLocation(
      ref.read(childStatusProvider(widget.childId)).value,
    );
    return place == null ? null : (lat: place.latitude, lng: place.longitude);
  }

  @override
  void initState() {
    super.initState();
    _original = _places
        .where((place) => place.id == widget.placeId)
        .firstOrNull;
    _draft = _original;
    _name.text = _original?.name ?? '';
    if (_original == null) {
      if (_childAt case final at?) _draft = _placeAt(at);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _search.dispose();
    super.dispose();
  }

  SavedPlace _placeAt(GeoPoint at) =>
      _draft?.copyWith(latitude: at.lat, longitude: at.lng) ??
      SavedPlace(
        id: IdGenerator.id('place'),
        name: _name.text.trim(),
        latitude: at.lat,
        longitude: at.lng,
      );

  void _moveTo(GeoPoint at, {bool center = true}) => setState(() {
    _draft = _placeAt(at);
    if (center) _jump++;
  });

  void _change(SavedPlace Function(SavedPlace place) change) =>
      setState(() => _draft = _draft == null ? null : change(_draft!));

  Future<void> _find() async {
    final query = _search.text.trim();
    if (query.isEmpty) return;
    setState(() => _searching = true);
    final found = await ref
        .read(mapServiceProvider)
        .search(query, near: _draft?.center ?? _childAt);
    if (!mounted) return;
    setState(() {
      _searching = false;
      _found = found;
    });
  }

  void _pick(FoundPlace place) {
    if (_name.text.trim().isEmpty) {
      _name.text = place.name.characters
          .take(SavedPlace.maxNameLength)
          .toString();
    }
    _found = null;
    _search.clear();
    _moveTo(place.at);
  }

  Future<void> _useMyLocation() async {
    final location = ref.read(locationServiceProvider);
    if (await location.access() == LocationAccess.notAsked) {
      await location.requestWhenInUse();
    }
    final fix = await location.current();
    if (!mounted) return;
    if (fix == null) return showError(context.strings.routeNoAccess);
    _moveTo((lat: fix.latitude, lng: fix.longitude));
  }

  Future<void> _write(List<SavedPlace> places, {String? message}) async {
    final saved = await save(
      () => ref
          .read(childRepositoryProvider)
          .updatePlaces(widget.childId, places),
    );
    if (!saved || !mounted) return;
    if (message != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
    Navigator.of(context).pop();
  }

  Future<void> _save(SavedPlace place) => _write([
    for (final other in _places)
      if (other.id == place.id) place else other,
    if (_original == null) place,
  ], message: context.strings.placeSaved(place.name));

  Future<void> _delete(SavedPlace place) async {
    final strings = context.strings;
    final ok = await showConfirmDialog(
      context,
      title: strings.placeDeleteAsk(place.name),
      message: strings.placeDeleteDetail,
      confirmLabel: strings.delete,
      destructive: true,
    );
    if (!ok || !mounted) return;
    await _write([
      for (final other in _places)
        if (other.id != place.id) other,
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final text = Theme.of(context).textTheme;
    final original = _original;
    final place = _draft?.copyWith(name: _name.text.trim());
    final canSave = place != null && place.name.isNotEmpty && place != original;

    return Scaffold(
      appBar: AppBar(
        title: Text(original == null ? strings.placeAdd : strings.placeEdit),
        actions: [
          if (original != null)
            IconButton(
              tooltip: strings.placeDelete,
              onPressed: loading ? null : () => _delete(original),
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      // Kaydet hep görünür; yalnızca değişiklik varsa açılır.
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (error != null) ...[
              ErrorText(error),
              const SizedBox(height: AppSpacing.sm),
            ],
            PrimaryButton(
              label: strings.save,
              loading: loading,
              onPressed: canSave ? () => _save(place) : null,
            ),
          ],
        ),
      ),
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: AppSpacing.page,
          children: [
            TextField(
              controller: _name,
              maxLength: SavedPlace.maxNameLength,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: strings.placeName,
                hintText: strings.placeNameHint,
                counterText: '',
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _search,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _find(),
              decoration: InputDecoration(
                labelText: strings.placeSearch,
                suffixIcon: _searching
                    ? const Padding(
                        padding: EdgeInsets.all(AppSpacing.md),
                        child: SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : IconButton(
                        tooltip: strings.placeSearch,
                        onPressed: _find,
                        icon: const Icon(Icons.search_rounded),
                      ),
              ),
            ),
            if (_found case final found?)
              found.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.sm),
                      child: Text(strings.placeNotFound),
                    )
                  : Column(
                      children: [
                        for (final result in found)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.place_outlined),
                            title: Text(result.name),
                            subtitle: Text(result.address),
                            onTap: () => _pick(result),
                          ),
                      ],
                    ),
            const SizedBox(height: AppSpacing.md),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              child: SizedBox(
                height: 280,
                child: AppMap(
                  places: [?place],
                  fit: place == null
                      ? _turkey
                      : Geo.corners(place.center, place.radiusM * 1.3),
                  fitKey: '$_jump/${place?.radiusM}',
                  onTap: (at) => _moveTo(at, center: false),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(strings.placeTapMap, style: text.bodyMedium),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                if (_childAt case final at?)
                  TextButton.icon(
                    onPressed: () => _moveTo(at),
                    icon: const Icon(Icons.child_care_rounded),
                    label: Text(strings.placeChildHere),
                  ),
                TextButton.icon(
                  onPressed: _useMyLocation,
                  icon: const Icon(Icons.my_location_rounded),
                  label: Text(strings.placeMeHere),
                ),
              ],
            ),
            if (place != null) ...[
              const SizedBox(height: AppSpacing.md),
              Text(strings.placeRadius(place.radiusM), style: text.titleMedium),
              Slider(
                min: SavedPlace.minRadiusM.toDouble(),
                max: SavedPlace.maxRadiusM.toDouble(),
                divisions:
                    (SavedPlace.maxRadiusM - SavedPlace.minRadiusM) ~/ 50,
                value: place.radiusM.toDouble(),
                label: strings.placeInfoRadius(place.radiusM),
                onChanged: (radius) =>
                    _change((p) => p.copyWith(radiusM: radius.round())),
              ),
              Text(strings.placeRadiusHint, style: text.bodyMedium),
              const SizedBox(height: AppSpacing.md),
              AppCard(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: Column(
                  children: [
                    SwitchListTile(
                      title: Text(strings.placeNotifyExit),
                      value: place.notifyExit,
                      onChanged: (on) =>
                          _change((p) => p.copyWith(notifyExit: on)),
                    ),
                    SwitchListTile(
                      title: Text(strings.placeNotifyEnter),
                      value: place.notifyEnter,
                      onChanged: (on) =>
                          _change((p) => p.copyWith(notifyEnter: on)),
                    ),
                    SwitchListTile(
                      title: Text(strings.placeLock),
                      subtitle: Text(strings.placeLockDetail),
                      value: place.lockOutside,
                      onChanged: (on) =>
                          _change((p) => p.copyWith(lockOutside: on)),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
