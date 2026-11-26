import 'package:spoonshare/widgets/form_kit.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:spoonshare/utils/ds.dart';
import 'package:spoonshare/widgets/app_field.dart';
import 'package:spoonshare/widgets/request_section.dart';

class FoodDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> data;
  const FoodDetailsScreen({required this.data, Key? key}) : super(key: key);

  /// Prefer exact coordinates; fall back to the typed address.
  Future<void> _directions() {
    final loc = data['location'];
    final dest = loc is GeoPoint
        ? '${loc.latitude},${loc.longitude}'
        : Uri.encodeComponent('${data['address'] ?? data['venue'] ?? ''}');
    return openUrl('https://www.google.com/maps/dir/?api=1&destination=$dest');
  }

  String _date(Object? v) {
    try {
      return DateFormat('d MMM yyyy').format(DateFormat('yyyy-MM-dd').parse('$v'));
    } catch (_) {
      return '$v';
    }
  }

  @override
  Widget build(BuildContext context) {
    final type = '${data['foodType'] ?? 'Meal'}';
    final veg = type.toLowerCase().contains('veg') && !type.toLowerCase().contains('non');
    final daily = data['dailyActive'] ?? false;
    final verified = data['verified'] ?? false;
    final when = daily
        ? 'Every day  •  ${data['time'] ?? ''} – ${data['toTime'] ?? ''}'
        : '${_date(data['date'])}, ${data['time'] ?? ''}\nto ${_date(data['toDate'])}, ${data['toTime'] ?? ''}';

    return Scaffold(
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 300,
                pinned: true,
                backgroundColor: DS.paper,
                leading: Padding(
                  padding: const EdgeInsets.all(DS.s8),
                  child: CircleAvatar(
                    backgroundColor: Colors.white,
                    child: IconButton(
                      tooltip: 'Back',
                      icon: const Icon(Icons.arrow_back_rounded, color: DS.ink),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  background: Image(
                    image: photoProvider('${data['imageUrl'] ?? ''}'),
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const ColoredBox(
                      color: DS.saffronTint,
                      child: Icon(Icons.restaurant_rounded, size: 64, color: DS.saffronDeep),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Container(
                  transform: Matrix4.translationValues(0, -24, 0),
                  decoration: const BoxDecoration(
                    color: DS.paper,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(DS.rLg + 8)),
                  ),
                  padding: const EdgeInsets.fromLTRB(DS.s20, DS.s32 + DS.s8, DS.s20, 120),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${data['venue'] ?? ''}', style: DS.display(28)),
                      const SizedBox(height: DS.s12),
                      Wrap(spacing: DS.s8, runSpacing: DS.s8, children: [
                        _tag(type, veg ? DS.leafTint : DS.chili.withValues(alpha: 0.1), veg ? DS.leaf : DS.chili,
                            Icons.circle),
                        if (verified) _tag('NGO verified', DS.leafTint, DS.leaf, Icons.verified_rounded),
                        _tag(daily ? 'Daily' : 'One-time', DS.saffronTint, DS.saffronDeep,
                            daily ? Icons.event_repeat_rounded : Icons.event_rounded),
                      ]),
                      const SizedBox(height: DS.s24),
                      _info(Icons.person_outline_rounded, 'Hosted by', '${data['fullName'] ?? '—'}'),
                      _info(Icons.groups_2_outlined, 'Community', '${data['community'] ?? '—'}'),
                      _info(Icons.schedule_rounded, 'Available', when),
                      _info(Icons.place_outlined, 'Address', '${data['address'] ?? '—'}', last: true),
                      const SizedBox(height: DS.s24),
                      RequestSection(data: data),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(DS.s20, DS.s12, DS.s20, DS.s12 + MediaQuery.of(context).padding.bottom),
              decoration: const BoxDecoration(color: DS.surface, border: Border(top: BorderSide(color: DS.line))),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _directions,
                  icon: const Icon(Icons.directions_rounded),
                  label: const Text('Get directions'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tag(String text, Color bg, Color fg, IconData icon) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(DS.rPill)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: icon == Icons.circle ? 9 : 15, color: fg),
          const SizedBox(width: 6),
          Text(text, style: DS.body(12, w: FontWeight.w800, c: fg, h: 1.1)),
        ]),
      );

  Widget _info(IconData icon, String label, String value, {bool last = false}) => Padding(
        padding: EdgeInsets.only(bottom: last ? 0 : DS.s20),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: DS.saffronTint, borderRadius: BorderRadius.circular(DS.rSm)),
            child: Icon(icon, color: DS.saffronDeep),
          ),
          const SizedBox(width: DS.s16),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label, style: DS.body(12, w: FontWeight.w600, c: DS.inkSoft)),
              const SizedBox(height: 2),
              Text(value, style: DS.body(15, w: FontWeight.w700)),
            ]),
          ),
        ]),
      );
}
