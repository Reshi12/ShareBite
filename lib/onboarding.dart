import 'package:flutter/material.dart';
import 'package:spoonshare/l10n/app_localization.dart';
import 'package:spoonshare/screens/auth/signin.dart';
import 'package:spoonshare/screens/auth/signup.dart';
import 'package:spoonshare/utils/ds.dart';
import 'package:spoonshare/utils/label_keys.dart';
import 'package:spoonshare/widgets/language_menu.dart';
import 'package:spoonshare/widgets/logo.dart';

class Onboarding extends StatelessWidget {
  const Onboarding({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalization.of(context)!;
    final h = MediaQuery.of(context).size.height;
    Widget perk(IconData i, String t) => Expanded(
          child: Column(children: [
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(color: DS.saffronTint, shape: BoxShape.circle),
              child: Icon(i, color: DS.saffronDeep, size: 22),
            ),
            const SizedBox(height: DS.s8),
            Text(t, style: DS.body(12, w: FontWeight.w700, c: DS.inkSoft)),
          ]),
        );
    return Scaffold(
      backgroundColor: DS.saffron,
      body: Stack(children: [
        // Full-bleed illustration behind everything.
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: h * 0.70,
          child: Image.asset('assets/images/onboarding1.png', fit: BoxFit.cover, alignment: Alignment.topCenter),
        ),
        // Soft scrim so the logo and language pill stay readable.
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: 140,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [DS.saffronDeep.withValues(alpha: 0.75), DS.saffronDeep.withValues(alpha: 0)],
              ),
            ),
          ),
        ),
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(DS.s20, DS.s12, DS.s20, 0),
            child: Row(children: [
              const SpoonShareMark(size: 38, inverted: true),
              const SizedBox(width: DS.s12),
              Text(l.translate(LabelKey.appName)!, style: DS.display(22, c: Colors.white)),
              const Spacer(),
              const LanguageMenu(onDark: true),
            ]),
          ),
        ),
        // Sheet slides up once on load.
        Align(
          alignment: Alignment.bottomCenter,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 1, end: 0),
            duration: const Duration(milliseconds: 650),
            curve: Curves.easeOutCubic,
            builder: (_, v, child) => Transform.translate(offset: Offset(0, v * 80), child: Opacity(opacity: 1 - v, child: child)),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(DS.s24, DS.s24, DS.s24, DS.s16),
              decoration: const BoxDecoration(
                color: DS.paper,
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
              ),
              child: SafeArea(
                top: false,
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${l.translate(LabelKey.onboardingIntro1)!}\n${l.translate(LabelKey.onboardingIntro2)!}',
                      style: DS.display(24, w: FontWeight.w800).copyWith(height: 1.2)),
                  const SizedBox(height: DS.s20),
                  Row(children: [
                    perk(Icons.restaurant_rounded, l.tr('perkShareFood', 'Share food')),
                    perk(Icons.water_drop_rounded, l.tr('perkFindWater', 'Find water')),
                    perk(Icons.recycling_rounded, l.tr('perkRecycle', 'Recycle')),
                    perk(Icons.volunteer_activism_rounded, l.tr('perkDonate', 'Donate')),
                  ]),
                  const SizedBox(height: DS.s24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SignUpScreen())),
                      child: Text(l.translate(LabelKey.createAccount)!),
                    ),
                  ),
                  const SizedBox(height: DS.s12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SignInScreen())),
                      child: Text(l.translate(LabelKey.login)!),
                    ),
                  ),
                ]),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}
