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

class ShareWaterScreenContent extends StatefulWidget {
  const ShareWaterScreenContent({super.key});

  @override
  State<ShareWaterScreenContent> createState() => _ShareWaterScreenContentState();
}

class _ShareWaterScreenContentState extends State<ShareWaterScreenContent> {
  final _venueController = TextEditingController();
  final _addressController = TextEditingController();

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
  }

  @override
  void dispose() {
    _venueController.dispose();
    _addressController.dispose();
    super.dispose();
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

  @override
  Widget build(BuildContext context) {
    final l = AppLocalization.of(context)!;
    final showList = _addressController.text.isNotEmpty && !_addressSelected && listForPlaces.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PhotoPicker(file: _imageFile, onTap: pickFile, hint: 'Add a photo of the water stall'),
        const SizedBox(height: DS.s20),
        CustomTextField(label: l.translate(LabelKey.venueShareFoodForm)!, controller: _venueController),
        const SizedBox(height: DS.s16),
        AppField(
          label: l.translate(LabelKey.enterAddress)!.replaceAll('*', '').trim(),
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
        SubmitBar(label: l.translate(LabelKey.submitButton)!, onPressed: submit, busy: _busy),
      ],
    );
  }

  Future<void> submit() async {
    if (_imageFile == null || _venueController.text.trim().isEmpty || _addressController.text.trim().isEmpty) {
      showErrorSnackbar(context, 'Please fill all required fields.');
      return;
    }
    if (!_addressSelected || _lat == null || _lng == null) {
      showErrorSnackbar(context, 'Pick the address from the suggestions so we can show it on the map.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    try {
      final userId = FirebaseAuth.instance.currentUser!.uid;
      final ref = firebase_storage.FirebaseStorage.instance
          .ref()
          .child('water/share_water/${userId}_${DateTime.now().millisecondsSinceEpoch}.jpg');
      await ref.putFile(_imageFile!);
      final imageUrl = await ref.getDownloadURL();

      await FirebaseFirestore.instance.collection('water').doc('sharedWater').collection('waterData').add({
        'userId': userId,
        'fullName': UserProfile().getFullName(),
        'imageUrl': imageUrl,
        'venue': _venueController.text.trim(),
        'address': _addressController.text,
        'location': GeoPoint(_lat!, _lng!),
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
}

class ShareWaterScreen extends StatelessWidget {
  const ShareWaterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalization.of(context)!;
    return FormPage(
      title: l.translate(LabelKey.shareWaterForm)!,
      subtitle: 'Add a place where anyone can get free drinking water.',
      child: const ShareWaterScreenContent(),
    );
  }
}
