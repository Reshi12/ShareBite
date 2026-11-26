import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:spoonshare/screens/home/home.dart';
import 'package:spoonshare/services/change_notifier.dart';
import 'package:spoonshare/utils/ds.dart';
import 'package:spoonshare/widgets/logo.dart';

class _LangOption {
  const _LangOption({
    required this.nativeName,
    required this.englishName,
    required this.greeting,
    required this.locale,
    required this.title,
    required this.subtitle,
    required this.cta,
  });

  final String nativeName;
  final String englishName;
  final String greeting;
  final Locale locale;
  final String title;
  final String subtitle;
  final String cta;
}

const _options = [
  _LangOption(
    nativeName: 'English',
    englishName: 'Default language',
    greeting: 'Welcome to ShareBite',
    locale: Locale('en', 'US'),
    title: 'Choose your language',
    subtitle: 'You can change this anytime later in the app.',
    cta: 'Continue',
  ),
  _LangOption(
    nativeName: 'ಕನ್ನಡ',
    englishName: 'Kannada',
    greeting: 'ಶೇರ್‌ಬೈಟ್‌ಗೆ ಸ್ವಾಗತ',
    locale: Locale('ka', 'KA'),
    title: 'ನಿಮ್ಮ ಭಾಷೆಯನ್ನು ಆಯ್ಕೆಮಾಡಿ',
    subtitle: 'ನೀವು ಇದನ್ನು ನಂತರ ಯಾವಾಗ ಬೇಕಾದರೂ ಬದಲಾಯಿಸಬಹುದು.',
    cta: 'ಮುಂದುವರಿಸಿ',
  ),
  _LangOption(
    nativeName: 'हिन्दी',
    englishName: 'Hindi',
    greeting: 'शेयरबाइट में आपका स्वागत है',
    locale: Locale('hi', 'HI'),
    title: 'अपनी भाषा चुनें',
    subtitle: 'आप इसे बाद में ऐप में कभी भी बदल सकते हैं।',
    cta: 'जारी रखें',
  ),
  _LangOption(
    nativeName: 'मराठी',
    englishName: 'Marathi',
    greeting: 'शेअरबाइटमध्ये तुमचे स्वागत आहे',
    locale: Locale('mr', 'MR'),
    title: 'तुमची भाषा निवडा',
    subtitle: 'तुम्ही ही भाषा नंतर अ‍ॅपमध्ये कधीही बदलू शकता.',
    cta: 'पुढे जा',
  ),
];

/// First-launch language picker shown right after the splash screen.
class LanguageSelectionScreen extends StatefulWidget {
  const LanguageSelectionScreen({super.key});

  @override
  State<LanguageSelectionScreen> createState() => _LanguageSelectionScreenState();
}

class _LanguageSelectionScreenState extends State<LanguageSelectionScreen> {
  late Locale _selected;

  @override
  void initState() {
    super.initState();
    _selected = context.read<LanguageProvider>().currentLocale;
  }

  _LangOption get _currentOption => _options.firstWhere(
        (o) => o.locale.languageCode == _selected.languageCode,
        orElse: () => _options.first,
      );

  Future<void> _select(_LangOption option) async {
    setState(() => _selected = option.locale);
    await context.read<LanguageProvider>().changeLanguage(option.locale);
  }

  Future<void> _continue() async {
    await context.read<LanguageProvider>().changeLanguage(_selected);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 350),
        pageBuilder: (_, __, ___) => const HomeScreen(),
        transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final active = _currentOption;
    return Scaffold(
      backgroundColor: DS.paper,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(DS.s24, DS.s20, DS.s24, DS.s24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const SpoonShareMark(size: 40),
                  const SizedBox(width: DS.s12),
                  Text('ShareBite', style: DS.display(22, c: DS.ink)),
                ],
              ),
              const SizedBox(height: DS.s24),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: DS.s12, vertical: 6),
                decoration: BoxDecoration(
                  color: DS.saffronTint,
                  borderRadius: BorderRadius.circular(DS.rPill),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.translate_rounded, size: 16, color: DS.saffronDeep),
                    const SizedBox(width: 6),
                    Text(
                      active.greeting,
                      style: DS.body(13, w: FontWeight.w700, c: DS.saffronDeep, h: 1.1),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: DS.s16),
              Text(active.title, style: DS.display(28, c: DS.ink)),
              const SizedBox(height: DS.s8),
              Text(active.subtitle, style: DS.body(14, c: DS.inkSoft)),
              const SizedBox(height: DS.s24),
              Expanded(
                child: ListView.separated(
                  itemCount: _options.length,
                  separatorBuilder: (_, __) => const SizedBox(height: DS.s12),
                  itemBuilder: (_, i) {
                    final opt = _options[i];
                    final isSelected = opt.locale.languageCode == _selected.languageCode;
                    return InkWell(
                      onTap: () => _select(opt),
                      borderRadius: BorderRadius.circular(DS.rMd),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(horizontal: DS.s20, vertical: DS.s16),
                        decoration: BoxDecoration(
                          color: isSelected ? DS.saffronTint : DS.surface,
                          borderRadius: BorderRadius.circular(DS.rMd),
                          border: Border.all(
                            color: isSelected ? DS.saffron : DS.line,
                            width: isSelected ? 2 : 1,
                          ),
                          boxShadow: isSelected ? DS.lift : null,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    opt.nativeName,
                                    style: DS.display(20, w: FontWeight.w800, c: DS.ink),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    opt.englishName,
                                    style: DS.body(13, w: FontWeight.w600, c: DS.inkSoft),
                                  ),
                                ],
                              ),
                            ),
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              width: 26,
                              height: 26,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isSelected ? DS.saffron : Colors.transparent,
                                border: Border.all(
                                  color: isSelected ? DS.saffron : DS.line,
                                  width: 2,
                                ),
                              ),
                              child: isSelected
                                  ? const Icon(Icons.check_rounded, size: 16, color: DS.ink)
                                  : null,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: DS.s16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _continue,
                  child: Text(active.cta),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
