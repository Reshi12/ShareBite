import 'package:spoonshare/widgets/form_kit.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:geolocator/geolocator.dart';
import 'package:spoonshare/l10n/app_localization.dart';
import 'package:spoonshare/utils/ds.dart';

/// Posts the user hearted, persisted on-device.
class SavedStore {
  static final ValueNotifier<Set<String>> ids = ValueNotifier<Set<String>>({});
  static const _k = 'saved_food_ids';

  static String idOf(Map<String, dynamic> d) {
    final t = d['timestamp'];
    return '${d['venue']}|${t is Timestamp ? t.seconds : ''}';
  }

  static Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    ids.value = (p.getStringList(_k) ?? const <String>[]).toSet();
  }

  static Future<void> toggle(Map<String, dynamic> d) async {
    final id = idOf(d);
    final next = {...ids.value};
    next.contains(id) ? next.remove(id) : next.add(id);
    ids.value = next;
    final p = await SharedPreferences.getInstance();
    await p.setStringList(_k, next.toList());
  }
}

/// Search + chip filter shared by the three food lists.
bool matchesFood(Map<String, dynamic> d, String query, String chip) {
  if (d['closed'] == true) return false; // host closed this post
  final type = '${d['foodType'] ?? ''}'.toLowerCase();
  if (chip == 'Saved') {
    if (!SavedStore.ids.value.contains(SavedStore.idOf(d))) return false;
  } else if (chip != 'All') {
    final c = chip.toLowerCase();
    // "Veg" must not match "Non-Veg".
    final ok = c == 'veg' ? type.contains('veg') && !type.contains('non') : type.contains(c);
    if (!ok) return false;
  }
  if (query.trim().isEmpty) return true;
  final q = query.trim().toLowerCase();
  return '${d['venue'] ?? ''} ${d['foodType'] ?? ''} ${d['fullName'] ?? ''} ${d['address'] ?? ''}'
      .toLowerCase()
      .contains(q);
}

String _dist(double? m) {
  if (m == null) return '';
  return m < 1000 ? '${m.round()} m' : '${(m / 1000).toStringAsFixed(1)} km';
}

class FoodTile extends StatefulWidget {
  const FoodTile({
    super.key,
    required this.data,
    required this.uploadTime,
    required this.verified,
    required this.distanceM,
    required this.onTap,
    required this.onShare,
    this.past = false,
  });

  final Map<String, dynamic> data;
  final String uploadTime;
  final bool verified;
  final double? distanceM;
  final VoidCallback onTap;
  final VoidCallback onShare;
  final bool past;

  @override
  State<FoodTile> createState() => _FoodTileState();
}

class _FoodTileState extends State<FoodTile> {
  @override
  Widget build(BuildContext context) {
    final d = widget.data;
    final venue = '${d['venue'] ?? 'Free food'}';
    final type = '${d['foodType'] ?? 'Meal'}';
    final by = '${d['fullName'] ?? 'A neighbour'}';
    final isVeg = type.toLowerCase().contains('veg') && !type.toLowerCase().contains('non');

    return Padding(
      padding: const EdgeInsets.only(bottom: DS.s20),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(DS.rLg),
          boxShadow: DS.lift, // shadow lives outside the white surface
        ),
        child: Material(
          color: DS.surface,
          clipBehavior: Clip.antiAlias,
          borderRadius: BorderRadius.circular(DS.rLg),
          child: InkWell(
            onTap: widget.onTap,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image carries the card, like a Zomato listing.
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(DS.rLg)),
                  child: SizedBox(
                    height: 176,
                    width: double.infinity,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        ColorFiltered(
                          colorFilter: widget.past
                              ? const ColorFilter.matrix(<double>[
                                  0.33, 0.33, 0.33, 0, 0, //
                                  0.33, 0.33, 0.33, 0, 0,
                                  0.33, 0.33, 0.33, 0, 0,
                                  0, 0, 0, 1, 0,
                                ])
                              : const ColorFilter.mode(Colors.transparent, BlendMode.dst),
                          child: Image(
                            image: photoProvider('${d['imageUrl'] ?? ''}', cacheWidth: 900),
                            fit: BoxFit.cover,
                            gaplessPlayback: true,
                            errorBuilder: (_, __, ___) => const ColoredBox(
                              color: DS.saffronTint,
                              child: Icon(Icons.restaurant_rounded, size: 40, color: DS.saffronDeep),
                            ),
                            loadingBuilder: (c, child, p) => p == null
                                ? child
                                : const ColoredBox(color: DS.saffronTint),
                          ),
                        ),
                        // Scrim so badges stay legible on any photo.
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Color(0x66000000), Color(0x00000000), Color(0x00000000), Color(0x73000000)],
                              stops: [0, 0.35, 0.6, 1],
                            ),
                          ),
                        ),
                        Positioned(
                          top: DS.s12,
                          left: DS.s12,
                          child: widget.past
                              ? _pill(AppLocalization.of(context)!.tr('ended', 'Ended'),
                                  DS.ink.withValues(alpha: 0.78), Colors.white, Icons.history_rounded)
                              : (widget.verified
                                  ? _pill(AppLocalization.of(context)!.tr('ngoVerified', 'NGO verified'), DS.leaf,
                                      Colors.white, Icons.verified_rounded)
                                  : const SizedBox.shrink()),
                        ),
                        Positioned(
                          top: DS.s8,
                          right: DS.s8,
                          child: Row(children: [
                            ValueListenableBuilder<Set<String>>(
                              valueListenable: SavedStore.ids,
                              builder: (_, saved, __) {
                                final liked = saved.contains(SavedStore.idOf(d));
                                return _roundBtn(
                                  liked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                                  liked ? DS.chili : DS.ink,
                                  () => SavedStore.toggle(d),
                                  liked ? 'Remove from saved' : 'Save',
                                );
                              },
                            ),
                            const SizedBox(width: DS.s8),
                            _roundBtn(Icons.ios_share_rounded, DS.ink, widget.onShare, 'Share'),
                          ]),
                        ),
                        if (widget.distanceM != null)
                          Positioned(
                            left: DS.s12,
                            bottom: DS.s12,
                            child: _pill(_dist(widget.distanceM), Colors.white, DS.ink, Icons.near_me_rounded,
                                iconColor: DS.saffronDeep),
                          ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(DS.s16, DS.s12, DS.s16, DS.s16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(venue,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: DS.display(20, w: FontWeight.w700)),
                          ),
                          const SizedBox(width: DS.s8),
                          _vegMark(isVeg),
                        ],
                      ),
                      const SizedBox(height: DS.s4),
                      Text('$type  •  by $by',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: DS.body(13, c: DS.inkSoft)),
                      const SizedBox(height: DS.s12),
                      Row(children: [
                        const Icon(Icons.schedule_rounded, size: 16, color: DS.inkSoft),
                        const SizedBox(width: 6),
                        Text('Posted ${widget.uploadTime}', style: DS.body(12, w: FontWeight.w600, c: DS.inkSoft)),
                        const Spacer(),
                        Text(widget.past ? 'View details' : 'Free pickup',
                            style: DS.body(13, w: FontWeight.w700, c: widget.past ? DS.inkSoft : DS.saffronDeep)),
                        const SizedBox(width: 2),
                        Icon(Icons.chevron_right_rounded, size: 18, color: widget.past ? DS.inkSoft : DS.saffronDeep),
                      ]),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _pill(String text, Color bg, Color fg, IconData icon, {Color? iconColor}) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(DS.rPill)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 14, color: iconColor ?? fg),
          const SizedBox(width: 4),
          Text(text, style: DS.body(12, w: FontWeight.w700, c: fg, h: 1.1)),
        ]),
      );

  Widget _roundBtn(IconData icon, Color color, VoidCallback onTap, String label) => Semantics(
        button: true,
        label: label,
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            width: 40, // 40dp visual, plus 4dp slop via the row spacing
            height: 40,
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.92), shape: BoxShape.circle),
            child: Icon(icon, size: 20, color: color),
          ),
        ),
      );

  // Indian food-label convention: green/red square mark.
  Widget _vegMark(bool veg) => Container(
        margin: const EdgeInsets.only(top: 3),
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          border: Border.all(color: veg ? DS.leaf : DS.chili, width: 1.5),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Icon(Icons.circle, size: 8, color: veg ? DS.leaf : DS.chili),
      );
}

class FoodEmpty extends StatelessWidget {
  const FoodEmpty({super.key, this.filtered = false});
  final bool filtered;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalization.of(context)!;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: DS.s32, horizontal: DS.s24),
      decoration: BoxDecoration(
        color: DS.saffronTint.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(DS.rLg),
      ),
      child: Column(children: [
        const Icon(Icons.ramen_dining_rounded, size: 44, color: DS.saffronDeep),
        const SizedBox(height: DS.s12),
        Text(
            filtered
                ? l.tr('nothingMatches', 'Nothing matches that')
                : l.tr('noFoodNearby', 'No free food nearby yet'),
            style: DS.display(18, w: FontWeight.w700)),
        const SizedBox(height: DS.s4),
        Text(
          filtered
              ? l.tr('nothingMatchesSub', 'Try a different search or clear the filter.')
              : l.tr('noFoodNearbySub', 'Be the first to share a meal in your area. Tap Donate below.'),
          textAlign: TextAlign.center,
          style: DS.body(13, c: DS.inkSoft),
        ),
      ]),
    );
  }
}

class FoodSkeleton extends StatelessWidget {
  const FoodSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Column(
        children: List.generate(
          2,
          (_) => Container(
            height: 250,
            margin: const EdgeInsets.only(bottom: DS.s20),
            decoration: BoxDecoration(
              color: DS.line.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(DS.rLg),
            ),
          ),
        ),
      );
}

/// Live location, or Bengaluru when permission/GPS is unavailable.
/// Last known position, kept for the whole session so lists can paint instantly.
Position? lastPosition;

/// Pickup area the user chose by hand on the home screen. Overrides GPS until cleared.
Position? manualPosition;
String? manualLabel;

Position _pos(double lat, double lng) => Position(
      latitude: lat,
      longitude: lng,
      timestamp: DateTime.now(),
      accuracy: 0,
      altitude: 0,
      altitudeAccuracy: 0,
      heading: 0,
      headingAccuracy: 0,
      speed: 0,
      speedAccuracy: 0,
    );

Future<void> loadManualLocation() async {
  final p = await SharedPreferences.getInstance();
  final lat = p.getDouble('manual_lat'), lng = p.getDouble('manual_lng');
  if (lat == null || lng == null) return;
  manualPosition = _pos(lat, lng);
  manualLabel = p.getString('manual_label');
  lastPosition = manualPosition;
}

/// Pass null to go back to the device's live location.
Future<void> setManualLocation(double? lat, double? lng, String? label) async {
  final p = await SharedPreferences.getInstance();
  if (lat == null || lng == null) {
    manualPosition = null;
    manualLabel = null;
    await p.remove('manual_lat');
    await p.remove('manual_lng');
    await p.remove('manual_label');
    return;
  }
  manualPosition = _pos(lat, lng);
  manualLabel = label;
  lastPosition = manualPosition;
  await p.setDouble('manual_lat', lat);
  await p.setDouble('manual_lng', lng);
  await p.setString('manual_label', label ?? '');
}
DateTime _lastFix = DateTime.fromMillisecondsSinceEpoch(0);
Future<Position>? _inflight;

/// Live location, else Bengaluru. Reuses a fix younger than 2 minutes and
/// shares one in-flight request, so rebuilds never re-wait on the GPS.
Future<Position> userPosition({bool live = false}) {
  if (!live && manualPosition != null) return Future.value(manualPosition);
  if (live) return _fetchPosition();
  if (lastPosition != null && DateTime.now().difference(_lastFix) < const Duration(minutes: 2)) {
    return Future.value(lastPosition);
  }
  return _inflight ??= _fetchPosition().whenComplete(() => _inflight = null);
}

Future<Position> _fetchPosition() async {
  Position p;
  try {
    p = await Geolocator.getCurrentPosition().timeout(const Duration(seconds: 8));
  } catch (_) {
    p = lastPosition ??
        Position(
          latitude: 12.9716,
          longitude: 77.5946,
          timestamp: DateTime.now(),
          accuracy: 0,
          altitude: 0,
          altitudeAccuracy: 0,
          heading: 0,
          headingAccuracy: 0,
          speed: 0,
          speedAccuracy: 0,
        );
  }
  lastPosition = p;
  _lastFix = DateTime.now();
  return p;
}
