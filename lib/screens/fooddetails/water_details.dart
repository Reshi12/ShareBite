import 'package:spoonshare/widgets/form_kit.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:spoonshare/utils/ds.dart';
import 'package:spoonshare/widgets/app_field.dart';

class WaterDetailsScreen extends StatelessWidget {
  final QueryDocumentSnapshot waterDoc;

  const WaterDetailsScreen({required this.waterDoc, Key? key}) : super(key: key);

  Map<String, dynamic> get _d => waterDoc.data() as Map<String, dynamic>;

  Future<void> _directions() {
    final loc = _d['location'];
    final dest = loc is GeoPoint
        ? '${loc.latitude},${loc.longitude}'
        : Uri.encodeComponent('${_d['address'] ?? _d['venue'] ?? ''}');
    return openUrl('https://www.google.com/maps/dir/?api=1&destination=$dest');
  }

  @override
  Widget build(BuildContext context) {
    const blue = Color(0xFF2B8CD6);
    return Scaffold(
      body: Stack(
        children: [
          CustomScrollView(slivers: [
            SliverAppBar(
              expandedHeight: 280,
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
                  image: photoProvider('${_d['imageUrl'] ?? ''}'),
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const ColoredBox(
                    color: Color(0xFFE0F0FB),
                    child: Icon(Icons.water_drop_rounded, size: 64, color: blue),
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
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${_d['venue'] ?? ''}', style: DS.display(28)),
                  const SizedBox(height: DS.s12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(color: const Color(0xFFE0F0FB), borderRadius: BorderRadius.circular(DS.rPill)),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.water_drop_rounded, size: 15, color: blue),
                      const SizedBox(width: 6),
                      Text('Free drinking water', style: DS.body(12, w: FontWeight.w800, c: blue, h: 1.1)),
                    ]),
                  ),
                  const SizedBox(height: DS.s24),
                  _info(Icons.person_outline_rounded, 'Shared by', '${_d['fullName'] ?? '—'}', blue),
                  _info(Icons.place_outlined, 'Address', '${_d['address'] ?? '—'}', blue, last: true),
                ]),
              ),
            ),
          ]),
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

  Widget _info(IconData icon, String label, String value, Color c, {bool last = false}) => Padding(
        padding: EdgeInsets.only(bottom: last ? 0 : DS.s20),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: const Color(0xFFE0F0FB), borderRadius: BorderRadius.circular(DS.rSm)),
            child: Icon(icon, color: c),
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
