// ignore_for_file: use_build_context_synchronously
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:spoonshare/models/users/user.dart';
import 'package:spoonshare/screens/donate/thank_you.dart';
import 'package:spoonshare/screens/recycle/recycle_data.dart';
import 'package:spoonshare/utils/ds.dart';
import 'package:spoonshare/widgets/address_picker.dart';
import 'package:spoonshare/widgets/app_field.dart';
import 'package:spoonshare/widgets/form_kit.dart';
import 'package:spoonshare/widgets/snackbar.dart';

/// Request a pickup for anything recyclable, not just food.
class RecyclePickupScreen extends StatefulWidget {
  const RecyclePickupScreen({super.key});

  @override
  State<RecyclePickupScreen> createState() => _RecyclePickupScreenState();
}

class _RecyclePickupScreenState extends State<RecyclePickupScreen> {
  final _selected = <String>{};
  final _notes = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _date = TextEditingController();
  String? _weight;
  String? _slot;
  DateTime? _day;
  File? _photo;
  PickedPlace? _place;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final p = UserProfile();
    p.loadUserProfile().then((_) {
      if (mounted && _phone.text.isEmpty) setState(() => _phone.text = p.getContactNumber());
    });
  }

  @override
  void dispose() {
    for (final c in [_notes, _phone, _address, _date]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final x = await pickPhoto(context);
    if (x != null) setState(() => _photo = File(x.path));
  }

  String? _problem() {
    if (_selected.isEmpty) return 'Choose at least one thing to recycle.';
    if (_weight == null) return 'Pick an approximate quantity.';
    if (_selected.contains('other') && _notes.text.trim().isEmpty) return 'Describe the item in the notes.';
    if (_place == null) return 'Choose your pickup address in Bengaluru.';
    if (_phone.text.trim().length < 10) return 'Enter a 10-digit phone number so we can reach you.';
    if (_day == null) return 'Choose a pickup date.';
    if (_slot == null) return 'Choose a time slot.';
    return null;
  }

  Future<void> _submit() async {
    final problem = _problem();
    if (problem != null) {
      showErrorSnackbar(context, problem);
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      var imageUrl = '';
      if (_photo != null) {
        imageUrl = await uploadPhoto(_photo!, 'recycle/${uid}_${DateTime.now().millisecondsSinceEpoch}.jpg') ?? '';
        if (imageUrl.isEmpty && mounted) showErrorSnackbar(context, photoSkippedNotice);
      }
      await recycleRequests().add({
        'userId': uid,
        'fullName': UserProfile().getFullName(),
        'phone': _phone.text.trim(),
        'categories': _selected.toList(),
        'weight': _weight,
        'notes': _notes.text.trim(),
        'imageUrl': imageUrl,
        'address': _place!.address,
        'location': GeoPoint(_place!.lat, _place!.lng),
        'date': DateFormat('yyyy-MM-dd', 'en_US').format(_day!),
        'slot': _slot,
        'status': RecycleStatus.pending,
        'timestamp': FieldValue.serverTimestamp(),
      });
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const ThankYouScreen()));
    } catch (e) {
      debugPrint('submit failed: $e');
      if (mounted) showErrorSnackbar(context, 'Could not send the request. Check your connection and try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FormPage(
      title: 'Request a pickup',
      subtitle: 'Tell us what you have and when. We will collect it from your door.',
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('What are you recycling?', style: DS.display(18, w: FontWeight.w700)),
        const SizedBox(height: 4),
        Text('Pick everything that applies.', style: DS.body(13, c: DS.inkSoft)),
        const SizedBox(height: DS.s12),
        Wrap(
          spacing: DS.s8,
          runSpacing: DS.s8,
          children: recycleCategories.map(_chip).toList(),
        ),
        const SizedBox(height: DS.s20),
        AppDropdown<String>(
          label: 'Approximate quantity',
          required: true,
          value: _weight,
          hint: 'Select',
          onChanged: (v) => setState(() => _weight = v),
          items: recycleWeights.map((w) => DropdownMenuItem(value: w, child: Text(w))).toList(),
        ),
        const SizedBox(height: DS.s16),
        AppField(
          label: 'Notes',
          controller: _notes,
          maxLines: 3,
          hint: 'e.g. 3 bags of newspapers and an old TV',
          required: _selected.contains('other'),
        ),
        const SizedBox(height: DS.s16),
        PhotoPicker(file: _photo, onTap: _pickPhoto, hint: 'Add a photo (optional)'),
        const SizedBox(height: DS.s24),
        Text('Where should we collect it?', style: DS.display(18, w: FontWeight.w700)),
        const SizedBox(height: DS.s12),
        AddressPicker(
          label: 'Pickup address',
          controller: _address,
          onPicked: (p) => setState(() => _place = p),
        ),
        const SizedBox(height: DS.s16),
        AppField(
          label: 'Phone number',
          controller: _phone,
          required: true,
          icon: Icons.call_outlined,
          keyboardType: TextInputType.phone,
          maxLength: 10,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        ),
        const SizedBox(height: DS.s24),
        Text('When?', style: DS.display(18, w: FontWeight.w700)),
        const SizedBox(height: DS.s12),
        PickerField(
          label: 'Pickup date',
          required: true,
          controller: _date,
          icon: Icons.event_rounded,
          onTap: () async {
            final d = await pickDate(context);
            if (d != null) {
              setState(() => _day = d);
              _date.text = DateFormat('EEE, d MMM yyyy').format(d);
            }
          },
        ),
        const SizedBox(height: DS.s16),
        AppDropdown<String>(
          label: 'Time slot',
          required: true,
          value: _slot,
          hint: 'Select',
          onChanged: (v) => setState(() => _slot = v),
          items: recycleSlots.map((w) => DropdownMenuItem(value: w, child: Text(w))).toList(),
        ),
        SubmitBar(label: 'Request pickup', onPressed: _submit, busy: _busy),
      ]),
    );
  }

  Widget _chip(RecycleCategory c) {
    final on = _selected.contains(c.id);
    return Semantics(
      selected: on,
      button: true,
      label: c.label,
      child: Material(
        color: on ? DS.leaf : DS.surface,
        shape: StadiumBorder(side: BorderSide(color: on ? DS.leaf : DS.line, width: 1.5)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: () => setState(() => on ? _selected.remove(c.id) : _selected.add(c.id)),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(on ? Icons.check_rounded : c.icon, size: 18, color: on ? Colors.white : DS.leaf),
              const SizedBox(width: 8),
              Text(c.label, style: DS.body(13, w: FontWeight.w700, c: on ? Colors.white : DS.ink, h: 1.1)),
            ]),
          ),
        ),
      ),
    );
  }
}
