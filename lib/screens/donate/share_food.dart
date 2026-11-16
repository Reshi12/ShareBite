// ignore_for_file: use_build_context_synchronously

import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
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

class ShareFoodScreenContent extends StatefulWidget {
  const ShareFoodScreenContent({super.key});

  @override
  State<ShareFoodScreenContent> createState() => _ShareFoodScreenContentState();
}

class _ShareFoodScreenContentState extends State<ShareFoodScreenContent> {
  final _imageController = TextEditingController();
  final _venueController = TextEditingController();
  final _addressController = TextEditingController();
  final _communityController = TextEditingController();
  final _dateController = TextEditingController();
  final _timeController = TextEditingController();
  final _toDateController = TextEditingController();
  final _toTimeController = TextEditingController();

  File? _imageFile;
  String _selectedFoodType = '';
  bool _isActive = false;
  double? _lat;
  double? _lng;
  bool _addressSelected = false;
  bool _busy = false;

  List<Map<String, dynamic>> listForPlaces = [];
  var uuid = const Uuid();

  Future<void> makeSuggestions(String input) async {
    try {
      final suggestions = await PlaceApi.getSuggestions(input);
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
      _venueController,
      _addressController,
      _communityController,
      _dateController,
      _timeController,
      _toDateController,
      _toTimeController,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void onModify() {
    if (_addressSelected) return;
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

  Widget _datePicker(String label, TextEditingController c) => PickerField(
        label: label,
        required: true,
        controller: c,
        icon: Icons.event_rounded,
        onTap: () async {
          final d = await pickDate(context);
          if (d != null) c.text = fmtDate(d);
        },
      );

  Widget _timePicker(String label, TextEditingController c) => PickerField(
        label: label,
        required: true,
        controller: c,
        icon: Icons.schedule_rounded,
        onTap: () async {
          final t = await pickTime(context);
          if (t != null) c.text = fmtTime(t);
        },
      );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalization.of(context)!;
    String clean(String k) => l.translate(k)!.replaceAll('*', '').trim();
    final showList = _addressController.text.isNotEmpty && !_addressSelected && listForPlaces.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PhotoPicker(file: _imageFile, onTap: pickFile, hint: 'Add a photo of the meal'),
        const SizedBox(height: DS.s20),
        CustomTextField(label: l.translate(LabelKey.venueShareFoodForm)!, controller: _venueController),
        const SizedBox(height: DS.s16),
        AppField(
          label: clean(LabelKey.enterAddress),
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
        CustomTextField(label: l.translate(LabelKey.forwhom)!, controller: _communityController),
        const SizedBox(height: DS.s24),
        Text('When is it available?', style: DS.display(18, w: FontWeight.w700)),
        const SizedBox(height: DS.s12),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: _datePicker('From date', _dateController)),
          const SizedBox(width: DS.s12),
          Expanded(child: _timePicker('From time', _timeController)),
        ]),
        const SizedBox(height: DS.s16),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: _datePicker('To date', _toDateController)),
          const SizedBox(width: DS.s12),
          Expanded(child: _timePicker('To time', _toTimeController)),
        ]),
        const SizedBox(height: DS.s16),
        AppDropdown<String>(
          label: clean(LabelKey.foodType1),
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
        const SizedBox(height: DS.s16),
        Container(
          padding: const EdgeInsets.fromLTRB(DS.s16, DS.s4, DS.s8, DS.s4),
          decoration: BoxDecoration(
            color: DS.surface,
            borderRadius: BorderRadius.circular(DS.rMd),
            border: Border.all(color: DS.line),
          ),
          child: SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('Served every day', style: DS.body(15, w: FontWeight.w700)),
            subtitle: Text('Shows under "Daily active" and never expires.', style: DS.body(12, c: DS.inkSoft)),
            value: _isActive,
            onChanged: (v) => setState(() => _isActive = v),
          ),
        ),
        SubmitBar(label: l.translate(LabelKey.submitButton)!, onPressed: submitFood, busy: _busy),
      ],
    );
  }

  Future<void> submitFood() async {
    if (_imageFile == null ||
        _selectedFoodType.isEmpty ||
        _venueController.text.trim().isEmpty ||
        _addressController.text.trim().isEmpty ||
        _communityController.text.trim().isEmpty ||
        _dateController.text.isEmpty ||
        _timeController.text.isEmpty ||
        _toDateController.text.isEmpty ||
        _toTimeController.text.isEmpty) {
      showErrorSnackbar(context, 'Please fill all required fields.');
      return;
    }
    if (!_addressSelected || _lat == null || _lng == null) {
      showErrorSnackbar(context, 'Pick the address from the suggestions so we can show it on the map.');
      return;
    }
    // End must come after start, otherwise the post would be "past" on arrival.
    final f = DateFormat('yyyy-MM-dd hh:mm a', 'en_US');
    try {
      final from = f.parse('${_dateController.text} ${_timeController.text}');
      final to = f.parse('${_toDateController.text} ${_toTimeController.text}');
      if (!to.isAfter(from)) {
        showErrorSnackbar(context, 'The end time must be after the start time.');
        return;
      }
    } catch (_) {}

    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    try {
      final userId = FirebaseAuth.instance.currentUser!.uid;
      final fullName = UserProfile().getFullName();
      final imageUrl = await uploadImageToFirebaseStorage(_imageFile, userId);

      await FirebaseFirestore.instance.collection('food').doc('sharedfood').collection('foodData').add({
        'userId': userId,
        'fullName': fullName,
        'imageUrl': imageUrl,
        'venue': _venueController.text.trim(),
        'address': _addressController.text,
        'location': GeoPoint(_lat!, _lng!),
        'community': _communityController.text.trim(),
        'foodType': _selectedFoodType,
        'date': _dateController.text,
        'time': _timeController.text,
        'toDate': _toDateController.text,
        'toTime': _toTimeController.text,
        'dailyActive': _isActive,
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

  Future<String> uploadImageToFirebaseStorage(File? imageFile, String userId) async {
    if (imageFile == null) throw Exception('Image file is null');
    final ref = firebase_storage.FirebaseStorage.instance
        .ref()
        .child('food/share_food/${userId}_${DateTime.now().millisecondsSinceEpoch}.jpg');
    await ref.putFile(imageFile);
    return ref.getDownloadURL();
  }
}

class ShareFoodScreen extends StatelessWidget {
  const ShareFoodScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalization.of(context)!;
    return FormPage(
      title: l.translate(LabelKey.shareFreeFoodForm)!,
      subtitle: 'List a free meal so people nearby can find it. An NGO verifies it first.',
      child: const ShareFoodScreenContent(),
    );
  }
}
