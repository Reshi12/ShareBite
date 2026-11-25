import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:spoonshare/services/change_notifier.dart';
import 'package:spoonshare/utils/ds.dart';

const _langs = [
  ('English', Locale('en', 'US')),
  ('हिन्दी', Locale('hi', 'HI')),
  ('मराठी', Locale('mr', 'MR')),
  ('ಕನ್ನಡ', Locale('ka', 'KA')),
];

/// Small language dropdown pill. Replaces the old full-screen language page.
class LanguageMenu extends StatelessWidget {
  const LanguageMenu({super.key, this.onDark = false});
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LanguageProvider>();
    final current = _langs.firstWhere((l) => l.$2 == provider.currentLocale, orElse: () => _langs.first);
    const fg = DS.ink;
    return PopupMenuButton<Locale>(
      tooltip: 'Change language',
      position: PopupMenuPosition.under,
      offset: const Offset(0, 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(DS.rMd)),
      color: DS.surface,
      onSelected: provider.changeLanguage,
      itemBuilder: (_) => _langs
          .map((l) => PopupMenuItem(
                value: l.$2,
                child: Row(children: [
                  Expanded(child: Text(l.$1, style: DS.body(15, w: FontWeight.w700))),
                  if (l.$2 == provider.currentLocale) const Icon(Icons.check_rounded, size: 18, color: DS.saffronDeep),
                ]),
              ))
          .toList(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: onDark ? Colors.white.withValues(alpha: 0.55) : DS.saffronTint,
          borderRadius: BorderRadius.circular(DS.rPill),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.translate_rounded, size: 16, color: fg),
          const SizedBox(width: 6),
          Text(current.$1, style: DS.body(13, w: FontWeight.w800, c: fg, h: 1.1)),
          Icon(Icons.arrow_drop_down_rounded, size: 20, color: fg),
        ]),
      ),
    );
  }
}
