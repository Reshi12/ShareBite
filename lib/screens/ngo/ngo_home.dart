// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:spoonshare/utils/ds.dart';
import 'package:spoonshare/widgets/form_kit.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spoonshare/screens/ngo/ngo_information.dart';
import 'package:spoonshare/screens/ngo/verify_donated_food.dart';
import 'package:spoonshare/screens/ngo/verify_shared_food.dart';
import 'package:spoonshare/screens/ngo/volunteer_management.dart';
import 'package:spoonshare/widgets/snackbar.dart';

class NGOHomeScreen extends StatefulWidget {
  const NGOHomeScreen({Key? key}) : super(key: key);

  @override
  State<NGOHomeScreen> createState() => _NGOHomeScreenState();
}

class _NGOHomeScreenState extends State<NGOHomeScreen> {
  String? organization;
  String? role;
  bool isLoading = true;
  bool isVerified = false;
  Map<String, dynamic>? ngoData;

  @override
  void initState() {
    super.initState();
    fetchOrganization();
  }

  Future<void> fetchOrganization() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      organization = prefs.getString('organisation');
      role = prefs.getString('role');
      if (organization != null) {
        await checkVerificationStatus(organization!);
        if (!isVerified) {
          await fetchNGOData(organization!);
        }
      }
    } catch (e) {
      showErrorSnackbar(context, 'Error fetching organization: $e');
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> checkVerificationStatus(String organization) async {
    try {
      CollectionReference<Map<String, dynamic>> ngosCollection =
          FirebaseFirestore.instance.collection('ngos');

      QuerySnapshot<Map<String, dynamic>> querySnapshot =
          await ngosCollection.where('ngoName', isEqualTo: organization).get();

      if (querySnapshot.docs.isNotEmpty) {
        isVerified = querySnapshot.docs.first['verified'] ?? false;
      }
    } catch (e) {
      showErrorSnackbar(context, "Error checking verification status: $e");
    }
  }

  Future<void> fetchNGOData(String organization) async {
    try {
      CollectionReference<Map<String, dynamic>> ngosCollection =
          FirebaseFirestore.instance.collection('ngos');

      QuerySnapshot<Map<String, dynamic>> querySnapshot =
          await ngosCollection.where('ngoName', isEqualTo: organization).get();

      if (querySnapshot.docs.isNotEmpty) {
        ngoData = querySnapshot.docs.first.data();
      }
    } catch (e) {
      showErrorSnackbar(context, "Error fetching NGO data: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: isLoading
          ? const Center(child: CircularProgressIndicator(
            color: const Color(0xFFF59E0B),
          ))
          : isVerified
              ? SingleChildScrollView(
                  child: _buildVerifiedContent(),
                )
              : _buildUnverifiedContent(),
      
    );
  }

  Widget _buildVerifiedContent() {
    return Center(
      child: Container(
        padding: EdgeInsets.fromLTRB(20, 16 + MediaQuery.of(context).padding.top, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 32),
            DashHeader(title: organization, role: role),
            const SizedBox(height: 24),
            _buildCard(
              context: context,
              title: 'Verify Shared Free Food',
              description: 'Verify shared free food items from donors.',
              icon: Icons.fastfood,
              page: const VerifySharedFood(),
            ),
            const SizedBox(height: 16),
            _buildCard(
              context: context,
              title: 'Verify Donated Free Food',
              description: 'Verify donated free food items from contributors.',
              icon: Icons.volunteer_activism,
              page: const VerifyDonatedFood(),
            ),
            const SizedBox(height: 16),
            _buildCard(
              context: context,
              title: 'Volunteer Management',
              description: 'Manage volunteers for various activities.',
              icon: Icons.group,
              page: const VolunteerManageScreen(),
            ),
            const SizedBox(height: 16),
            _buildCard(
              context: context,
              title: 'NGO Information Management',
              description: 'Manage NGO information and profile.',
              icon: Icons.business,
              page: const NGOProfileScreen(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUnverifiedContent() {
    final d = ngoData;
    final rows = <(IconData, String, String)>[
      (Icons.call_outlined, 'Mobile', '${d?['mobileNo'] ?? ''}'),
      (Icons.mail_outline_rounded, 'Email', '${d?['email'] ?? ''}'),
      (Icons.info_outline_rounded, 'About', '${d?['description'] ?? ''}'),
      (Icons.place_outlined, 'Address', '${d?['address'] ?? ''}'),
      (Icons.link_rounded, 'Link', '${d?['linkedin'] ?? ''}'),
    ].where((r) => r.$3.trim().isNotEmpty).toList();
    final linked = d != null;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(DS.s20, DS.s32, DS.s20, 110),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          DashHeader(title: organization, role: role),
          const SizedBox(height: DS.s20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(DS.s16),
            decoration: BoxDecoration(color: DS.saffronTint, borderRadius: BorderRadius.circular(DS.rLg)),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Icon(Icons.hourglass_top_rounded, color: DS.saffronDeep),
              const SizedBox(width: DS.s12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(linked ? 'Waiting for verification' : 'No NGO linked yet', style: DS.body(15, w: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text(
                    linked
                        ? 'An admin will review your NGO soon. Tools unlock once you are verified.'
                        : 'Your account is not linked to an NGO. Register one from the Join tab, or ask an admin to link it.',
                    style: DS.body(13, c: DS.inkSoft),
                  ),
                ]),
              ),
            ]),
          ),
          if (rows.isNotEmpty) ...[
            const SizedBox(height: DS.s16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(DS.s16),
              decoration: BoxDecoration(color: DS.surface, borderRadius: BorderRadius.circular(DS.rLg), boxShadow: DS.lift),
              child: Column(
                children: rows
                    .map((r) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Icon(r.$1, size: 20, color: DS.saffronDeep),
                            const SizedBox(width: DS.s12),
                            Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(r.$2, style: DS.body(12, w: FontWeight.w600, c: DS.inkSoft)),
                                Text(r.$3, style: DS.body(14, w: FontWeight.w700)),
                              ]),
                            ),
                          ]),
                        ))
                    .toList(),
              ),
            ),
          ],
        ]),
      ),
    );
  }
}

Widget _buildCard({
  required String title,
  required String description,
  required IconData icon,
  required BuildContext context, // Add context parameter
  required Widget page, // Add page parameter
}) =>
      NavCard(title: title, description: description, icon: icon, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => page)));
