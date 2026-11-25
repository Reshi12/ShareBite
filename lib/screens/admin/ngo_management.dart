import 'package:flutter/material.dart';
import 'package:spoonshare/widgets/form_kit.dart';
import 'package:spoonshare/screens/admin/all_ngos.dart';
import 'package:spoonshare/screens/admin/verify_ngo.dart';
import 'package:spoonshare/screens/ngo/ngo_form.dart';

class NGOManageScreen extends StatelessWidget {
  const NGOManageScreen({Key? key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('NGO Management'), leading: const BackButton()),
      body: SingleChildScrollView(
        child: Container(
          width: MediaQuery.of(context).size.width,
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top,
          ),
          clipBehavior: Clip.antiAlias,
          decoration: const BoxDecoration(color: Colors.transparent),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              _buildVerifiedContent(context),
            ],
          ),
        ),
      ),
      
    );
  }

  Widget _buildVerifiedContent(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(14.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildCard(
              context: context,
              title: 'Verify NGO',
              description: 'Verify NGO for various activities.',
              icon: Icons.group_add,
              page: const verifyNGO(),
            ),
            const SizedBox(height: 16),
            _buildCard(
              context: context,
              title: 'Add NGO',
              description: 'Add new NGO to the list.',
              icon: Icons.people,
              page: const NGOFormScreen(),
            ),
            const SizedBox(height: 16),
            _buildCard(
              context: context,
              title: 'See All Verified NGO',
              description: 'View all verified NGO.',
              icon: Icons.people,
              page: const AllNGOScreen(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard({
    required String title,
    required String description,
    required IconData icon,
    required BuildContext context,
    required Widget page,
  }) =>
      NavCard(title: title, description: description, icon: icon, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => page)));
}
