import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:spoonshare/controllers/auth/signup_controller.dart';
import 'package:spoonshare/l10n/app_localization.dart';
import 'package:spoonshare/screens/auth/signin.dart';
import 'package:spoonshare/screens/home/home.dart';
import 'package:spoonshare/utils/ds.dart';
import 'package:spoonshare/utils/label_keys.dart';
import 'package:spoonshare/widgets/app_field.dart';
import 'package:spoonshare/widgets/logo.dart';
import 'package:spoonshare/widgets/snackbar.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({Key? key}) : super(key: key);

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _ctl = SignUpController();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;
  bool _tried = false; // show inline errors only after the first submit

  @override
  void dispose() {
    for (final c in [_name, _email, _phone, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  static final _emailRe = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');

  String? get _nameErr => _name.text.trim().isEmpty ? 'Enter your full name' : null;
  String? get _emailErr => _emailRe.hasMatch(_email.text.trim()) ? null : 'Enter a valid email';
  String? get _phoneErr => _phone.text.trim().length >= 10 ? null : 'Enter a 10-digit number';
  String? get _passErr => _password.text.length >= 6 ? null : 'Use at least 6 characters';
  String? get _confErr => _confirm.text == _password.text ? null : 'Passwords do not match';

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _tried = true);
    if ([_nameErr, _emailErr, _phoneErr, _passErr, _confErr].any((e) => e != null)) {
      showErrorSnackbar(context, 'Please fix the highlighted fields.');
      return;
    }
    setState(() => _busy = true);
    final ok = await _ctl.signUp(
      fullName: _name.text.trim(),
      email: _email.text.trim(),
      contactNumber: _phone.text.trim(),
      password: _password.text,
      confirmPassword: _confirm.text,
      context: context,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
        (_) => false,
      );
    }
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
                Expanded(child: Text(l.translate(LabelKey.slogan1)!, style: DS.display(30))),
              ]),
              const SizedBox(height: DS.s8),
              Text(l.translate(LabelKey.slogan2)!, style: DS.body(15, c: DS.inkSoft)),
              const SizedBox(height: DS.s24),
              GoogleButton(
                label: l.translate(LabelKey.createAccountGoogle)!,
                onPressed: () => _ctl.signUpWithGoogle(context),
              ),
              const SizedBox(height: DS.s16),
              const OrDivider(),
              const SizedBox(height: DS.s16),
              AppField(
                label: l.translate(LabelKey.fullName)!,
                controller: _name,
                icon: Icons.person_outline_rounded,
                required: true,
                onChanged: (_) => _tried ? setState(() {}) : null,
                errorText: _tried ? _nameErr : null,
              ),
              const SizedBox(height: DS.s16),
              AppField(
                label: l.translate(LabelKey.emailId)!,
                controller: _email,
                icon: Icons.mail_outline_rounded,
                keyboardType: TextInputType.emailAddress,
                required: true,
                onChanged: (_) => _tried ? setState(() {}) : null,
                errorText: _tried ? _emailErr : null,
              ),
              const SizedBox(height: DS.s16),
              AppField(
                label: l.translate(LabelKey.contactNumber)!,
                controller: _phone,
                icon: Icons.call_outlined,
                keyboardType: TextInputType.phone,
                maxLength: 10,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                required: true,
                onChanged: (_) => _tried ? setState(() {}) : null,
                errorText: _tried ? _phoneErr : null,
              ),
              const SizedBox(height: DS.s16),
              AppField(
                label: l.translate(LabelKey.password)!,
                controller: _password,
                icon: Icons.lock_outline_rounded,
                password: true,
                required: true,
                onChanged: (_) => _tried ? setState(() {}) : null,
                errorText: _tried ? _passErr : null,
              ),
              const SizedBox(height: DS.s16),
              AppField(
                label: l.translate(LabelKey.confirmPassword)!,
                controller: _confirm,
                icon: Icons.lock_outline_rounded,
                password: true,
                required: true,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
                onChanged: (_) => _tried ? setState(() {}) : null,
                errorText: _tried ? _confErr : null,
              ),
              const SizedBox(height: DS.s24),
              BusyButton(label: l.translate(LabelKey.createAccount)!, onPressed: _submit, busy: _busy),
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
                  Text('${l.translate(LabelKey.alreadyAccount)!} ', style: DS.body(14, c: DS.inkSoft)),
                  GestureDetector(
                    onTap: () => Navigator.of(context)
                        .pushReplacement(MaterialPageRoute(builder: (_) => const SignInScreen())),
                    child: Text(l.translate(LabelKey.login)!,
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
