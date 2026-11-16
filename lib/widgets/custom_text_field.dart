import 'package:flutter/material.dart';
import 'package:spoonshare/widgets/app_field.dart';

/// Legacy entry point used by most forms; now renders the shared [AppField]
/// (label above the box, themed border) so every form picks up the new look.
class CustomTextField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final int maxLines;
  final bool readOnly;
  final VoidCallback? onTap;
  final Widget? suffix;
  final IconData? icon;
  final String? hint;

  const CustomTextField({
    Key? key,
    required this.label,
    required this.controller,
    this.keyboardType,
    this.maxLines = 1,
    this.readOnly = false,
    this.onTap,
    this.suffix,
    this.icon,
    this.hint,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Labels in the language files mark required fields with a trailing "*".
    final star = label.trim().endsWith('*');
    final clean = star ? label.trim().substring(0, label.trim().length - 1).trim() : label;
    return AppField(
      label: clean,
      required: star,
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      readOnly: readOnly,
      onTap: onTap,
      suffix: suffix,
      icon: icon,
      hint: hint,
    );
  }
}
