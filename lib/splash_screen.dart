import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:spoonshare/screens/home/home.dart';
import 'package:spoonshare/screens/language_selection.dart';
import 'package:spoonshare/services/change_notifier.dart';
import 'package:spoonshare/utils/ds.dart';
import 'package:spoonshare/widgets/logo.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _showText = false;

  @override
  void initState() {
    super.initState();
    Timer(const Duration(milliseconds: 1100), () {
      if (mounted) setState(() => _showText = true);
    });
    Timer(const Duration(milliseconds: 2900), () {
      if (!mounted) return;
      final hasChosenLanguage = context.read<LanguageProvider>().hasChosenLanguage;
      final nextScreen = hasChosenLanguage ? const HomeScreen() : const LanguageSelectionScreen();
      Navigator.of(context).pushReplacement(PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 450),
        pageBuilder: (_, __, ___) => nextScreen,
        transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
      ));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DS.saffron,
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFB02E), Color(0xFFF08A00)],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const AnimatedSpoonShareMark(size: 132, inverted: true),
            const SizedBox(height: DS.s24),
            AnimatedOpacity(
              duration: const Duration(milliseconds: 500),
              opacity: _showText ? 1 : 0,
              child: AnimatedSlide(
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeOut,
                offset: _showText ? Offset.zero : const Offset(0, 0.25),
                child: Column(children: [
                  Text('ShareBite', style: DS.display(36, c: DS.ink)),
                  const SizedBox(height: DS.s8),
                  Text('Nourishing lives, creating smiles',
                      style: DS.body(14, w: FontWeight.w600, c: DS.ink.withValues(alpha: 0.8))),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
