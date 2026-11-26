import 'dart:async';
import 'package:flutter/material.dart';
import 'package:spoonshare/screens/home/home.dart';
import 'package:spoonshare/utils/ds.dart';

class ThankYouScreen extends StatefulWidget {
  const ThankYouScreen({Key? key, this.subtitle}) : super(key: key);
  final String? subtitle;

  @override
  State<ThankYouScreen> createState() => _ThankYouScreenState();
}

class _ThankYouScreenState extends State<ThankYouScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..forward();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 6), _home);
  }

  void _home() {
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
      (_) => false,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pop = CurvedAnimation(parent: _c, curve: const Interval(0, 0.6, curve: Curves.elasticOut));
    final fade = CurvedAnimation(parent: _c, curve: const Interval(0.5, 1, curve: Curves.easeOut));
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(DS.s24),
          child: Column(
            children: [
              const Spacer(),
              ScaleTransition(
                scale: pop,
                child: Container(
                  width: 128,
                  height: 128,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: DS.leaf,
                    boxShadow: [BoxShadow(color: DS.leaf.withValues(alpha: 0.35), blurRadius: 32, offset: const Offset(0, 12))],
                  ),
                  child: const Icon(Icons.check_rounded, size: 72, color: Colors.white),
                ),
              ),
              const SizedBox(height: DS.s32),
              FadeTransition(
                opacity: fade,
                child: Column(children: [
                  Text('Thank you for giving', style: DS.display(32), textAlign: TextAlign.center),
                  const SizedBox(height: DS.s12),
                  Text(
                    widget.subtitle ?? 'Your submission is in. Once it is verified, people nearby will be able to find it.',
                    textAlign: TextAlign.center,
                    style: DS.body(15, c: DS.inkSoft, h: 1.5),
                  ),
                ]),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: FilledButton(onPressed: _home, child: const Text('Back to home')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
