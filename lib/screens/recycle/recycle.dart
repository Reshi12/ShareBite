import 'package:flutter/material.dart';
import 'package:spoonshare/l10n/app_localization.dart';
import 'package:spoonshare/screens/recycle/my_pickups.dart';
import 'package:spoonshare/screens/recycle/recycle_data.dart';
import 'package:spoonshare/screens/recycle/recycle_pickup.dart';
import 'package:spoonshare/utils/ds.dart';

class RecycleScreen extends StatelessWidget {
  const RecycleScreen({Key? key}) : super(key: key);

  void _go(BuildContext c, Widget w) => Navigator.push(c, MaterialPageRoute(builder: (_) => w));

  @override
  Widget build(BuildContext context) {
    final l = AppLocalization.of(context)!;
    const dark = Color(0xFF0E6B33);
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(DS.s20, DS.s8, DS.s20, 110),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(l.tr('recycleTitle', 'Recycle'), style: DS.display(30))),
            TextButton.icon(
              onPressed: () => _go(context, const MyPickupsScreen()),
              icon: const Icon(Icons.history_rounded, size: 18),
              label: Text(l.tr('myPickups', 'My pickups')),
            ),
          ]),
          const SizedBox(height: DS.s4),
          Text(l.tr('recycleSubtitle', 'Give old things a second life. We pick them up.'),
              style: DS.body(15, c: DS.inkSoft)),
          const SizedBox(height: DS.s20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(DS.s20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(DS.rLg),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF22B45A), Color(0xFF0E8A3F)],
              ),
            ),
            child: Stack(children: [
              Positioned(
                right: -10,
                bottom: -16,
                child: Icon(Icons.recycling_rounded, size: 120, color: Colors.white.withValues(alpha: 0.2)),
              ),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l.tr('recycleBannerTitle', 'Paper, plastic, e-waste,\nclothes and more'),
                    style: DS.display(24, c: Colors.white)),
                const SizedBox(height: DS.s8),
                SizedBox(
                  width: 230,
                  child: Text(
                      l.tr('recycleBannerSub', 'Book a free doorstep pickup in Bengaluru in under a minute.'),
                      style: DS.body(13, w: FontWeight.w600, c: Colors.white.withValues(alpha: 0.9))),
                ),
                const SizedBox(height: DS.s16),
                FilledButton(
                  onPressed: () => _go(context, const RecyclePickupScreen()),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: dark,
                    minimumSize: const Size(0, 46),
                    padding: const EdgeInsets.symmetric(horizontal: DS.s20),
                  ),
                  child: Text(l.tr('requestPickup', 'Request pickup')),
                ),
              ]),
            ]),
          ),
          const SizedBox(height: DS.s24),
          Text(l.tr('whatWeCollect', 'What we collect'), style: DS.display(22)),
          const SizedBox(height: DS.s12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: DS.s12,
            crossAxisSpacing: DS.s12,
            childAspectRatio: 1.35,
            children: recycleCategories.map((c) => _tile(context, c)).toList(),
          ),
          const SizedBox(height: DS.s24),
          Text(l.tr('howItWorks', 'How it works'), style: DS.display(22)),
          const SizedBox(height: DS.s12),
          _step(Icons.checklist_rounded, l.tr('recycleStep1Title', 'Tell us what you have'),
              l.tr('recycleStep1Body', 'Choose the materials, quantity and a time that suits you.')),
          _step(Icons.local_shipping_outlined, l.tr('recycleStep2Title', 'We collect it'),
              l.tr('recycleStep2Body', 'A pickup partner comes to your address in the slot you picked.')),
          _step(Icons.eco_rounded, l.tr('recycleStep3Title', 'It gets recycled'),
              l.tr('recycleStep3Body', 'Sorted and sent to be recycled instead of going to landfill.'),
              last: true),
        ]),
      ),
    );
  }

  Widget _tile(BuildContext context, RecycleCategory c) => Material(
        color: DS.surface,
        borderRadius: BorderRadius.circular(DS.rMd),
        clipBehavior: Clip.antiAlias,
        elevation: 0,
        child: InkWell(
          onTap: () => _go(context, const RecyclePickupScreen()),
          child: Container(
            padding: const EdgeInsets.all(DS.s16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(DS.rMd),
              border: Border.all(color: DS.line),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: DS.leafTint, borderRadius: BorderRadius.circular(DS.rSm)),
                child: Icon(c.icon, size: 22, color: DS.leaf),
              ),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(c.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: DS.body(14, w: FontWeight.w800)),
                Text(c.hint, maxLines: 1, overflow: TextOverflow.ellipsis, style: DS.body(11, c: DS.inkSoft)),
              ]),
            ]),
          ),
        ),
      );

  Widget _step(IconData icon, String title, String body, {bool last = false}) => Padding(
        padding: EdgeInsets.only(bottom: last ? 0 : DS.s16),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: DS.leafTint, borderRadius: BorderRadius.circular(DS.rSm)),
            child: Icon(icon, color: DS.leaf),
          ),
          const SizedBox(width: DS.s16),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: DS.body(15, w: FontWeight.w800)),
              const SizedBox(height: 2),
              Text(body, style: DS.body(13, c: DS.inkSoft)),
            ]),
          ),
        ]),
      );
}
