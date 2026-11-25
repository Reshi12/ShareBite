import 'package:flutter/material.dart';
import 'package:spoonshare/screens/admin/ngo_views.dart';

class AllNGOScreen extends StatelessWidget {
  const AllNGOScreen({super.key});

  @override
  Widget build(BuildContext context) => const NgoList(
        title: 'Verified NGOs',
        verified: true,
        emptyTitle: 'No verified NGOs yet',
        emptyBody: 'Approved NGOs are listed here.',
      );
}
