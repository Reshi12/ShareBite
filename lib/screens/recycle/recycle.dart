import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:spoonshare/l10n/app_localization.dart';
import 'package:spoonshare/screens/recycle/pickup_food.dart';
import 'package:spoonshare/utils/ds.dart';
import 'package:spoonshare/utils/label_keys.dart';

class RecycleScreen extends StatelessWidget {
  const RecycleScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalization.of(context)!;
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(DS.s20, DS.s8, DS.s20, 110),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Recycle', style: DS.display(30)),
            const SizedBox(height: DS.s4),
            Text('Food that cannot be eaten still has a use.', style: DS.body(15, c: DS.inkSoft)),
            const SizedBox(height: DS.s20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(DS.s20),
              decoration: BoxDecoration(color: DS.leafTint, borderRadius: BorderRadius.circular(DS.rLg)),
              child: Column(children: [
                SvgPicture.asset('assets/images/recycle.svg', height: 190),
                const SizedBox(height: DS.s16),
                Text('${l.translate(LabelKey.recycleSolgan1)!}\n${l.translate(LabelKey.recycleSolgan2)!}',
                    textAlign: TextAlign.center,
                    style: DS.display(22, w: FontWeight.w800, c: const Color(0xFF0E6B33))),
              ]),
            ),
            const SizedBox(height: DS.s20),
            Text(_cap(l.translate(LabelKey.recycleSlogan3)!), style: DS.body(14, c: DS.inkSoft, h: 1.55)),
            const SizedBox(height: DS.s24),
            _step(Icons.edit_note_rounded, 'Describe the waste', 'Add the type, quantity and where it is.'),
            _step(Icons.local_shipping_outlined, 'We collect it', 'A volunteer picks it up from your address.'),
            _step(Icons.eco_rounded, 'It gets recycled', 'Turned into compost or biogas, not landfill.', last: true),
            const SizedBox(height: DS.s24),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(backgroundColor: DS.leaf, foregroundColor: Colors.white),
                onPressed: () =>
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const RecycleFoodScreen())),
                child: Text(_sentence(l.translate(LabelKey.requestPickup)!)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _cap(String t) => t.isEmpty ? t : t[0].toUpperCase() + t.substring(1);

  static String _sentence(String t) => t.isEmpty ? t : t[0].toUpperCase() + t.substring(1).toLowerCase();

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
