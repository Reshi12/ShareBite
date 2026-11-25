import 'package:flutter/material.dart';
import 'package:spoonshare/screens/ngo/volunteer/volunteer_views.dart';

class verifyVolunteer extends StatelessWidget {
  const verifyVolunteer({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) => const VolunteerList(
        title: 'Verify volunteers',
        verified: false,
        emptyTitle: 'No volunteer requests',
        emptyBody: 'New requests to join your NGO show up here.',
      );
}
