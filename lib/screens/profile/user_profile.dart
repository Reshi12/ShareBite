// ignore_for_file: use_build_context_synchronously
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spoonshare/l10n/app_localization.dart';
import 'package:spoonshare/models/users/user.dart';
import 'package:spoonshare/screens/profile/my_activity.dart';
import 'package:spoonshare/screens/profile/settings_page.dart';
import 'package:spoonshare/screens/volunteer/volunteer_form.dart';
import 'package:spoonshare/services/auth.dart';
import 'package:spoonshare/utils/ds.dart';
import 'package:spoonshare/utils/label_keys.dart';
import 'package:spoonshare/widgets/app_field.dart';
import 'package:spoonshare/widgets/form_kit.dart';
import 'package:spoonshare/widgets/language_menu.dart';
import 'package:spoonshare/widgets/snackbar.dart';

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({
    Key? key,
    required this.name,
    required this.role,
  }) : super(key: key);

  final String name;
  final String role;

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  bool isEditing = false;
  bool _saving = false;
  bool _uploading = false;
  final AuthService authService = AuthService();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final contactController = TextEditingController();
  final orgController = TextEditingController();
  final roleController = TextEditingController();
  final profileImageController = TextEditingController();

  // Snapshot taken when editing starts, so Cancel can restore it.
  String _name0 = '', _contact0 = '';

  @override
  void initState() {
    super.initState();
    loadUserProfileData();
  }

  Future<void> loadUserProfileData() async {
    final userProfile = UserProfile();
    await userProfile.loadUserProfile();
    if (!mounted) return;
    setState(() {
      nameController.text = widget.name;
      emailController.text = userProfile.getEmail();
      contactController.text = userProfile.getContactNumber();
      orgController.text = userProfile.getOrganisation();
      roleController.text = userProfile.getRole();
      profileImageController.text = userProfile.getProfileImageUrl();
    });
  }

  @override
  void dispose() {
    for (final c in [
      nameController,
      emailController,
      contactController,
      orgController,
      roleController,
      profileImageController
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _startEdit() {
    _name0 = nameController.text;
    _contact0 = contactController.text;
    setState(() => isEditing = true);
  }

  void _cancelEdit() {
    nameController.text = _name0;
    contactController.text = _contact0;
    setState(() => isEditing = false);
  }

  Future<void> _save() async {
    final l = AppLocalization.of(context)!;
    if (nameController.text.trim().isEmpty) {
      showErrorSnackbar(context, l.tr('nameEmptyErr', 'Name cannot be empty.'));
      return;
    }
    if (contactController.text.trim().length < 10) {
      showErrorSnackbar(context, l.tr('contactDigitsErr', 'Enter a 10-digit contact number.'));
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    final ok = await updateUserProfile();
    if (!mounted) return;
    setState(() {
      _saving = false;
      if (ok) isEditing = false;
    });
    if (ok) showSuccessSnackbar(context, l.tr('profileUpdatedMsg', 'Profile updated.'));
  }

  Future<void> _confirmLogout() async {
    final l = AppLocalization.of(context)!;
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.tr('logOutConfirmTitle', 'Log out?')),
        content: Text(l.tr('logOutConfirmMsg', 'You will need to sign in again to see free food near you.')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.tr('stayBtn', 'Stay'), style: DS.body(14, w: FontWeight.w700, c: DS.inkSoft)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.tr('logOutBtn', 'Log out'), style: DS.body(14, w: FontWeight.w800, c: DS.chili)),
          ),
        ],
      ),
    );
    if (yes == true && mounted) authService.signOut(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalization.of(context)!;
    final img = profileImageController.text;
    // The seeded default avatar URL is an HTML page, not an image: treat as none.
    final hasImg = img.isNotEmpty && !img.contains('github.com');
    final initials = nameController.text.trim().isEmpty
        ? '?'
        : nameController.text.trim().split(RegExp(r'\s+')).take(2).map((w) => w[0].toUpperCase()).join();

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(DS.s20, DS.s8, DS.s20, 110),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Expanded(child: Text(l.tr('profileTitle', 'Profile'), style: DS.display(30))),
              _iconBtn(Icons.settings_outlined, l.tr('settingsTitle', 'Settings'), () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => SettingPage()));
              }),
            ]),
            const SizedBox(height: DS.s20),
            Center(
              child: Column(children: [
                Stack(clipBehavior: Clip.none, children: [
                  Container(
                    width: 108,
                    height: 108,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: DS.saffronTint,
                      border: Border.all(color: DS.surface, width: 4),
                      boxShadow: DS.lift,
                      image: hasImg ? DecorationImage(image: photoProvider(img), fit: BoxFit.cover) : null,
                    ),
                    alignment: Alignment.center,
                    child: hasImg
                        ? null
                        : Text(initials, style: DS.display(38, c: DS.saffronDeep)),
                  ),
                  Positioned(
                    right: -2,
                    bottom: -2,
                    child: Semantics(
                      button: true,
                      label: 'Change photo',
                      child: Material(
                        color: DS.saffron,
                        shape: const CircleBorder(side: BorderSide(color: DS.surface, width: 3)),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: _uploading ? null : pickFile,
                          child: SizedBox(
                            width: 40,
                            height: 40,
                            child: _uploading
                                ? const Padding(
                                    padding: EdgeInsets.all(10),
                                    child: CircularProgressIndicator(strokeWidth: 2.5, color: DS.ink),
                                  )
                                : const Icon(Icons.photo_camera_rounded, size: 20, color: DS.ink),
                          ),
                        ),
                      ),
                    ),
                  ),
                ]),
                const SizedBox(height: DS.s16),
                Text(nameController.text, style: DS.display(26)),
                const SizedBox(height: DS.s8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: DS.s12, vertical: 6),
                  decoration: BoxDecoration(color: DS.saffronTint, borderRadius: BorderRadius.circular(DS.rPill)),
                  child: Text(widget.role, style: DS.body(12, w: FontWeight.w800, c: DS.saffronDeep)),
                ),
              ]),
            ),
            const SizedBox(height: DS.s24),
            _card(
              title: l.tr(LabelKey.profileInformation, 'Personal Information'),
              action: isEditing
                  ? null
                  : TextButton.icon(
                      onPressed: _startEdit,
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      label: Text(l.tr('editBtn', 'Edit')),
                    ),
              children: isEditing
                  ? [
                      AppField(
                          label: l.tr(LabelKey.fullName, 'Full Name'),
                          controller: nameController,
                          icon: Icons.person_outline_rounded),
                      const SizedBox(height: DS.s16),
                      AppField(
                        label: l.tr(LabelKey.emailId, 'Email'),
                        controller: emailController,
                        icon: Icons.mail_outline_rounded,
                        readOnly: true, // login identity; changing it needs re-verification
                        suffix: const Icon(Icons.lock_outline_rounded, size: 18, color: DS.inkSoft),
                      ),
                      const SizedBox(height: DS.s16),
                      AppField(
                        label: l.tr(LabelKey.contactNumber, 'Contact Number'),
                        controller: contactController,
                        icon: Icons.call_outlined,
                        keyboardType: TextInputType.phone,
                        maxLength: 10,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        textInputAction: TextInputAction.done,
                      ),
                      const SizedBox(height: DS.s20),
                      Row(children: [
                        Expanded(
                          child: OutlinedButton(
                              onPressed: _saving ? null : _cancelEdit,
                              child: Text(l.tr('cancelBtn', 'Cancel'))),
                        ),
                        const SizedBox(width: DS.s12),
                        Expanded(
                          flex: 2,
                          child: BusyButton(
                              label: l.tr('saveChangesBtn', 'Save changes'),
                              onPressed: _save,
                              busy: _saving),
                        ),
                      ]),
                    ]
                  : [
                      _row(Icons.person_outline_rounded, l.tr(LabelKey.fullName, 'Full Name'), nameController.text),
                      _row(Icons.mail_outline_rounded, l.tr(LabelKey.emailId, 'Email'), emailController.text),
                      _row(Icons.call_outlined, l.tr(LabelKey.contact, 'Contact'), contactController.text, last: true),
                    ],
            ),
            const SizedBox(height: DS.s16),
            _card(
              title: l.tr('languageLabel', 'Language'),
              children: [
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(color: DS.saffronTint, borderRadius: BorderRadius.circular(DS.rSm)),
                      child: const Icon(Icons.translate_rounded, size: 18, color: DS.saffronDeep),
                    ),
                    const SizedBox(width: DS.s12),
                    Expanded(
                      child: Text(l.tr('changeAppLanguage', 'Change app language'),
                          style: DS.body(14, w: FontWeight.w700)),
                    ),
                    const LanguageMenu(),
                  ],
                ),
              ],
            ),
            const SizedBox(height: DS.s16),
            _card(
              title: l.tr(LabelKey.organisationInformation, 'Organisation Information'),
              children: [
                _row(Icons.apartment_rounded, l.tr(LabelKey.organisation, 'Organisation'),
                    orgController.text.isEmpty ? l.tr('notAdded', 'Not added') : orgController.text),
                _row(Icons.badge_outlined, l.tr(LabelKey.roleProfile, 'Role'), roleController.text, last: true),
              ],
            ),
            const SizedBox(height: DS.s16),
            _card(
              title: l.tr('yourActivity', 'Your activity'),
              children: [
                _link(Icons.front_hand_outlined, l.tr('myRequests', 'My requests'),
                    l.tr('myRequestsSub', 'Meals you asked for'),
                    () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MyRequestsScreen()))),
                const SizedBox(height: DS.s12),
                _link(Icons.restaurant_outlined, l.tr('myPosts', 'My posts'),
                    l.tr('myPostsSub', 'Meals you shared and their requests'),
                    () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MyPostsScreen()))),
              ],
            ),
            if (widget.role == 'Individual') ...[
              const SizedBox(height: DS.s16),
              _volunteerCard(l),
            ],
            const SizedBox(height: DS.s24),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _confirmLogout,
                icon: const Icon(Icons.logout_rounded, size: 20),
                label: Text(l.tr('logOutBtn', 'Log out')),
                style: OutlinedButton.styleFrom(foregroundColor: DS.chili, side: const BorderSide(color: DS.line)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _link(IconData icon, String title, String sub, VoidCallback onTap) => InkWell(
        borderRadius: BorderRadius.circular(DS.rMd),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: DS.s4),
          child: Row(children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: DS.saffronTint, borderRadius: BorderRadius.circular(DS.rSm)),
              child: Icon(icon, color: DS.saffronDeep),
            ),
            const SizedBox(width: DS.s12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: DS.body(15, w: FontWeight.w800)),
                Text(sub, style: DS.body(12, c: DS.inkSoft)),
              ]),
            ),
            const Icon(Icons.chevron_right_rounded, color: DS.inkSoft),
          ]),
        ),
      );

  Widget _iconBtn(IconData icon, String label, VoidCallback onTap) => Semantics(
        button: true,
        label: label,
        child: Material(
          color: DS.surface,
          shape: const CircleBorder(side: BorderSide(color: DS.line)),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(width: 44, height: 44, child: Icon(icon, color: DS.ink)),
          ),
        ),
      );

  Widget _card({required String title, required List<Widget> children, Widget? action}) => Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(DS.s20, DS.s16, DS.s20, DS.s20),
        decoration: BoxDecoration(
          color: DS.surface,
          borderRadius: BorderRadius.circular(DS.rLg),
          boxShadow: DS.lift,
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(title, style: DS.display(18, w: FontWeight.w700))),
            if (action != null) action,
          ]),
          const SizedBox(height: DS.s12),
          ...children,
        ]),
      );

  Widget _row(IconData icon, String label, String value, {bool last = false}) => Padding(
        padding: EdgeInsets.only(bottom: last ? 0 : DS.s16),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: DS.saffronTint, borderRadius: BorderRadius.circular(DS.rSm)),
            child: Icon(icon, size: 18, color: DS.saffronDeep),
          ),
          const SizedBox(width: DS.s12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label, style: DS.body(12, w: FontWeight.w600, c: DS.inkSoft)),
              const SizedBox(height: 2),
              Text(value.isEmpty ? '—' : value, style: DS.body(15, w: FontWeight.w700)),
            ]),
          ),
        ]),
      );

  Widget _volunteerCard(AppLocalization l) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(DS.s20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(DS.rLg),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFB02E), Color(0xFFF08A00)],
          ),
        ),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l.tr('helpDeliverMeals', 'Help deliver meals'), style: DS.display(20)),
              const SizedBox(height: DS.s4),
              Text(l.tr('helpDeliverMealsSub', 'Join as a volunteer and pick up surplus food for NGOs.'),
                  style: DS.body(13, w: FontWeight.w600, c: DS.ink.withValues(alpha: 0.82))),
              const SizedBox(height: DS.s12),
              FilledButton(
                onPressed: () => Navigator.push(
                    context, MaterialPageRoute(builder: (_) => const VolunteerFormScreen())),
                style: FilledButton.styleFrom(
                  backgroundColor: DS.ink,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(0, 44),
                  padding: const EdgeInsets.symmetric(horizontal: DS.s20),
                ),
                child: Text(l.tr(LabelKey.becomeVolunteer, 'Become A Volunteer')),
              ),
            ]),
          ),
          const SizedBox(width: DS.s12),
          Icon(Icons.volunteer_activism_rounded, size: 64, color: Colors.white.withValues(alpha: 0.4)),
        ]),
      );

  // ---------------------------------------------------------------- data ----

  Future<void> pickFile() async {
    final androidInfo = await DeviceInfoPlugin().androidInfo;
    final Map<Permission, PermissionStatus> status = androidInfo.version.sdkInt <= 32
        ? await [Permission.storage].request()
        : await [Permission.photos, Permission.notification].request();

    final allAccepted = status.values.every((s) => s == PermissionStatus.granted);
    if (!allAccepted) {
      showErrorSnackbar(context, 'Allow photo access to change your picture.');
      return;
    }
    final XFile? picked = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 50, maxWidth: 480);
    if (picked == null) return;

    setState(() => _uploading = true);
    try {
      final userId = FirebaseAuth.instance.currentUser!.uid;
      final url = await uploadPhoto(File(picked.path), 'users/profileImages/profile_$userId.jpg') ?? '';
      if (url.isEmpty) {
        showErrorSnackbar(context, 'Could not upload the photo. Try again.');
        return;
      }
      await updateProfileImage(url);
      showSuccessSnackbar(context, 'Profile photo updated.');
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<String> uploadImageToFirebaseStorage(File imageFile, String userId) async {
    try {
      final ref = FirebaseStorage.instance.ref().child('users/profileImages/profile_$userId.jpg');
      await ref.putFile(imageFile);
      return await ref.getDownloadURL();
    } catch (_) {
      return '';
    }
  }

  Future<void> updateProfileImage(String imageUrl) async {
    try {
      setState(() => profileImageController.text = imageUrl);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('profileImageUrl', imageUrl);
      final userId = FirebaseAuth.instance.currentUser!.uid;
      await FirebaseFirestore.instance.collection('users').doc(userId).update({'profileImageUrl': imageUrl});
    } catch (_) {
      showErrorSnackbar(context, 'Could not save your new photo.');
    }
  }

  Future<bool> updateUserProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('fullName', nameController.text.trim());
      await prefs.setString('contactNumber', contactController.text.trim());
      final userId = FirebaseAuth.instance.currentUser!.uid;
      await FirebaseFirestore.instance.collection('users').doc(userId).update({
        'fullName': nameController.text.trim(),
        'contactNumber': contactController.text.trim(),
      });
      return true;
    } catch (_) {
      showErrorSnackbar(context, 'Could not save your changes. Check your connection.');
      return false;
    }
  }
}
