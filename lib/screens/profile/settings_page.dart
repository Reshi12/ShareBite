import 'package:flutter/material.dart';
import 'package:spoonshare/l10n/app_localization.dart';
import 'package:spoonshare/screens/auth/forgot_password.dart';
import 'package:spoonshare/services/auth.dart';
import 'package:spoonshare/utils/ds.dart';
import 'package:spoonshare/utils/label_keys.dart';
import 'package:spoonshare/widgets/app_field.dart';
import 'package:spoonshare/widgets/language_menu.dart';

class SettingPage extends StatelessWidget {
  final AuthService authService = AuthService();

  SettingPage({Key? key}) : super(key: key);

  Future<void> _logout(BuildContext context, AppLocalization l) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.tr('logOutConfirmTitle', 'Log out?')),
        content: Text(l.tr('logOutConfirmMsg', 'You will need to sign in again to see free food near you.')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.tr('stayBtn', 'Stay'), style: DS.body(14, w: FontWeight.w700, c: DS.inkSoft)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.tr('logOutBtn', 'Log out'), style: DS.body(14, w: FontWeight.w800, c: DS.chili)),
          ),
        ],
      ),
    );
    if (yes == true && context.mounted) authService.signOut(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalization.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l.tr('settingsTitle', 'Settings')), leading: const BackButton()),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(DS.s20, DS.s8, DS.s20, DS.s32),
        children: [
          _group([
            _tile(Icons.translate_rounded, l.tr('languageLabel', 'Language'),
                l.tr('changeAppLanguage', 'Change app language'), () {}, trailing: const LanguageMenu()),
            _tile(Icons.lock_reset_rounded, l.tr('changePassword', 'Change password'),
                l.tr('changePasswordSub', 'Get a reset link by email'), () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => ForgotPasswordScreen()));
            }),
          ]),
          const SizedBox(height: DS.s16),
          _group([
            _tile(Icons.support_agent_rounded, l.tr('helpSupport', 'Help & support'), 'spoonshare7@gmail.com',
                () => openUrl('mailto:spoonshare7@gmail.com')),
            _tile(Icons.flag_outlined, l.tr('reportProblem', 'Report a problem'),
                l.tr('reportProblemSub', 'Tell us what went wrong'),
                () => openUrl('https://forms.gle/RegtZGpSot3w4GxA9')),
            _tile(Icons.privacy_tip_outlined, l.tr(LabelKey.privacyPolicy, 'Privacy Policy'),
                l.tr('privacyPolicySub', 'How we use your data'),
                () => openUrl('https://www.termsfeed.com/live/6c1ed152-889a-47e8-bd6b-0d6012626d40')),
          ]),
          const SizedBox(height: DS.s16),
          _group([
            _tile(Icons.logout_rounded, l.tr('logOutBtn', 'Log out'), null, () => _logout(context, l),
                danger: true),
          ]),
          const SizedBox(height: DS.s32),
          Center(child: Text('ShareBite  •  Version 1.3.0', style: DS.body(12, c: DS.inkSoft))),
          const SizedBox(height: 4),
          Center(child: Text('© 2024 ShareBite', style: DS.body(12, c: DS.inkSoft))),
        ],
      ),
    );
  }

  Widget _group(List<Widget> tiles) => Container(
        decoration: BoxDecoration(color: DS.surface, borderRadius: BorderRadius.circular(DS.rLg), boxShadow: DS.lift),
        clipBehavior: Clip.antiAlias,
        child: Column(children: [
          for (var i = 0; i < tiles.length; i++) ...[
            tiles[i],
            if (i != tiles.length - 1) const Divider(indent: 68),
          ],
        ]),
      );

  Widget _tile(IconData icon, String title, String? sub, VoidCallback onTap, {bool danger = false, Widget? trailing}) => ListTile(
        onTap: onTap,
        minTileHeight: 64,
        contentPadding: const EdgeInsets.symmetric(horizontal: DS.s16),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: danger ? DS.chili.withValues(alpha: 0.1) : DS.saffronTint,
            borderRadius: BorderRadius.circular(DS.rSm),
          ),
          child: Icon(icon, size: 20, color: danger ? DS.chili : DS.saffronDeep),
        ),
        title: Text(title, style: DS.body(15, w: FontWeight.w700, c: danger ? DS.chili : DS.ink)),
        subtitle: sub == null ? null : Text(sub, style: DS.body(12, c: DS.inkSoft)),
        trailing: trailing ?? (danger ? null : const Icon(Icons.chevron_right_rounded, color: DS.inkSoft)),
      );
}
