import 'package:flutter/material.dart';
import 'package:spoonshare/widgets/form_kit.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:spoonshare/models/users/user.dart';
import 'package:spoonshare/screens/admin/ngo_management.dart';
import 'package:spoonshare/screens/admin/verify_donated_food.dart';
import 'package:spoonshare/screens/admin/verify_recycle_food.dart';
import 'package:spoonshare/screens/admin/verify_shared_food.dart';
import 'package:spoonshare/screens/profile/user_profile.dart';
import 'package:spoonshare/widgets/snackbar.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({Key? key}) : super(key: key);

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  String? fullName;
  String? email;
  String? contactNumber;
  String? role;
  String? organization;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchUserProfile();
  }

  Future<void> fetchUserProfile() async {
    try {
      final userProfile = UserProfile(); // Initialize here
      await userProfile.loadUserProfile();
      role = userProfile.getRole();
      fullName = userProfile.getFullName();
      email = userProfile.getEmail();
      contactNumber = userProfile.getContactNumber();
      organization = userProfile.getOrganisation();
    } catch (e) {
      if (mounted) {
        showErrorSnackbar(context, 'Error fetching user profile: $e');
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildVerifiedContent(),
    );
  }

  Widget _buildVerifiedContent() {
    return SingleChildScrollView(
      child: Container(
        padding: EdgeInsets.fromLTRB(20, 16 + MediaQuery.of(context).padding.top, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 32),
            DashHeader(title: organization, role: role),
            const SizedBox(height: 14),
            Container(
              width: MediaQuery.of(context).size.width,
              decoration: ShapeDecoration(
                shape: RoundedRectangleBorder(
                  side: BorderSide(
                    width: 1,
                    color: Colors.black.withOpacity(0.1),
                  ),
                  borderRadius:
                      BorderRadius.circular(15), // Added border radius
                ),
              ),
            ),
            const SizedBox(height: 32),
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
              title: 'Verify Recycle Food',
              description: 'Verify Recycle food items for recycling.',
              icon: Icons.recycling,
              page: const VerifyRecycleFood(),
            ),
            const SizedBox(height: 16),
            _buildCard(
              context: context,
              title: 'NGO Management',
              description: 'Manage NGO for various activities.',
              icon: Icons.group,
              page: const NGOManageScreen(),
            ),
            const SizedBox(height: 16),
            _buildCard(
              context: context,
              title: 'Admin Information Management',
              description: 'Manage Admin information and profile.',
              icon: Icons.business,
              page: UserProfileScreen(
                name: fullName ?? '',
                role: 'Admin',
              ),
            ),
          ],
        ),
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
