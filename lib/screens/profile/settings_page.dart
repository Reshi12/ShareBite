import 'package:flutter/material.dart';
import 'package:spoonshare/multilingual.dart';
import 'package:spoonshare/screens/auth/forgot_password.dart';
import 'package:spoonshare/services/auth.dart';
import 'package:spoonshare/utils/ds.dart';
import 'package:spoonshare/widgets/app_field.dart';

class SettingPage extends StatelessWidget {
  final AuthService authService = AuthService();

  SettingPage({Key? key}) : super(key: key);

  Future<void> _logout(BuildContext context) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('You will need to sign in again to see free food near you.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Stay', style: DS.body(14, w: FontWeight.w700, c: DS.inkSoft)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Log out', style: DS.body(14, w: FontWeight.w800, c: DS.chili)),
          ),
        ],
      ),
    );
    if (yes == true && context.mounted) authService.signOut(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings'), leading: const BackButton()),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(DS.s20, DS.s8, DS.s20, DS.s32),
        children: [
          _group([
            _tile(Icons.translate_rounded, 'Language', 'Change app language', () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const MultilingualScreen()));
            }),
            _tile(Icons.lock_reset_rounded, 'Change password', 'Get a reset link by email', () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => ForgotPasswordScreen()));
            }),
          ]),
          const SizedBox(height: DS.s16),
          _group([
            _tile(Icons.support_agent_rounded, 'Help & support', 'spoonshare7@gmail.com',
                () => openUrl('mailto:spoonshare7@gmail.com')),
            _tile(Icons.flag_outlined, 'Report a problem', 'Tell us what went wrong',
                () => openUrl('https://forms.gle/RegtZGpSot3w4GxA9')),
            _tile(Icons.privacy_tip_outlined, 'Privacy policy', 'How we use your data',
                () => openUrl('https://www.termsfeed.com/live/6c1ed152-889a-47e8-bd6b-0d6012626d40')),
          ]),
          const SizedBox(height: DS.s16),
          _group([
            _tile(Icons.logout_rounded, 'Log out', null, () => _logout(context), danger: true),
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

  Widget _tile(IconData icon, String title, String? sub, VoidCallback onTap, {bool danger = false}) => ListTile(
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
        trailing: danger ? null : const Icon(Icons.chevron_right_rounded, color: DS.inkSoft),
      );
}
