// ignore_for_file: use_build_context_synchronously
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:spoonshare/l10n/app_localization.dart';
import 'package:spoonshare/models/users/user.dart';
import 'package:spoonshare/utils/ds.dart';
import 'package:spoonshare/utils/label_keys.dart';
import 'package:spoonshare/widgets/app_field.dart';
import 'package:spoonshare/widgets/custom_text_field.dart';
import 'package:spoonshare/widgets/form_kit.dart';
import 'package:spoonshare/widgets/snackbar.dart';

class NGO {
  final String ngoname;
  final String description;

  NGO(this.ngoname, this.description);

  @override
  String toString() => ngoname;
}

class VolunteerFormScreen extends StatefulWidget {
  const VolunteerFormScreen({Key? key}) : super(key: key);

  @override
  State<VolunteerFormScreen> createState() => _VolunteerFormScreenState();
}

class _VolunteerFormScreenState extends State<VolunteerFormScreen> {
  final _fullNameController = TextEditingController();
  final _mobileNoController = TextEditingController();
  final _emailController = TextEditingController();
  final _occupationController = TextEditingController();
  final _addressController = TextEditingController();
  final _linkedinController = TextEditingController();
  final _birthdayController = TextEditingController();

  List<NGO> _ngos = [];
  String? _selectedGender;
  DateTime? _selectedBirthday;
  NGO? _selectedNGO;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    fetchNGOData();
    fetchUserProfileData();
  }

  @override
  void dispose() {
    for (final c in [
      _fullNameController,
      _mobileNoController,
      _emailController,
      _occupationController,
      _addressController,
      _linkedinController,
      _birthdayController,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> fetchNGOData() async {
    try {
      final snap = await FirebaseFirestore.instance.collection('ngos').get();
      final ngos = snap.docs.map((d) => NGO('${d.data()['ngoName'] ?? ''}', '${d.data()['description'] ?? ''}')).where((n) => n.ngoname.isNotEmpty).toList();
      if (mounted) setState(() => _ngos = ngos);
    } catch (_) {
      // Leave the list empty; the field simply offers no suggestions.
    }
  }

  Future<void> fetchUserProfileData() async {
    final p = UserProfile();
    await p.loadUserProfile();
    if (!mounted) return;
    setState(() {
      _fullNameController.text = p.getFullName();
      _mobileNoController.text = p.getContactNumber();
      _emailController.text = p.getEmail();
    });
  }

  bool _validateFields() =>
      _fullNameController.text.trim().isNotEmpty &&
      _mobileNoController.text.trim().isNotEmpty &&
      _emailController.text.trim().isNotEmpty &&
      _selectedGender != null &&
      _selectedBirthday != null &&
      (_occupationController.text.trim().isNotEmpty || _addressController.text.trim().isNotEmpty) &&
      _selectedNGO != null;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalization.of(context)!;
    String clean(String k) => l.translate(k)!.replaceAll('*', '').trim();

    return FormPage(
      title: l.translate(LabelKey.volunteerForm)!,
      subtitle: 'Tell us a little about you. The NGO you pick will review your request.',
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        CustomTextField(label: l.translate(LabelKey.fullName)!, controller: _fullNameController),
        const SizedBox(height: DS.s16),
        AppField(
          label: clean(LabelKey.mobileNo),
          controller: _mobileNoController,
          required: true,
          icon: Icons.call_outlined,
          keyboardType: TextInputType.phone,
          maxLength: 10,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        ),
        const SizedBox(height: DS.s16),
        CustomTextField(
          label: l.translate(LabelKey.emailAddress)!,
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: DS.s16),
        AppDropdown<String>(
          label: clean(LabelKey.selectGender),
          required: true,
          value: _selectedGender,
          hint: 'Select',
          onChanged: (v) => setState(() => _selectedGender = v),
          items: [
            l.translate(LabelKey.genderMale)!,
            l.translate(LabelKey.genderfemale)!,
            l.translate(LabelKey.genderNotSay)!,
          ].map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
        ),
        const SizedBox(height: DS.s16),
        PickerField(
          label: clean(LabelKey.birthday),
          required: true,
          controller: _birthdayController,
          icon: Icons.cake_outlined,
          onTap: () async {
            final d = await showDatePicker(
              context: context,
              initialDate: _selectedBirthday ?? DateTime(DateTime.now().year - 25),
              firstDate: DateTime(1930),
              lastDate: DateTime.now(),
            );
            if (d != null) {
              setState(() => _selectedBirthday = d);
              _birthdayController.text = DateFormat('d MMM yyyy').format(d);
            }
          },
        ),
        const SizedBox(height: DS.s16),
        CustomTextField(label: l.translate(LabelKey.occupation)!, controller: _occupationController),
        const SizedBox(height: DS.s16),
        CustomTextField(label: l.translate(LabelKey.address)!, controller: _addressController, maxLines: 2),
        const SizedBox(height: DS.s16),
        CustomTextField(label: l.translate(LabelKey.linkedInInstagramLinks)!, controller: _linkedinController),
        const SizedBox(height: DS.s16),
        _ngoPicker(clean(LabelKey.selectNgo)),
        SubmitBar(label: l.translate(LabelKey.submitButton)!, onPressed: _submitForm, busy: _busy),
      ]),
    );
  }

  Widget _ngoPicker(String label) => Autocomplete<NGO>(
        optionsBuilder: (v) => _ngos.where((n) => n.ngoname.toLowerCase().contains(v.text.toLowerCase())),
        onSelected: (v) => setState(() => _selectedNGO = v),
        fieldViewBuilder: (context, ctl, focus, _) => AppField(
          label: label,
          required: true,
          controller: ctl,
          focusNode: focus,
          icon: Icons.apartment_rounded,
          hint: 'Search NGOs',
          onChanged: (_) {
            // Typing again invalidates an earlier pick.
            if (_selectedNGO != null && ctl.text != _selectedNGO!.ngoname) {
              setState(() => _selectedNGO = null);
            }
          },
          suffix: _selectedNGO != null ? const Icon(Icons.check_circle_rounded, color: DS.leaf, size: 20) : null,
        ),
        optionsViewBuilder: (context, onSelected, options) => Align(
          alignment: Alignment.topLeft,
          child: Material(
            elevation: 6,
            borderRadius: BorderRadius.circular(DS.rMd),
            clipBehavior: Clip.antiAlias,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: 240, maxWidth: MediaQuery.of(context).size.width - 40),
              child: ListView.separated(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                itemCount: options.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (_, i) {
                  final o = options.elementAt(i);
                  return ListTile(
                    title: Text(o.ngoname, style: DS.body(14, w: FontWeight.w700)),
                    subtitle: Text(o.description, maxLines: 2, overflow: TextOverflow.ellipsis),
                    onTap: () => onSelected(o),
                  );
                },
              ),
            ),
          ),
        ),
      );

  Future<void> _submitForm() async {
    final l = AppLocalization.of(context)!;
    if (!_validateFields()) {
      showErrorSnackbar(context, l.translate(LabelKey.allFieldsRequired)!);
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    try {
      await FirebaseFirestore.instance.collection('volunteers').add({
        'fullName': _fullNameController.text.trim(),
        'mobileNo': _mobileNoController.text.trim(),
        'email': _emailController.text.trim(),
        'gender': _selectedGender,
        'birthday': _selectedBirthday,
        'occupation': _occupationController.text.trim(),
        'address': _addressController.text.trim(),
        'linkedin': _linkedinController.text.trim(),
        'ngo': _selectedNGO!.ngoname,
        'verified': false,
      });
      if (!mounted) return;
      showSuccessSnackbar(context, l.translate(LabelKey.formSubmittedSuccessfully)!);
      Navigator.pop(context);
    } catch (_) {
      if (mounted) showErrorSnackbar(context, 'Could not submit. Check your connection and try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}
