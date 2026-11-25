import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:spoonshare/utils/bengaluru.dart';
import 'package:spoonshare/utils/ds.dart';
import 'package:spoonshare/widgets/app_field.dart';
import 'package:spoonshare/widgets/foodcards/food_tile.dart';
import 'package:spoonshare/widgets/form_kit.dart';

class PickedPlace {
  const PickedPlace(this.address, this.lat, this.lng);
  final String address;
  final double lat, lng;
}

String _label(Placemark p) {
  final parts = <String>[];
  for (final s in [p.name, p.street, p.subLocality, p.locality]) {
    // Drop Google plus-codes ("XJ62+73M") and rambling free-text names.
    final v = (s ?? '').replaceAll(RegExp(r'^[A-Z0-9]{4,}\+[A-Z0-9]{2,}\s*'), '').trim();
    if (v.isEmpty || v.length > 40 || RegExp(r'^[\d\s/]+$').hasMatch(v) || parts.contains(v)) continue;
    parts.add(v);
  }
  return parts.take(3).join(', ');
}

Future<PickedPlace?> reverseGeocode(double lat, double lng) async {
  try {
    final m = await placemarkFromCoordinates(lat, lng);
    final text = m.isEmpty ? '' : _label(m.first);
    final named = text.toLowerCase().contains('bengaluru') || text.toLowerCase().contains('bangalore');
    return PickedPlace(text.isEmpty ? 'Pinned location, Bengaluru' : (named ? text : '$text, Bengaluru'), lat, lng);
  } catch (_) {
    return PickedPlace('Pinned location, Bengaluru', lat, lng);
  }
}

/// Address input that always resolves to coordinates inside Bengaluru.
/// Three ways in: type and pick a suggestion, use current location, or drop a pin.
class AddressPicker extends StatefulWidget {
  const AddressPicker({super.key, required this.label, required this.onPicked, this.controller});
  final String label;
  final ValueChanged<PickedPlace?> onPicked;
  final TextEditingController? controller;

  @override
  State<AddressPicker> createState() => _AddressPickerState();
}

class _AddressPickerState extends State<AddressPicker> {
  late final TextEditingController _c = widget.controller ?? TextEditingController();
  Timer? _debounce;
  PickedPlace? _picked;
  List<PickedPlace> _options = [];
  bool _searching = false;
  bool _locating = false;
  String? _error;

  @override
  void dispose() {
    _debounce?.cancel();
    if (widget.controller == null) _c.dispose();
    super.dispose();
  }

  void _set(PickedPlace p) {
    _debounce?.cancel();
    setState(() {
      _picked = p;
      _options = [];
      _error = null;
      _c.text = p.address;
    });
    widget.onPicked(p);
  }

  void _typed(String v) {
    if (_picked != null) {
      _picked = null;
      widget.onPicked(null);
    }
    _debounce?.cancel();
    if (v.trim().length < 3) {
      setState(() => _options = []);
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 550), () => _search(v.trim()));
  }

  Future<void> _search(String q) async {
    setState(() {
      _searching = true;
      _error = null;
    });
    final found = <PickedPlace>[];
    try {
      final locs = await locationFromAddress('$q, Bengaluru, Karnataka, India');
      for (final l in locs.take(4)) {
        if (!inBengaluru(l.latitude, l.longitude)) continue;
        final p = await reverseGeocode(l.latitude, l.longitude);
        if (p != null && !found.any((f) => f.address == p.address)) found.add(p);
      }
    } catch (_) {
      // Geocoder found nothing, handled below.
    }
    if (!mounted || _c.text.trim() != q) return;
    setState(() {
      _searching = false;
      _options = found;
      if (found.isEmpty) _error = 'No match in Bengaluru. Try a landmark, or use the map.';
    });
  }

  Future<void> _useMyLocation() async {
    setState(() {
      _locating = true;
      _error = null;
    });
    final pos = await userPosition();
    if (!mounted) return;
    if (!inBengaluru(pos.latitude, pos.longitude)) {
      setState(() {
        _locating = false;
        _error = outsideBengaluruMessage;
      });
      return;
    }
    final p = await reverseGeocode(pos.latitude, pos.longitude);
    if (!mounted) return;
    setState(() => _locating = false);
    if (p != null) _set(p);
  }

  Future<void> _pickOnMap() async {
    final r = await Navigator.push<PickedPlace>(
      context,
      MaterialPageRoute(builder: (_) => MapPickScreen(start: _picked == null ? null : LatLng(_picked!.lat, _picked!.lng))),
    );
    if (r != null && mounted) _set(r);
  }

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      AppField(
        label: widget.label,
        required: true,
        controller: _c,
        icon: Icons.place_outlined,
        hint: 'Search area or landmark in Bengaluru',
        onChanged: _typed,
        errorText: _error,
        suffix: _searching
            ? const Padding(
                padding: EdgeInsets.all(14),
                child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2.5)),
              )
            : (_picked != null ? const Icon(Icons.check_circle_rounded, color: DS.leaf, size: 20) : null),
      ),
      if (_options.isNotEmpty)
        SuggestionList(items: _options.map((e) => e.address).toList(), onTap: (i) => _set(_options[i])),
      const SizedBox(height: DS.s12),
      Row(children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _locating ? null : _useMyLocation,
            icon: _locating
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.my_location_rounded, size: 18),
            label: const Text('My location'),
            style: OutlinedButton.styleFrom(minimumSize: const Size(0, 46), textStyle: DS.body(13, w: FontWeight.w800)),
          ),
        ),
        const SizedBox(width: DS.s12),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _pickOnMap,
            icon: const Icon(Icons.map_outlined, size: 18),
            label: const Text('Pick on map'),
            style: OutlinedButton.styleFrom(minimumSize: const Size(0, 46), textStyle: DS.body(13, w: FontWeight.w800)),
          ),
        ),
      ]),
    ]);
  }
}

/// Full-screen pin drop, locked to Bengaluru.
class MapPickScreen extends StatefulWidget {
  const MapPickScreen({super.key, this.start});
  final LatLng? start;

  @override
  State<MapPickScreen> createState() => _MapPickScreenState();
}

class _MapPickScreenState extends State<MapPickScreen> {
  GoogleMapController? _map;
  late LatLng _target = widget.start ?? bengaluruCenter;
  PickedPlace? _place;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _resolve();
    if (widget.start == null) _toMe();
  }

  Future<void> _toMe() async {
    final p = await userPosition();
    if (!mounted || !inBengaluru(p.latitude, p.longitude)) return;
    _map?.animateCamera(CameraUpdate.newLatLngZoom(LatLng(p.latitude, p.longitude), 16));
  }

  Future<void> _resolve() async {
    setState(() => _loading = true);
    final p = await reverseGeocode(_target.latitude, _target.longitude);
    if (mounted) {
      setState(() {
        _place = p;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pick location'), leading: const BackButton()),
      body: Stack(children: [
        GoogleMap(
          initialCameraPosition: CameraPosition(target: _target, zoom: 15),
          cameraTargetBounds: CameraTargetBounds(bengaluruBounds),
          minMaxZoomPreference: const MinMaxZoomPreference(10, 19),
          onMapCreated: (c) => _map = c,
          onCameraMove: (p) => _target = p.target,
          onCameraIdle: _resolve,
          myLocationButtonEnabled: false,
          zoomControlsEnabled: false,
          mapToolbarEnabled: false,
        ),
        const IgnorePointer(
          child: Center(
            child: Padding(
              padding: EdgeInsets.only(bottom: 44), // pin tip sits on the exact centre
              child: Icon(Icons.location_on_rounded, size: 48, color: DS.saffronDeep),
            ),
          ),
        ),
        Positioned(
          right: DS.s16,
          bottom: 190,
          child: Material(
            color: DS.surface,
            elevation: 3,
            shape: const CircleBorder(),
            child: IconButton(
              tooltip: 'Centre on my location',
              icon: const Icon(Icons.my_location_rounded, color: DS.saffronDeep),
              onPressed: _toMe,
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            padding: EdgeInsets.fromLTRB(DS.s20, DS.s16, DS.s20, DS.s16 + MediaQuery.of(context).padding.bottom),
            decoration: const BoxDecoration(
              color: DS.surface,
              borderRadius: BorderRadius.vertical(top: Radius.circular(DS.rLg)),
            ),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Selected location', style: DS.body(12, w: FontWeight.w600, c: DS.inkSoft)),
              const SizedBox(height: 4),
              Text(_loading ? 'Finding address…' : (_place?.address ?? 'Pinned location'),
                  maxLines: 2, overflow: TextOverflow.ellipsis, style: DS.body(15, w: FontWeight.w700)),
              const SizedBox(height: DS.s16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: (_loading || _place == null) ? null : () => Navigator.pop(context, _place),
                  child: const Text('Confirm location'),
                ),
              ),
            ]),
          ),
        ),
      ]),
    );
  }
}
