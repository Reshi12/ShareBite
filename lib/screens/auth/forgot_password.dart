import 'package:flutter/material.dart';
import 'package:spoonshare/l10n/app_localization.dart';
import 'package:spoonshare/services/forgot_password.dart';
import 'package:spoonshare/utils/ds.dart';
import 'package:spoonshare/utils/label_keys.dart';
import 'package:spoonshare/widgets/app_field.dart';
import 'package:spoonshare/widgets/snackbar.dart';

class ForgotPasswordScreen extends StatefulWidget {
  ForgotPasswordScreen({Key? key}) : super(key: key);

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _service = ForgotPasswordService();
  final _email = TextEditingController();
  bool _busy = false;
  bool _sent = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final email = _email.text.trim();
    if (!RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$').hasMatch(email)) {
      showErrorSnackbar(context, 'Enter the email you signed up with.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    try {
      await _service.resetPassword(email);
      if (mounted) setState(() => _sent = true);
    } catch (e) {
      if (mounted) showErrorSnackbar(context, authMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalization.of(context)!;
    return Scaffold(
      appBar: AppBar(leading: const BackButton()),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(DS.s24, DS.s8, DS.s24, DS.s24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(color: DS.saffronTint, shape: BoxShape.circle),
                child: Icon(_sent ? Icons.mark_email_read_rounded : Icons.lock_reset_rounded,
                    size: 32, color: DS.saffronDeep),
              ),
              const SizedBox(height: DS.s20),
              Text(_sent ? 'Check your inbox' : l.translate(LabelKey.slogan3)!, style: DS.display(32)),
              const SizedBox(height: DS.s8),
              Text(
                _sent
                    ? 'We sent a reset link to ${_email.text.trim()}. It can take a minute to arrive.'
                    : l.translate(LabelKey.slogan4)!,
                style: DS.body(15, c: DS.inkSoft),
              ),
              const SizedBox(height: DS.s24),
              if (!_sent) ...[
                AppField(
                  label: l.translate(LabelKey.emailId)!,
                  controller: _email,
                  icon: Icons.mail_outline_rounded,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _send(),
                ),
                const SizedBox(height: DS.s24),
                BusyButton(label: 'Send reset link', onPressed: _send, busy: _busy),
              ] else ...[
                BusyButton(label: 'Back to log in', onPressed: () => Navigator.of(context).pop()),
                const SizedBox(height: DS.s12),
                Center(
                  child: TextButton(
                    onPressed: () => setState(() => _sent = false),
                    child: const Text('Use a different email'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
