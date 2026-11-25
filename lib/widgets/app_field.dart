import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:spoonshare/utils/ds.dart';

/// Labelled text field. The label sits above the box (never as the only
/// placeholder); password fields get a visibility toggle.
class AppField extends StatefulWidget {
  const AppField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.icon,
    this.password = false,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.maxLines = 1,
    this.maxLength,
    this.inputFormatters,
    this.onSubmitted,
    this.readOnly = false,
    this.onTap,
    this.suffix,
    this.required = false,
    this.errorText,
    this.onChanged,
    this.focusNode,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final IconData? icon;
  final bool password;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final int maxLines;
  final int? maxLength;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onSubmitted;
  final bool readOnly;
  final VoidCallback? onTap;
  final Widget? suffix;
  final bool required;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final FocusNode? focusNode;

  @override
  State<AppField> createState() => _AppFieldState();
}

class _AppFieldState extends State<AppField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(TextSpan(children: [
          TextSpan(text: widget.label, style: DS.body(13, w: FontWeight.w700)),
          if (widget.required) TextSpan(text: '  *', style: DS.body(13, w: FontWeight.w700, c: DS.chili)),
        ])),
        const SizedBox(height: DS.s8),
        TextField(
          controller: widget.controller,
          focusNode: widget.focusNode,
          obscureText: widget.password && _hidden,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          maxLines: widget.password ? 1 : widget.maxLines,
          maxLength: widget.maxLength,
          inputFormatters: widget.inputFormatters,
          onSubmitted: widget.onSubmitted,
          onChanged: widget.onChanged,
          readOnly: widget.readOnly,
          onTap: widget.onTap,
          style: DS.body(15),
          decoration: InputDecoration(
            hintText: widget.hint,
            counterText: '',
            errorText: widget.errorText,
            prefixIcon: widget.icon == null ? null : Icon(widget.icon, size: 20, color: DS.inkSoft),
            suffixIcon: widget.password
                ? IconButton(
                    tooltip: _hidden ? 'Show password' : 'Hide password',
                    icon: Icon(_hidden ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                        size: 20, color: DS.inkSoft),
                    onPressed: () => setState(() => _hidden = !_hidden),
                  )
                : widget.suffix,
          ),
        ),
      ],
    );
  }
}

class OrDivider extends StatelessWidget {
  const OrDivider({super.key});
  @override
  Widget build(BuildContext context) => Row(children: [
        const Expanded(child: Divider()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: DS.s12),
          child: Text('or', style: DS.body(13, w: FontWeight.w600, c: DS.inkSoft)),
        ),
        const Expanded(child: Divider()),
      ]);
}

class GoogleButton extends StatelessWidget {
  const GoogleButton({super.key, required this.label, required this.onPressed});
  final String label;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        child: OutlinedButton(
          onPressed: onPressed,
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Image.asset('assets/images/google.png', width: 20, height: 20),
            const SizedBox(width: DS.s12),
            Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
          ]),
        ),
      );
}

/// Primary action with an inline spinner, so the form stays visible while busy.
class BusyButton extends StatelessWidget {
  const BusyButton({super.key, required this.label, required this.onPressed, this.busy = false});
  final String label;
  final VoidCallback? onPressed;
  final bool busy;
  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: busy ? null : onPressed,
          child: busy
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2.5, color: DS.ink),
                )
              : Text(label),
        ),
      );
}

Future<void> openUrl(String url) async {
  final uri = Uri.parse(url);
  if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
    debugPrint('Could not open $url');
  }
}

/// "By continuing you agree to our Privacy Policy & Terms" with tappable links.
class LegalLine extends StatelessWidget {
  const LegalLine({super.key, required this.lead, required this.privacy, required this.terms});
  final String lead, privacy, terms;
  static const _site = 'https://spoonshare.vercel.app/';

  @override
  Widget build(BuildContext context) {
    final base = DS.body(12, c: DS.inkSoft);
    final link = DS.body(12, w: FontWeight.w700, c: DS.ink).copyWith(decoration: TextDecoration.underline);
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text('$lead ', style: base),
        InkWell(onTap: () => openUrl(_site), child: Text(privacy, style: link)),
        Text(' & ', style: base),
        InkWell(onTap: () => openUrl(_site), child: Text(terms, style: link)),
      ],
    );
  }
}
