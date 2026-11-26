import 'package:flutter/material.dart';
import 'package:spoonshare/l10n/app_localization.dart';
import 'package:spoonshare/screens/ngo/ngo_form.dart';
import 'package:spoonshare/screens/volunteer/volunteer_form.dart';
import 'package:spoonshare/utils/ds.dart';
import 'package:spoonshare/utils/label_keys.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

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
            Text(l.translate(LabelKey.dashboardPageSlogan)!, style: DS.display(30)),
            const SizedBox(height: DS.s4),
            Text(_sentence(l.translate(LabelKey.dashboardPageSlogan2)!), style: DS.body(15, c: DS.inkSoft)),
            const SizedBox(height: DS.s24),
            _JoinCard(
              image: 'assets/images/dashboard.png',
              title: _titleCase(l.tr(LabelKey.joinVolunteer, 'Join as Volunteer')),
              body: l.tr('joinVolunteerSub', 'Pick up surplus food and deliver it to people who need it.'),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const VolunteerFormScreen())),
            ),
            const SizedBox(height: DS.s20),
            _JoinCard(
              image: 'assets/images/NGOJoin.png',
              title: _titleCase(l.tr(LabelKey.joinNgo, 'Join as NGO')),
              body: l.tr('joinNgoSub', 'Register your organisation to receive verified food donations.'),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NGOFormScreen())),
            ),
          ],
        ),
      ),
    );
  }

  static String _sentence(String t) => t.isEmpty ? t : t[0].toUpperCase() + t.substring(1).toLowerCase();

  static String _titleCase(String t) => t
      .toLowerCase()
      .split(' ')
      .map((w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1))
      .join(' ')
      .replaceAll('Ngo', 'NGO');
}

class _JoinCard extends StatelessWidget {
  const _JoinCard({required this.image, required this.title, required this.body, required this.onTap});
  final String image, title, body;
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
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(
                height: 170,
                width: double.infinity,
                child: Image.asset(image, fit: BoxFit.cover),
              ),
              Padding(
                padding: const EdgeInsets.all(DS.s16),
                child: Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(title, style: DS.display(20, w: FontWeight.w700)),
                      const SizedBox(height: DS.s4),
                      Text(body, style: DS.body(13, c: DS.inkSoft)),
                    ]),
                  ),
                  const SizedBox(width: DS.s12),
                  Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(color: DS.saffron, shape: BoxShape.circle),
                    child: const Icon(Icons.arrow_forward_rounded, color: DS.ink),
                  ),
                ]),
              ),
            ]),
          ),
        ),
      );
}
