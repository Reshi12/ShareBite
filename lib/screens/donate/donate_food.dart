// ignore_for_file: use_build_context_synchronously

import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:spoonshare/l10n/app_localization.dart';
import 'package:spoonshare/models/users/user.dart';
import 'package:spoonshare/screens/donate/thank_you.dart';
import 'package:spoonshare/utils/ds.dart';
import 'package:spoonshare/utils/label_keys.dart';
import 'package:spoonshare/widgets/app_field.dart';
import 'package:spoonshare/widgets/auto_complete.dart';
import 'package:spoonshare/widgets/custom_text_field.dart';
import 'package:spoonshare/widgets/form_kit.dart';
import 'package:spoonshare/widgets/snackbar.dart';
import 'package:firebase_storage/firebase_storage.dart' as firebase_storage;
import 'package:uuid/uuid.dart';

class DonateFoodScreenContent extends StatefulWidget {
  const DonateFoodScreenContent({super.key});

  @override
  State<DonateFoodScreenContent> createState() => _DonateFoodScreenContentState();
}

class _DonateFoodScreenContentState extends State<DonateFoodScreenContent> {
  final _imageController = TextEditingController();
  final _pickuplocationController = TextEditingController();
  final _foodlifeController = TextEditingController();
  final _fooddescriptionController = TextEditingController();
  final _foodquantityController = TextEditingController();
  final _dateController = TextEditingController();
  final _toTimeController = TextEditingController();
  final _addressController = TextEditingController();

  File? _imageFile;
  String _selectedFoodType = '';
  double? _lat;
  double? _lng;
  bool _addressSelected = false;
  bool _busy = false;

  String tokenForSession = "12345";
  List<Map<String, dynamic>> listForPlaces = [];
  var uuid = const Uuid();

  Future<void> makeSuggestions(String input) async {
    try {
      var suggestions = await PlaceApi.getSuggestions(input);
      if (mounted) setState(() => listForPlaces = suggestions);
    } catch (_) {}
  }

  @override
  void initState() {
    super.initState();
    _addressController.addListener(onModify);
  }

  @override
  void dispose() {
    for (final c in [
      _imageController,
      _pickuplocationController,
      _foodlifeController,
      _fooddescriptionController,
      _foodquantityController,
      _dateController,
      _toTimeController,
      _addressController,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void onModify() {
    if (_addressSelected) return; // text was set by picking a suggestion
    if (tokenForSession.isEmpty) tokenForSession = uuid.v4();
    makeSuggestions(_addressController.text);
  }

  Future<void> handleListItemTap(int index) async {
    final placeId = listForPlaces[index]['place_id'];
    final placeDetails = await PlaceApi.getPlaceDetails(placeId);
    final selectedAddress = listForPlaces[index]['description'];
    setState(() {
      _addressSelected = true;
      _addressController.text = selectedAddress;
      _lat = placeDetails['geometry']['location']['lat'];
      _lng = placeDetails['geometry']['location']['lng'];
      listForPlaces = [];
    });
  }

  Future<void> pickFile() async {
    final x = await pickPhoto(context);
    if (x == null) return;
    setState(() {
      _imageFile = File(x.path);
      _imageController.text = x.path;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalization.of(context)!;
    final showList = _addressController.text.isNotEmpty && !_addressSelected && listForPlaces.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PhotoPicker(file: _imageFile, onTap: pickFile, hint: 'Add a photo of the food'),
        const SizedBox(height: DS.s20),
        CustomTextField(label: l.translate(LabelKey.pickupLocation)!, controller: _pickuplocationController),
        const SizedBox(height: DS.s16),
        AppField(
          label: l.translate(LabelKey.pickupAddress)!.replaceAll('*', '').trim(),
          required: true,
          controller: _addressController,
          icon: Icons.place_outlined,
          hint: 'Start typing, then pick from the list',
          onChanged: (_) {
            // Editing after a pick means the saved coordinates are stale.
            if (_addressSelected) setState(() => _addressSelected = false);
          },
          suffix: _addressSelected
              ? const Icon(Icons.check_circle_rounded, color: DS.leaf, size: 20)
              : null,
        ),
        if (showList)
          SuggestionList(
            items: listForPlaces.map((e) => '${e['description']}').toList(),
            onTap: (i) => handleListItemTap(i),
          ),
        const SizedBox(height: DS.s16),
        CustomTextField(label: l.translate(LabelKey.foodLife)!, controller: _foodlifeController, hint: 'e.g. 6 hours'),
        const SizedBox(height: DS.s16),
        CustomTextField(
            label: l.translate(LabelKey.foodDescription)!, controller: _fooddescriptionController, maxLines: 3),
        const SizedBox(height: DS.s16),
        CustomTextField(
          label: l.translate(LabelKey.foodQuantity)!,
          controller: _foodquantityController,
          keyboardType: TextInputType.number,
          hint: 'Number of meals',
        ),
        const SizedBox(height: DS.s16),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: PickerField(
              label: l.translate(LabelKey.pickupDate)!.replaceAll('*', '').trim(),
              required: true,
              controller: _dateController,
              icon: Icons.event_rounded,
              onTap: () async {
                final d = await pickDate(context);
                if (d != null) _dateController.text = fmtDate(d);
              },
            ),
          ),
          const SizedBox(width: DS.s12),
          Expanded(
            child: PickerField(
              label: l.translate(LabelKey.pickupTimeTill)!.replaceAll('*', '').trim(),
              required: true,
              controller: _toTimeController,
              icon: Icons.schedule_rounded,
              onTap: () async {
                final t = await pickTime(context);
                if (t != null) _toTimeController.text = fmtTime(t);
              },
            ),
          ),
        ]),
        const SizedBox(height: DS.s16),
        AppDropdown<String>(
          label: l.translate(LabelKey.foodType1)!.replaceAll('*', '').trim(),
          required: true,
          value: _selectedFoodType.isNotEmpty ? _selectedFoodType : null,
          hint: 'Select',
          onChanged: (v) => setState(() => _selectedFoodType = v ?? ''),
          items: [
            DropdownMenuItem(value: 'veg', child: Text(l.translate(LabelKey.foodVeg)!)),
            DropdownMenuItem(value: 'nonveg', child: Text(l.translate(LabelKey.foodNonVeg)!)),
            DropdownMenuItem(value: 'both', child: Text(l.translate(LabelKey.foodBoth)!)),
          ],
        ),
        SubmitBar(label: l.translate(LabelKey.submitButton)!, onPressed: submitFood, busy: _busy),
      ],
    );
  }

  Future<void> submitFood() async {
    final l = AppLocalization.of(context)!;
    if (_imageFile == null ||
        _selectedFoodType.isEmpty ||
        _pickuplocationController.text.trim().isEmpty ||
        _foodlifeController.text.trim().isEmpty ||
        _fooddescriptionController.text.trim().isEmpty ||
        _foodquantityController.text.trim().isEmpty ||
        _dateController.text.isEmpty ||
        _toTimeController.text.isEmpty) {
      showErrorSnackbar(context, l.translate(LabelKey.requiredFileds)!);
      return;
    }
    if (!_addressSelected || _lat == null || _lng == null) {
      showErrorSnackbar(context, 'Pick the pickup address from the suggestions so we can map it.');
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    try {
      final userId = FirebaseAuth.instance.currentUser!.uid;
      final fullName = UserProfile().getFullName();
      final imageUrl = await uploadImageToFirebaseStorage(_imageFile, userId);

      await FirebaseFirestore.instance.collection('food').doc('donatefood').collection('foodData').add({
        'userId': userId,
        'fullName': fullName,
        'pickup': _pickuplocationController.text,
        'address': _addressController.text,
        'image': imageUrl,
        'location': GeoPoint(_lat!, _lng!),
        'foodlife': _foodlifeController.text,
        'fooddescription': _fooddescriptionController.text,
        'foodquantity': _foodquantityController.text,
        'foodType': _selectedFoodType,
        'date': _dateController.text,
        'toTime': _toTimeController.text,
        'verified': false,
        'timestamp': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const ThankYouScreen()));
    } catch (_) {
      if (mounted) showErrorSnackbar(context, 'Could not submit. Check your connection and try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<String> uploadImageToFirebaseStorage(File? imageFile, String venue) async {
    if (imageFile == null) throw Exception('Image file is null');
    final ref = firebase_storage.FirebaseStorage.instance
        .ref()
        .child('food/donate_food/${venue}_${DateTime.now().millisecondsSinceEpoch}.jpg');
    await ref.putFile(imageFile);
    return ref.getDownloadURL();
  }
}

class DonateFoodScreen extends StatelessWidget {
  const DonateFoodScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalization.of(context)!;
    return FormPage(
      title: l.translate(LabelKey.donateFoodForm)!,
      subtitle: 'A verified NGO will collect this from you.',
      child: const DonateFoodScreenContent(),
    );
  }
}
