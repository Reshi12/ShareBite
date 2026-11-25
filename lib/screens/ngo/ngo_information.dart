// ignore_for_file: use_build_context_synchronously
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:spoonshare/models/users/user.dart';
import 'package:spoonshare/widgets/app_field.dart';
import 'package:spoonshare/widgets/form_kit.dart';
import 'package:spoonshare/widgets/snackbar.dart';

/// Edit the signed-in NGO's public profile.
class NGOProfileScreen extends StatefulWidget {
  const NGOProfileScreen({Key? key}) : super(key: key);

  @override
  NGOProfileScreenState createState() => NGOProfileScreenState();
}

class NGOProfileScreenState extends State<NGOProfileScreen> {
  static const _types = ['Food Donation', 'Charity', 'Prefer not to say'];
  final _name = TextEditingController();
  final _mobile = TextEditingController();
  final _email = TextEditingController();
  final _about = TextEditingController();
  final _address = TextEditingController();
  final _links = TextEditingController();
  final _date = TextEditingController();
  String? _type;
  String _imageUrl = '';
  DateTime? _founded;
  File? _photo;
  DocumentReference? _ref;
  bool _loading = true;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    for (final c in [_name, _mobile, _email, _about, _address, _links, _date]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final p = UserProfile();
      await p.loadUserProfile();
      _name.text = p.getOrganisation();
      final q = await FirebaseFirestore.instance.collection('ngos').where('ngoName', isEqualTo: p.getOrganisation()).limit(1).get();
      if (q.docs.isNotEmpty) {
        final d = q.docs.first.data();
        _ref = q.docs.first.reference;
        _mobile.text = '${d['mobileNo'] ?? ''}';
        _email.text = '${d['email'] ?? ''}';
        _about.text = '${d['description'] ?? ''}';
        _address.text = '${d['address'] ?? ''}';
        _links.text = '${d['linkedin'] ?? ''}';
        _imageUrl = '${d['ngoImage'] ?? ''}';
        final t = '${d['type'] ?? ''}';
        _type = _types.contains(t) ? t : null;
        final f = d['incorporationDay'];
        if (f is Timestamp) _setDate(f.toDate());
      }
    } catch (e) {
      debugPrint('ngo profile load failed: $e');
    }
    if (mounted) setState(() => _loading = false);
  }

  void _setDate(DateTime d) {
    _founded = d;
    _date.text = DateFormat('d MMM yyyy', 'en_US').format(d);
  }

  Future<void> _pick() async {
    final x = await pickPhoto(context);
    if (x != null) setState(() => _photo = File(x.path));
  }

  String? _problem() {
    if (_ref == null) return 'No NGO is linked to this account yet.';
    if (_mobile.text.trim().length < 10) return 'Enter a valid mobile number.';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(_email.text.trim())) return 'Enter a valid email address.';
    if (_type == null) return 'Choose the type of NGO.';
    if (_founded == null) return 'Choose the incorporation date.';
    if (_about.text.trim().isEmpty) return 'Add a short description.';
    if (_address.text.trim().isEmpty) return 'Add the NGO address.';
    return null;
  }

  Future<void> _save() async {
    final problem = _problem();
    if (problem != null) {
      showErrorSnackbar(context, problem);
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    try {
      var url = _imageUrl;
      if (_photo != null) {
        final up = await uploadPhoto(_photo!, 'ngo/${_name.text.trim()}.jpg');
        if (up == null) {
          if (mounted) showErrorSnackbar(context, photoSkippedNotice);
        } else {
          url = up;
        }
      }
      // Verification status is left to admins; editing a profile must not change it.
      await _ref!.update({
        'mobileNo': _mobile.text.trim(),
        'email': _email.text.trim(),
        'ngoImage': url,
        'type': _type,
        'incorporationDay': _founded,
        'description': _about.text.trim(),
        'address': _address.text.trim(),
        'linkedin': _links.text.trim(),
      });
      if (!mounted) return;
      showSuccessSnackbar(context, 'NGO profile updated.');
      Navigator.pop(context);
    } catch (e) {
      debugPrint('ngo profile save failed: $e');
      if (mounted) showErrorSnackbar(context, 'Could not save. Check your connection and try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(appBar: AppBar(title: const Text('NGO profile')), body: const Center(child: CircularProgressIndicator()));
    }
    return FormPage(
      title: 'NGO profile',
      subtitle: 'Keep your details current so donors can trust and reach you.',
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        PhotoPicker(file: _photo, onTap: _pick, hint: _imageUrl.isEmpty ? 'Add your NGO logo' : 'Change your NGO logo'),
        const SizedBox(height: _gap),
        AppField(label: 'NGO name', controller: _name, readOnly: true, icon: Icons.apartment_rounded),
        const SizedBox(height: _gap),
        AppField(
          label: 'Mobile number',
          controller: _mobile,
          required: true,
          icon: Icons.call_outlined,
          keyboardType: TextInputType.phone,
          maxLength: 10,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        ),
        const SizedBox(height: _gap),
        AppField(label: 'Email', controller: _email, required: true, icon: Icons.mail_outline_rounded, keyboardType: TextInputType.emailAddress),
        const SizedBox(height: _gap),
        AppDropdown<String>(
          label: 'Type',
          required: true,
          value: _type,
          hint: 'Select',
          onChanged: (v) => setState(() => _type = v),
          items: _types.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
        ),
        const SizedBox(height: _gap),
        PickerField(
          label: 'Incorporation date',
          required: true,
          controller: _date,
          icon: Icons.event_rounded,
          onTap: () async {
            final d = await showDatePicker(
              context: context,
              initialDate: _founded ?? DateTime.now(),
              firstDate: DateTime(1900),
              lastDate: DateTime.now(),
            );
            if (d != null) setState(() => _setDate(d));
          },
        ),
        const SizedBox(height: _gap),
        AppField(label: 'About the NGO', controller: _about, required: true, maxLines: 4),
        const SizedBox(height: _gap),
        AppField(label: 'Address', controller: _address, required: true, icon: Icons.place_outlined, maxLines: 2),
        const SizedBox(height: _gap),
        AppField(label: 'Website or social link', controller: _links, icon: Icons.link_rounded, keyboardType: TextInputType.url),
        SubmitBar(label: 'Save changes', onPressed: _save, busy: _busy),
      ]),
    );
  }
}

const double _gap = 16;
