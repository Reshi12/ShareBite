import 'package:flutter/material.dart';
import 'package:spoonshare/controllers/auth/signin_controller.dart';
import 'package:spoonshare/l10n/app_localization.dart';
import 'package:spoonshare/screens/auth/forgot_password.dart';
import 'package:spoonshare/screens/auth/signup.dart';
import 'package:spoonshare/screens/home/home.dart';
import 'package:spoonshare/utils/ds.dart';
import 'package:spoonshare/utils/label_keys.dart';
import 'package:spoonshare/widgets/app_field.dart';
import 'package:spoonshare/widgets/logo.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({Key? key}) : super(key: key);

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _ctl = SignInController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    final ok = await _ctl.signIn(email: _email.text.trim(), password: _password.text, context: context);
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
        (_) => false,
      );
    } // On failure the controller already showed why; stay on this screen.
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalization.of(context)!;
    return Scaffold(
      appBar: AppBar(leading: const BackButton()),
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(DS.s24, DS.s8, DS.s24, DS.s24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                const SpoonShareMark(size: 44),
                const SizedBox(width: DS.s12),
                Expanded(child: Text(l.translate(LabelKey.welcome)!, style: DS.display(30))),
              ]),
              const SizedBox(height: DS.s8),
              Text(l.translate(LabelKey.slogan2)!, style: DS.body(15, c: DS.inkSoft)),
              const SizedBox(height: DS.s24),
              GoogleButton(
                label: l.translate(LabelKey.signInGoogle)!,
                onPressed: () => _ctl.signInWithGoogle(context),
              ),
              const SizedBox(height: DS.s16),
              const OrDivider(),
              const SizedBox(height: DS.s16),
              AppField(
                label: l.translate(LabelKey.emailId)!,
                controller: _email,
                icon: Icons.mail_outline_rounded,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: DS.s16),
              AppField(
                label: l.translate(LabelKey.password)!,
                controller: _password,
                icon: Icons.lock_outline_rounded,
                password: true,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.of(context)
                      .push(MaterialPageRoute(builder: (_) => ForgotPasswordScreen())),
                  child: Text(l.translate(LabelKey.forgotPassword)!),
                ),
              ),
              const SizedBox(height: DS.s8),
              BusyButton(label: l.translate(LabelKey.lognIn)!, onPressed: _submit, busy: _busy),
              const SizedBox(height: DS.s20),
              Center(
                child: LegalLine(
                  lead: l.translate(LabelKey.termsAndCondition1)!,
                  privacy: l.translate(LabelKey.privacyPolicy)!,
                  terms: l.translate(LabelKey.terms)!,
                ),
              ),
              const SizedBox(height: DS.s20),
              Center(
                child: Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [
                  Text('${l.translate(LabelKey.dontHaveAccount)!} ', style: DS.body(14, c: DS.inkSoft)),
                  GestureDetector(
                    onTap: () => Navigator.of(context)
                        .pushReplacement(MaterialPageRoute(builder: (_) => const SignUpScreen())),
                    child: Text(l.translate(LabelKey.signUp)!,
                        style: DS.body(14, w: FontWeight.w800, c: DS.saffronDeep)),
                  ),
                ]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
