import 'package:flutter/material.dart';
import 'package:spoonshare/l10n/app_localization.dart';
import 'package:spoonshare/screens/donate/donate_food.dart';
import 'package:spoonshare/screens/donate/share_food.dart';
import 'package:spoonshare/screens/donate/share_water.dart';
import 'package:spoonshare/utils/ds.dart';

class DonatePage extends StatelessWidget {
  const DonatePage({Key? key}) : super(key: key);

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
            Text(l.tr('giveTitle', 'Give'), style: DS.display(30)),
            const SizedBox(height: DS.s4),
            Text(l.tr('giveSubtitle', 'Pick how you want to help today.'), style: DS.body(15, c: DS.inkSoft)),
            const SizedBox(height: DS.s24),
            _Option(
              icon: Icons.volunteer_activism_rounded,
              tint: DS.saffronTint,
              color: DS.saffronDeep,
              title: l.tr('donateFoodTitle', 'Donate food'),
              body: l.tr('donateFoodSub', 'Hand over surplus food to a verified NGO who will collect and distribute it.'),
              onTap: () => _go(context, const DonateFoodScreen()),
            ),
            const SizedBox(height: DS.s16),
            _Option(
              icon: Icons.restaurant_rounded,
              tint: DS.leafTint,
              color: DS.leaf,
              title: l.tr('shareFreeFoodTitle', 'Share free food'),
              body: l.tr('shareFreeFoodSub', 'Hosting a langar or free meal? List it so people nearby can walk in.'),
              onTap: () => _go(context, const ShareFoodScreen()),
            ),
            const SizedBox(height: DS.s16),
            _Option(
              icon: Icons.water_drop_rounded,
              tint: const Color(0xFFE0F0FB),
              color: const Color(0xFF2B8CD6),
              title: l.tr('shareWaterTitle', 'Share a water stall'),
              body: l.tr('shareWaterSub', 'Add a place where anyone can get free drinking water.'),
              onTap: () => _go(context, const ShareWaterScreen()),
            ),
          ],
        ),
      ),
    );
  }

  void _go(BuildContext c, Widget w) => Navigator.push(c, MaterialPageRoute(builder: (_) => w));
}

class _Option extends StatelessWidget {
  const _Option({
    required this.icon,
    required this.tint,
    required this.color,
    required this.title,
    required this.body,
    required this.onTap,
  });
  final IconData icon;
  final Color tint, color;
  final String title, body;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(DS.rLg), boxShadow: DS.lift),
        child: Material(
          color: DS.surface,
          borderRadius: BorderRadius.circular(DS.rLg),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(DS.s20),
              child: Row(children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(DS.rMd)),
                  child: Icon(icon, size: 30, color: color),
                ),
                const SizedBox(width: DS.s16),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(title, style: DS.display(20, w: FontWeight.w700)),
                    const SizedBox(height: DS.s4),
                    Text(body, style: DS.body(13, c: DS.inkSoft)),
                  ]),
                ),
                const SizedBox(width: DS.s8),
                const Icon(Icons.chevron_right_rounded, color: DS.inkSoft),
              ]),
            ),
          ),
        ),
      );
}

/// Kept for any caller that still uses the old pill button.
class DonationButton extends StatelessWidget {
  final String buttonText;
  final VoidCallback onPressed;

  const DonationButton({Key? key, required this.buttonText, required this.onPressed}) : super(key: key);

  @override
  Widget build(BuildContext context) =>
      FilledButton(onPressed: onPressed, child: Text(buttonText));
}
