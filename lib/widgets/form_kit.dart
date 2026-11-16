import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:spoonshare/utils/ds.dart';

/// Standard page shell for every form: title bar, scrolling body, safe padding.
class FormPage extends StatelessWidget {
  const FormPage({super.key, required this.title, this.subtitle, required this.child});
  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(title), leading: const BackButton()),
        body: SafeArea(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(DS.s20, DS.s4, DS.s20, DS.s32),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (subtitle != null) ...[
                Text(subtitle!, style: DS.body(14, c: DS.inkSoft)),
                const SizedBox(height: DS.s20),
              ],
              child,
            ]),
          ),
        ),
      );
}

/// Large tappable photo area. Shows the chosen image full-size, not a thumbnail.
class PhotoPicker extends StatelessWidget {
  const PhotoPicker({super.key, required this.file, required this.onTap, this.hint = 'Add a clear photo'});
  final File? file;
  final VoidCallback onTap;
  final String hint;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: file == null ? 'Add photo' : 'Change photo',
        child: Material(
          color: DS.saffronTint.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(DS.rLg),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              height: 200,
              width: double.infinity,
              child: file == null
                  ? Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: const BoxDecoration(color: DS.saffron, shape: BoxShape.circle),
                        child: const Icon(Icons.add_a_photo_rounded, color: DS.ink),
                      ),
                      const SizedBox(height: DS.s12),
                      Text(hint, style: DS.body(14, w: FontWeight.w700)),
                      const SizedBox(height: 2),
                      Text('Tap to open camera or gallery', style: DS.body(12, c: DS.inkSoft)),
                    ])
                  : Stack(fit: StackFit.expand, children: [
                      Image.file(file!, fit: BoxFit.cover),
                      Positioned(
                        right: DS.s12,
                        bottom: DS.s12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(DS.rPill)),
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            const Icon(Icons.edit_rounded, size: 16),
                            const SizedBox(width: 6),
                            Text('Change', style: DS.body(12, w: FontWeight.w800, h: 1.1)),
                          ]),
                        ),
                      ),
                    ]),
            ),
          ),
        ),
      );
}

/// Dropdown with the label above the box, matching AppField.
class AppDropdown<T> extends StatelessWidget {
  const AppDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.hint,
    this.required = false,
  });
  final String label;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;
  final String? hint;
  final bool required;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text.rich(TextSpan(children: [
          TextSpan(text: label, style: DS.body(13, w: FontWeight.w700)),
          if (required) TextSpan(text: '  *', style: DS.body(13, w: FontWeight.w700, c: DS.chili)),
        ])),
        const SizedBox(height: DS.s8),
        DropdownButtonFormField<T>(
          value: value,
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down_rounded),
          borderRadius: BorderRadius.circular(DS.rMd),
          style: DS.body(15),
          hint: hint == null ? null : Text(hint!, style: DS.body(15, c: DS.inkSoft)),
          items: items,
          onChanged: onChanged,
        ),
      ]);
}

/// Read-only field that opens a picker (date, time, map...).
class PickerField extends StatelessWidget {
  const PickerField({
    super.key,
    required this.label,
    required this.controller,
    required this.icon,
    required this.onTap,
    this.hint,
    this.required = false,
  });
  final String label;
  final TextEditingController controller;
  final IconData icon;
  final VoidCallback onTap;
  final String? hint;
  final bool required;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text.rich(TextSpan(children: [
          TextSpan(text: label, style: DS.body(13, w: FontWeight.w700)),
          if (required) TextSpan(text: '  *', style: DS.body(13, w: FontWeight.w700, c: DS.chili)),
        ])),
        const SizedBox(height: DS.s8),
        TextField(
          controller: controller,
          readOnly: true,
          onTap: onTap,
          style: DS.body(15),
          decoration: InputDecoration(
            hintText: hint ?? 'Select',
            prefixIcon: Icon(icon, size: 20, color: DS.saffronDeep),
          ),
        ),
      ]);
}

/// Pinned-feeling primary action with inline busy state.
class SubmitBar extends StatelessWidget {
  const SubmitBar({super.key, required this.label, required this.onPressed, this.busy = false});
  final String label;
  final VoidCallback onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: DS.s24),
        child: SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: busy ? null : onPressed,
            child: busy
                ? const SizedBox(
                    width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: DS.ink))
                : Text(label),
          ),
        ),
      );
}

/// Date / time pickers themed to the app.
Future<DateTime?> pickDate(BuildContext context, {DateTime? first}) => showDatePicker(
      context: context,
      initialDate: first ?? DateTime.now(),
      firstDate: first ?? DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

Future<TimeOfDay?> pickTime(BuildContext context) =>
    showTimePicker(context: context, initialTime: TimeOfDay.now());

/// Rounded dropdown menu list for address suggestions.
class SuggestionList extends StatelessWidget {
  const SuggestionList({super.key, required this.items, required this.onTap});
  final List<String> items;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(top: DS.s8),
        constraints: const BoxConstraints(maxHeight: 220),
        decoration: BoxDecoration(color: DS.surface, borderRadius: BorderRadius.circular(DS.rMd), boxShadow: DS.lift),
        clipBehavior: Clip.antiAlias,
        child: ListView.separated(
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          itemCount: items.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (_, i) => ListTile(
            dense: true,
            leading: const Icon(Icons.place_outlined, color: DS.saffronDeep, size: 20),
            title: Text(items[i], style: DS.body(14, w: FontWeight.w600), maxLines: 2, overflow: TextOverflow.ellipsis),
            onTap: () => onTap(i),
          ),
        ),
      );
}

/// Gallery / camera chooser. image_picker asks for any permission it needs,
/// so we do not gate on unrelated permissions (e.g. notifications).
Future<XFile?> pickPhoto(BuildContext context) async {
  final source = await showModalBottomSheet<ImageSource>(
    context: context,
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(DS.s20, 0, DS.s20, DS.s20),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
            leading: const Icon(Icons.photo_library_rounded, color: DS.saffronDeep),
            title: const Text('Choose from gallery'),
            onTap: () => Navigator.pop(ctx, ImageSource.gallery),
          ),
          ListTile(
            leading: const Icon(Icons.photo_camera_rounded, color: DS.saffronDeep),
            title: const Text('Take a photo'),
            onTap: () => Navigator.pop(ctx, ImageSource.camera),
          ),
        ]),
      ),
    ),
  );
  if (source == null) return null;
  return ImagePicker().pickImage(source: source, imageQuality: 80, maxWidth: 1600);
}

/// Canonical storage formats. Locale-independent on purpose: other screens
/// parse these with DateFormat('yyyy-MM-dd') / DateFormat('hh:mm a').
String fmtDate(DateTime d) => DateFormat('yyyy-MM-dd', 'en_US').format(d);
String fmtTime(TimeOfDay t) => DateFormat('hh:mm a', 'en_US').format(DateTime(2000, 1, 1, t.hour, t.minute));

/// Tappable dashboard tile (NGO / admin / volunteer management screens).
class NavCard extends StatelessWidget {
  const NavCard({super.key, required this.title, required this.description, required this.icon, required this.onTap});
  final String title, description;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: DS.s12),
        child: Container(
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(DS.rLg), boxShadow: DS.lift),
          child: Material(
            color: DS.surface,
            borderRadius: BorderRadius.circular(DS.rLg),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.all(DS.s16),
                child: Row(children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(color: DS.saffronTint, borderRadius: BorderRadius.circular(DS.rMd)),
                    child: Icon(icon, color: DS.saffronDeep),
                  ),
                  const SizedBox(width: DS.s16),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(title, style: DS.display(17, w: FontWeight.w700)),
                      const SizedBox(height: 2),
                      Text(description, style: DS.body(13, c: DS.inkSoft)),
                    ]),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: DS.inkSoft),
                ]),
              ),
            ),
          ),
        ),
      );
}

/// Greeting row for the NGO / admin dashboards.
class DashHeader extends StatelessWidget {
  const DashHeader({super.key, required this.title, this.role});
  final String? title, role;

  @override
  Widget build(BuildContext context) => Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Hello, ${title ?? ''}', maxLines: 1, overflow: TextOverflow.ellipsis, style: DS.display(26)),
            const SizedBox(height: DS.s8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: DS.s12, vertical: 6),
              decoration: BoxDecoration(color: DS.saffronTint, borderRadius: BorderRadius.circular(DS.rPill)),
              child: Text(role ?? '', style: DS.body(12, w: FontWeight.w800, c: DS.saffronDeep)),
            ),
          ]),
        ),
      ]);
}
