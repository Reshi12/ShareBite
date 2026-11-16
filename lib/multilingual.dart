import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:spoonshare/main.dart';
import 'package:spoonshare/screens/home/home.dart';
import 'package:spoonshare/services/change_notifier.dart';
import 'package:spoonshare/utils/ds.dart';
import 'package:spoonshare/widgets/logo.dart';

class MultilingualScreen extends StatefulWidget {
  const MultilingualScreen({Key? key}) : super(key: key);

  @override
  State<MultilingualScreen> createState() => _MultilingualScreenState();
}

class _Lang {
  const _Lang(this.native, this.english, this.locale);
  final String native, english;
  final Locale locale;
}

class _MultilingualScreenState extends State<MultilingualScreen> {
  static const _langs = [
    _Lang('English', 'English', Locale('en', 'US')),
    _Lang('हिन्दी', 'Hindi', Locale('hi', 'HI')),
    _Lang('मराठी', 'Marathi', Locale('mr', 'MR')),
    _Lang('ಕನ್ನಡ', 'Kannada', Locale('ka', 'KA')),
  ];

  int _selected = 0;

  void _continue() {
    Provider.of<LanguageProvider>(context, listen: false).changeLanguage(_langs[_selected].locale);
    navigatorKey.currentState!.pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const HomeScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(DS.s24, DS.s32, DS.s24, DS.s24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SpoonShareMark(size: 56),
              const SizedBox(height: DS.s24),
              Text('Choose your\nlanguage', style: DS.display(36)),
              const SizedBox(height: DS.s8),
              Text('You can change this later in Settings.', style: DS.body(15, c: DS.inkSoft)),
              const SizedBox(height: DS.s24),
              Expanded(
                child: ListView.separated(
                  itemCount: _langs.length,
                  separatorBuilder: (_, __) => const SizedBox(height: DS.s12),
                  itemBuilder: (_, i) => _tile(i),
                ),
              ),
              const SizedBox(height: DS.s16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(onPressed: _continue, child: const Text('Continue')),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tile(int i) {
    final l = _langs[i];
    final on = i == _selected;
    return Semantics(
      button: true,
      selected: on,
      label: '${l.native}, ${l.english}',
      child: Material(
        color: on ? DS.saffronTint : DS.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DS.rMd),
          side: BorderSide(color: on ? DS.saffron : DS.line, width: on ? 2 : 1),
        ),
        child: InkWell(
          customBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(DS.rMd)),
          onTap: () => setState(() => _selected = i),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: DS.s20, vertical: DS.s16),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(l.native, style: DS.display(22, w: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(l.english, style: DS.body(13, c: DS.inkSoft)),
                ]),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: on ? DS.saffron : Colors.transparent,
                  border: Border.all(color: on ? DS.saffron : DS.line, width: 2),
                ),
                child: on ? const Icon(Icons.check_rounded, size: 18, color: DS.ink) : null,
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
