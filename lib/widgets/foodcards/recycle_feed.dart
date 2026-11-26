import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:spoonshare/screens/recycle/my_pickups.dart';
import 'package:spoonshare/screens/recycle/recycle_data.dart';
import 'package:spoonshare/utils/ds.dart';
import 'package:spoonshare/widgets/foodcards/food_tile.dart';
import 'package:spoonshare/widgets/form_kit.dart';

/// Home-page feed of open recycling / item-donation requests near the user.
/// Shows only what is safe to be public: no phone number, first name only.
class RecycleFeed extends StatelessWidget {
  const RecycleFeed({super.key, this.query = '', this.category = 'all'});
  final String query;
  final String category;

  bool _matches(Map<String, dynamic> r) {
    final cats = ((r['categories'] as List?) ?? const []).map((e) => '$e').toList();
    if (category != 'all' && !cats.contains(category)) return false;
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return '${recycleSummary(r)} ${r['notes'] ?? ''} ${r['address'] ?? ''}'.toLowerCase().contains(q);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: recycleRequests().where('status', isEqualTo: RecycleStatus.pending).snapshots(),
      builder: (context, snap) {
        if (snap.hasError) {
          return const _Note(
              icon: Icons.cloud_off_rounded, title: 'Could not load items', body: 'Check your connection and try again.');
        }
        if (!snap.hasData) return const FoodSkeleton();
        return FutureBuilder<Position>(
          future: userPosition(),
          initialData: lastPosition,
          builder: (context, pos) {
            if (pos.data == null) return const FoodSkeleton();
            final me = pos.data!;
            final items = <(QueryDocumentSnapshot<Map<String, dynamic>>, double)>[];
            for (final d in snap.data!.docs) {
              final r = d.data();
              final g = r['location'];
              if (g is! GeoPoint || !_matches(r)) continue;
              final dist = Geolocator.distanceBetween(me.latitude, me.longitude, g.latitude, g.longitude);
              if (dist <= 30000) items.add((d, dist));
            }
            items.sort((a, b) => a.$2.compareTo(b.$2));
            if (items.isEmpty) {
              final filtered = query.isNotEmpty || category != 'all';
              return _Note(
                icon: Icons.recycling_rounded,
                title: filtered ? 'Nothing matches that' : 'No items nearby yet',
                body: filtered
                    ? 'Try another search or category.'
                    : 'When someone requests a pickup near you, it shows up here.',
              );
            }
            return Column(children: items.map((e) => _ItemCard(doc: e.$1, meters: e.$2)).toList());
          },
        );
      },
    );
  }
}

class _ItemCard extends StatelessWidget {
  const _ItemCard({required this.doc, required this.meters});
  final QueryDocumentSnapshot<Map<String, dynamic>> doc;
  final double meters;

  String get _distance => meters < 1000 ? '${meters.round()} m' : '${(meters / 1000).toStringAsFixed(1)} km';

  @override
  Widget build(BuildContext context) {
    final r = doc.data();
    final cats = ((r['categories'] as List?) ?? const []).map((e) => categoryById('$e')).toList();
    final mine = r['userId'] == FirebaseAuth.instance.currentUser?.uid;
    final first = '${r['fullName'] ?? ''}'.trim().split(' ').first;
    return Padding(
      padding: const EdgeInsets.only(bottom: DS.s16),
      child: Container(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(DS.rLg), boxShadow: DS.lift),
        child: Material(
          color: DS.surface,
          borderRadius: BorderRadius.circular(DS.rLg),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => _details(context, r, cats, first),
            child: Padding(
              padding: const EdgeInsets.all(DS.s12),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(DS.rMd),
                  child: SizedBox(
                    width: 84,
                    height: 84,
                    child: isPhotoUrl(r['imageUrl'])
                        ? Image(image: photoProvider('${r['imageUrl']}', cacheWidth: 240), fit: BoxFit.cover)
                        : ColoredBox(
                            color: DS.leafTint,
                            child: Icon(cats.isEmpty ? Icons.recycling_rounded : cats.first.icon,
                                size: 34, color: DS.leaf),
                          ),
                  ),
                ),
                const SizedBox(width: DS.s12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(recycleSummary(r),
                        maxLines: 2, overflow: TextOverflow.ellipsis, style: DS.display(16, w: FontWeight.w700)),
                    const SizedBox(height: 4),
                    _line(Icons.scale_outlined, '${r['weight'] ?? ''}'),
                    _line(Icons.place_outlined, '${r['address'] ?? ''}'),
                    _line(Icons.event_outlined, recycleWhen(r)),
                    const SizedBox(height: DS.s8),
                    Wrap(spacing: DS.s8, runSpacing: 4, children: [
                      _pill(_distance, DS.saffronTint, DS.saffronDeep),
                      if (mine) _pill('Your request', DS.leafTint, DS.leaf),
                    ]),
                  ]),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  void _details(BuildContext context, Map<String, dynamic> r, List<RecycleCategory> cats, String first) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(DS.s20, 0, DS.s20, DS.s24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (isPhotoUrl(r['imageUrl']))
              Padding(
                padding: const EdgeInsets.only(bottom: DS.s16),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(DS.rMd),
                  child: Image(
                      image: photoProvider('${r['imageUrl']}'),
                      height: 200,
                      width: double.infinity,
                      fit: BoxFit.cover),
                ),
              ),
            Text(recycleSummary(r), style: DS.display(22, w: FontWeight.w700)),
            const SizedBox(height: DS.s12),
            Wrap(spacing: DS.s8, runSpacing: DS.s8, children: [
              for (final c in cats) _pill(c.label, DS.leafTint, DS.leaf),
            ]),
            const SizedBox(height: DS.s16),
            _line(Icons.scale_outlined, '${r['weight'] ?? ''}', big: true),
            _line(Icons.place_outlined, '${r['address'] ?? ''}', big: true),
            _line(Icons.event_outlined, recycleWhen(r), big: true),
            if (first.isNotEmpty) _line(Icons.person_outline_rounded, 'Posted by $first', big: true),
            if ('${r['notes'] ?? ''}'.isNotEmpty) ...[
              const SizedBox(height: DS.s12),
              Text('"${r['notes']}"', style: DS.body(14, c: DS.inkSoft)),
            ],
          ]),
        ),
      ),
    );
  }

  Widget _line(IconData i, String t, {bool big = false}) => t.trim().isEmpty
      ? const SizedBox.shrink()
      : Padding(
          padding: EdgeInsets.only(top: big ? 8 : 2),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(i, size: big ? 18 : 14, color: DS.inkSoft),
            const SizedBox(width: 6),
            Expanded(
                child: Text(t,
                    maxLines: big ? 3 : 1,
                    overflow: TextOverflow.ellipsis,
                    style: DS.body(big ? 14 : 12, c: DS.inkSoft))),
          ]),
        );

  Widget _pill(String t, Color bg, Color fg) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(DS.rPill)),
        child: Text(t, style: DS.body(11, w: FontWeight.w800, c: fg, h: 1.1)),
      );
}

class _Note extends StatelessWidget {
  const _Note({required this.icon, required this.title, required this.body});
  final IconData icon;
  final String title, body;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: DS.s32, horizontal: DS.s24),
        decoration:
            BoxDecoration(color: DS.leafTint.withValues(alpha: 0.6), borderRadius: BorderRadius.circular(DS.rLg)),
        child: Column(children: [
          Icon(icon, size: 44, color: DS.leaf),
          const SizedBox(height: DS.s12),
          Text(title, textAlign: TextAlign.center, style: DS.display(18, w: FontWeight.w700)),
          const SizedBox(height: DS.s4),
          Text(body, textAlign: TextAlign.center, style: DS.body(13, c: DS.inkSoft)),
        ]),
      );
}
