// ignore_for_file: use_build_context_synchronously
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart' as firebase_storage;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spoonshare/l10n/app_localization.dart';
import 'package:spoonshare/models/users/user.dart';
import 'package:spoonshare/screens/home/home.dart';
import 'package:spoonshare/utils/ds.dart';
import 'package:spoonshare/utils/label_keys.dart';
import 'package:spoonshare/widgets/app_field.dart';
import 'package:spoonshare/widgets/auto_complete.dart';
import 'package:spoonshare/widgets/custom_text_field.dart';
import 'package:spoonshare/widgets/form_kit.dart';
import 'package:spoonshare/widgets/snackbar.dart';

class NGOFormScreen extends StatefulWidget {
  const NGOFormScreen({Key? key}) : super(key: key);

  @override
  NGOFormScreenState createState() => NGOFormScreenState();
}

class NGOFormScreenState extends State<NGOFormScreen> {
  final _ngoNameController = TextEditingController();
  final _ngoNoController = TextEditingController();
  final _mobileNoController = TextEditingController();
  final _emailController = TextEditingController();
  final _decripationController = TextEditingController();
  final _addressController = TextEditingController();
  final _linkedinController = TextEditingController();
  final _dateController = TextEditingController();

  String? _selectedType;
  DateTime? _selectedIncorporationDay;
  File? _imageFile;
  double? _lat;
  double? _lng;
  bool _addressSelected = false;
  bool _busy = false;
  List<Map<String, dynamic>> listForPlaces = [];

  @override
  void initState() {
    super.initState();
    _addressController.addListener(() {
      if (!_addressSelected) _suggest(_addressController.text);
    });
    fetchUserProfileData();
  }

  @override
  void dispose() {
    for (final c in [
      _ngoNameController,
      _ngoNoController,
      _mobileNoController,
      _emailController,
      _decripationController,
      _addressController,
      _linkedinController,
      _dateController,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> fetchUserProfileData() async {
    final p = UserProfile();
    await p.loadUserProfile();
    if (!mounted) return;
    setState(() {
      _mobileNoController.text = p.getContactNumber();
      _emailController.text = p.getEmail();
    });
  }

  Future<void> _suggest(String input) async {
    try {
      final s = await PlaceApi.getSuggestions(input);
      if (mounted) setState(() => listForPlaces = s);
    } catch (_) {}
  }

  Future<void> handleListItemTap(int index) async {
    final details = await PlaceApi.getPlaceDetails(listForPlaces[index]['place_id']);
    setState(() {
      _addressSelected = true;
      _addressController.text = listForPlaces[index]['description'];
      _lat = details['geometry']['location']['lat'];
      _lng = details['geometry']['location']['lng'];
      listForPlaces = [];
    });
  }

  Future<void> pickFile() async {
    final x = await pickPhoto(context);
    if (x != null) setState(() => _imageFile = File(x.path));
  }

  bool _validateFields() =>
      _imageFile != null &&
      _ngoNameController.text.trim().isNotEmpty &&
      _ngoNoController.text.trim().isNotEmpty &&
      _mobileNoController.text.trim().isNotEmpty &&
      _emailController.text.trim().isNotEmpty &&
      _selectedType != null &&
      _selectedIncorporationDay != null &&
      _decripationController.text.trim().isNotEmpty &&
      _addressController.text.trim().isNotEmpty &&
      _linkedinController.text.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalization.of(context)!;
    String clean(String k) => l.translate(k)!.replaceAll('*', '').trim();
    final showList = _addressController.text.isNotEmpty && !_addressSelected && listForPlaces.isNotEmpty;

    return FormPage(
      title: l.translate(LabelKey.ngoForm)!,
      subtitle: 'Register your organisation. We verify every NGO before it can receive donations.',
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        PhotoPicker(file: _imageFile, onTap: pickFile, hint: 'Add your NGO logo'),
        const SizedBox(height: DS.s20),
        CustomTextField(label: l.translate(LabelKey.ngoName)!, controller: _ngoNameController),
        const SizedBox(height: DS.s16),
        CustomTextField(label: l.translate(LabelKey.ngoNo)!, controller: _ngoNoController),
        const SizedBox(height: DS.s16),
        AppField(
          label: clean(LabelKey.ngoMobileNo),
          required: true,
          controller: _mobileNoController,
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
          label: clean(LabelKey.ngoType),
          required: true,
          value: _selectedType,
          hint: 'Select',
          onChanged: (v) => setState(() => _selectedType = v),
          items: [
            l.translate(LabelKey.ngoFoodDonation)!,
            l.translate(LabelKey.ngoCharity)!,
            l.translate(LabelKey.ngoNotSay)!,
          ].map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
        ),
        const SizedBox(height: DS.s16),
        PickerField(
          label: clean(LabelKey.incorporationDate),
          required: true,
          controller: _dateController,
          icon: Icons.event_rounded,
          onTap: () async {
            final d = await showDatePicker(
              context: context,
              initialDate: _selectedIncorporationDay ?? DateTime.now(),
              firstDate: DateTime(1900),
              lastDate: DateTime.now(),
            );
            if (d != null) {
              setState(() => _selectedIncorporationDay = d);
              _dateController.text = DateFormat('d MMM yyyy').format(d);
            }
          },
        ),
        const SizedBox(height: DS.s16),
        CustomTextField(label: l.translate(LabelKey.description)!, controller: _decripationController, maxLines: 3),
        const SizedBox(height: DS.s16),
        AppField(
          label: clean(LabelKey.address),
          required: true,
          controller: _addressController,
          icon: Icons.place_outlined,
          hint: 'Start typing, then pick from the list',
          onChanged: (_) {
            if (_addressSelected) setState(() => _addressSelected = false);
          },
          suffix: _addressSelected ? const Icon(Icons.check_circle_rounded, color: DS.leaf, size: 20) : null,
        ),
        if (showList)
          SuggestionList(
            items: listForPlaces.map((e) => '${e['description']}').toList(),
            onTap: (i) => handleListItemTap(i),
          ),
        const SizedBox(height: DS.s16),
        CustomTextField(label: l.translate(LabelKey.linkedInInstagramLinks)!, controller: _linkedinController),
        SubmitBar(label: l.translate(LabelKey.submitButton)!, onPressed: _submitForm, busy: _busy),
      ]),
    );
  }

  Future<String> uploadImageToFirebaseStorage(File? imageFile, String name) async {
    if (imageFile == null) throw Exception('Image file is null');
    final ref = firebase_storage.FirebaseStorage.instance
        .ref()
        .child('ngo/${name.replaceAll(RegExp(r'[^A-Za-z0-9]'), '_')}_${DateTime.now().millisecondsSinceEpoch}.jpg');
    await ref.putFile(imageFile);
    return ref.getDownloadURL();
  }

  Future<void> _submitForm() async {
    if (!_validateFields()) {
      showErrorSnackbar(context, 'Please fill all the required fields, including the logo.');
      return;
    }
    if (!_addressSelected || _lat == null || _lng == null) {
      showErrorSnackbar(context, 'Pick the address from the suggestions so we can show it on the map.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    try {
      final imageUrl = await uploadImageToFirebaseStorage(_imageFile, _ngoNameController.text);

      await FirebaseFirestore.instance.collection('ngos').add({
        'ngoName': _ngoNameController.text.trim(),
        'ngoNo': _ngoNoController.text.trim(),
        'mobileNo': _mobileNoController.text.trim(),
        'email': _emailController.text.trim(),
        'ngoImage': imageUrl,
        'type': _selectedType,
        'incorporationDay': _selectedIncorporationDay,
        'description': _decripationController.text.trim(),
        'address': _addressController.text,
        'location': GeoPoint(_lat!, _lng!),
        'linkedin': _linkedinController.text.trim(),
        'verified': false,
      });

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('organisation', _ngoNameController.text.trim());
      await prefs.setString('role', 'NGO');

      final userId = FirebaseAuth.instance.currentUser!.uid;
      await FirebaseFirestore.instance.collection('users').doc(userId).update({
        'organisation': _ngoNameController.text.trim(),
        'role': 'NGO',
      });

      if (!mounted) return;
      showSuccessSnackbar(context, 'Submitted. We will get back to you soon.');
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
        (_) => false,
      );
    } catch (_) {
      if (mounted) showErrorSnackbar(context, 'Could not submit. Check your connection and try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}
