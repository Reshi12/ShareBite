import 'package:flutter/material.dart';
import 'package:spoonshare/screens/donate/donate_food.dart';
import 'package:spoonshare/screens/donate/share_food.dart';
import 'package:spoonshare/screens/donate/share_water.dart';
import 'package:spoonshare/screens/profile/my_activity.dart';
import 'package:spoonshare/utils/ds.dart';
import 'package:spoonshare/widgets/form_kit.dart';

class VolunteerHomeScreen extends StatelessWidget {
  const VolunteerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Widget card(String t, String d, IconData i, Widget page) => NavCard(
          title: t,
          description: d,
          icon: i,
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
        );
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(DS.s20, DS.s32, DS.s20, 110),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const DashHeader(title: null, role: 'Volunteer'),
          const SizedBox(height: DS.s8),
          Text('Thanks for helping food reach people who need it.', style: DS.body(14, c: DS.inkSoft)),
          const SizedBox(height: DS.s24),
          card('Share surplus food', 'Post food that others nearby can collect.', Icons.restaurant_rounded, const ShareFoodScreen()),
          card('Donate to an NGO', 'Send a donation to a verified NGO.', Icons.volunteer_activism_rounded, const DonateFoodScreen()),
          card('Share water', 'Mark a drinking-water spot on the map.', Icons.water_drop_rounded, const ShareWaterScreen()),
          card('My requests', 'Track food you asked to collect.', Icons.shopping_bag_outlined, const MyRequestsScreen()),
          card('My posts', 'See and manage what you have shared.', Icons.inventory_2_outlined, const MyPostsScreen()),
        ]),
      ),
    );
  }
}
