import 'package:flutter/material.dart';
import 'package:spoonshare/screens/admin/ngo_views.dart';

class verifyNGO extends StatelessWidget {
  const verifyNGO({super.key});

  @override
  Widget build(BuildContext context) => const NgoList(
        title: 'Verify NGO',
        verified: false,
        emptyTitle: 'No NGOs waiting',
        emptyBody: 'New NGO registrations show up here for approval.',
      );
}
