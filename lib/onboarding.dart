import 'package:flutter/material.dart';
import 'package:spoonshare/l10n/app_localization.dart';
import 'package:spoonshare/screens/auth/signin.dart';
import 'package:spoonshare/screens/auth/signup.dart';
import 'package:spoonshare/utils/ds.dart';
import 'package:spoonshare/utils/label_keys.dart';
import 'package:spoonshare/widgets/logo.dart';

class Onboarding extends StatelessWidget {
  const Onboarding({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalization.of(context)!;
    return Scaffold(
      body: Column(
        children: [
          // Saffron hero with the photo in a rounded frame.
          Expanded(
            flex: 6,
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFFFB02E), Color(0xFFF08A00)],
                ),
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(40)),
              ),
              child: SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    const SizedBox(height: DS.s16),
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      const SpoonShareMark(size: 40, inverted: true),
                      const SizedBox(width: DS.s12),
                      Text(l.translate(LabelKey.appName)!, style: DS.display(26, c: DS.ink)),
                    ]),
                    const SizedBox(height: DS.s20),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(DS.s32, 0, DS.s32, DS.s32),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(DS.rLg + 8),
                          child: Image.asset('assets/images/onboarding1.png',
                              fit: BoxFit.cover, width: double.infinity),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            flex: 4,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(DS.s24, DS.s24, DS.s24, DS.s16),
              child: SafeArea(
                top: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${l.translate(LabelKey.onboardingIntro1)!}\n${l.translate(LabelKey.onboardingIntro2)!}',
                        style: DS.display(24, w: FontWeight.w800).copyWith(height: 1.2)),
                    const Spacer(),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () => Navigator.of(context)
                            .push(MaterialPageRoute(builder: (_) => const SignUpScreen())),
                        child: Text(l.translate(LabelKey.createAccount)!),
                      ),
                    ),
                    const SizedBox(height: DS.s12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context)
                            .push(MaterialPageRoute(builder: (_) => const SignInScreen())),
                        child: Text(l.translate(LabelKey.login)!),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
