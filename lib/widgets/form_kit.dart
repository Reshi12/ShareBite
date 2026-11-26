import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:spoonshare/models/users/user.dart';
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
  return ImagePicker().pickImage(source: source, imageQuality: 55, maxWidth: 800);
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
            Text('Hello, ${(title == null || title!.trim().isEmpty) ? (UserProfile().getFullName().isEmpty ? 'there' : UserProfile().getFullName().split(' ').first) : title}', maxLines: 1, overflow: TextOverflow.ellipsis, style: DS.display(26)),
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

/// Friendly empty state for review / list screens.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.title, this.body, this.icon = Icons.inbox_rounded});
  final String title;
  final String? body;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(DS.s32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 84,
              height: 84,
              decoration: const BoxDecoration(color: DS.saffronTint, shape: BoxShape.circle),
              child: Icon(icon, size: 40, color: DS.saffronDeep),
            ),
            const SizedBox(height: DS.s20),
            Text(title, textAlign: TextAlign.center, style: DS.display(22, w: FontWeight.w700)),
            if (body != null) ...[
              const SizedBox(height: DS.s8),
              Text(body!, textAlign: TextAlign.center, style: DS.body(14, c: DS.inkSoft)),
            ],
          ]),
        ),
      );
}

/// Uploads [file] to Firebase Storage at [path]. Returns null when storage is
/// unreachable or slow (the SDK otherwise retries for ten minutes), so forms can
/// carry on without the photo instead of hanging on a spinner.
Future<String?> uploadPhoto(File file, String path) async {
  final url = await _uploadToStorage(file, path);
  return url ?? await _inlinePhoto(file);
}

/// Fallback when Firebase Storage is unavailable (not enabled on the project,
/// offline, ...): keep the already-downsized photo inside the Firestore document
/// as a data URL so every user still sees it. Skipped if it would not fit.
Future<String?> _inlinePhoto(File file) async {
  try {
    final bytes = await file.readAsBytes();
    if (bytes.length > 600 * 1024) return null; // Firestore docs cap at 1 MiB
    return 'data:image/jpeg;base64,${base64Encode(bytes)}';
  } catch (_) {
    return null;
  }
}

final _inlineCache = <String, Uint8List>{};

/// Image source for a stored photo: http(s) URL or inline data URL.
bool isPhotoUrl(Object? url) {
  final u = '${url ?? ''}';
  return u.startsWith('http') || u.startsWith('data:image');
}

ImageProvider photoProvider(String u, {int? cacheWidth}) {
  ImageProvider base;
  if (u.startsWith('data:image')) {
    base = MemoryImage(_inlineCache.putIfAbsent(u, () => base64Decode(u.substring(u.indexOf(',') + 1))));
  } else {
    base = NetworkImage(u);
  }
  return cacheWidth == null ? base : ResizeImage(base, width: cacheWidth);
}

Future<String?> _uploadToStorage(File file, String path) async {
  final ref = FirebaseStorage.instance.ref().child(path);
  final task = ref.putFile(file);
  try {
    await task.timeout(const Duration(seconds: 20));
    return await ref.getDownloadURL();
  } on TimeoutException {
    // Fire and forget: cancelling a task the SDK is stuck retrying can itself throw.
    task.cancel().then((_) {}, onError: (_) {});
    return null;
  } catch (e) {
    debugPrint('uploadPhoto failed: $e');
    return null;
  }
}

const photoSkippedNotice = 'Posted without the photo. Photo storage is not available right now.';

const _noImage = Color(0xFFFFF1D6);

/// ImageProvider that never throws on an empty URL (posts can exist without a photo).
ImageProvider safeImage(Object? url) {
  final u = '${url ?? ''}';
  return isPhotoUrl(u) ? photoProvider(u) : MemoryImage(_transparentPixel);
}

final _transparentPixel = Uint8List.fromList(const [
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52,
  0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01, 0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4,
  0x89, 0x00, 0x00, 0x00, 0x0D, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0xF8, 0xFF, 0xFF, 0x3F,
  0x00, 0x05, 0xFE, 0x02, 0xFE, 0xA7, 0x35, 0x81, 0x84, 0x00, 0x00, 0x00, 0x00, 0x49, 0x45, 0x4E,
  0x44, 0xAE, 0x42, 0x60, 0x82,
]);

/// Network image with a tidy placeholder for missing or broken URLs.
Widget netImage(Object? url, {double? height, double? width, BoxFit fit = BoxFit.cover}) {
  final u = '${url ?? ''}';
  Widget placeholder() => Container(
        height: height,
        width: width,
        color: _noImage,
        alignment: Alignment.center,
        child: const Icon(Icons.restaurant_rounded, size: 40, color: DS.saffronDeep),
      );
  if (!isPhotoUrl(u)) return placeholder();
  return Image(image: photoProvider(u), height: height, width: width, fit: fit, errorBuilder: (_, __, ___) => placeholder());
}
