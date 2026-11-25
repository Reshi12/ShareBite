import 'package:flutter/material.dart';
import 'package:spoonshare/screens/ngo/volunteer/volunteer_views.dart';

class allVolunteer extends StatelessWidget {
  const allVolunteer({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) => const VolunteerList(
        title: 'All volunteers',
        verified: true,
        emptyTitle: 'No volunteers yet',
        emptyBody: 'Approved volunteers will appear here.',
      );
}
