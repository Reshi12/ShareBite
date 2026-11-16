import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:spoonshare/constants/app_constants.dart';
import 'package:spoonshare/screens/admin/admin_home.dart';
import 'package:spoonshare/screens/dashboard/dashboard_page.dart';
import 'package:spoonshare/screens/donate/donate_page.dart';
import 'package:spoonshare/screens/home/home_page.dart';
import 'package:spoonshare/screens/ngo/ngo_home.dart';
import 'package:spoonshare/screens/recycle/recycle.dart';
import 'package:spoonshare/screens/profile/user_profile.dart';
import 'package:spoonshare/screens/volunteer/volunteer_home.dart';
import 'package:spoonshare/widgets/app_exit_dialog.dart';
import 'package:spoonshare/utils/ds.dart';
import 'package:spoonshare/widgets/maps_widget.dart';

import 'bloc/main_bottom_nav_bloc.dart';

class MainBottomNav extends StatefulWidget {
  final String name;
  final String role;

  const MainBottomNav({Key? key, required this.name, required this.role})
      : super(key: key);

  @override
  _MainBottomNavState createState() => _MainBottomNavState();
}

class _MainBottomNavState extends State<MainBottomNav>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool isDonatePageActive = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _goTo(int index) {
    context.read<MainBottomNavBloc>().add(ChangeTabEvent(index: index));
    _tabController.index = index;
  }

  List<Widget> _buildScreens() {
    return [
      HomePage(name: widget.name, role: widget.role, onDonate: () => _goTo(2)),
      navigateToRoleScreen(context),
      DonatePage(),
      const RecycleScreen(),
      UserProfileScreen(name: widget.name, role: widget.role),
    ];
  }

  Widget navigateToRoleScreen(BuildContext context) {
    switch (widget.role) {
      case 'Volunteer':
        return const VolunteerHomeScreen();
      case 'NGO':
        return const NGOHomeScreen();
      case 'Admin':
        return const AdminHomeScreen();
      case 'Individual':
        return DashboardPage();
      default:
        return DashboardPage();
    }
  }

  List<BottomNavigationBarItem> _navBarsItems() {
    final bool isIndividual = widget.role == 'Individual';

    return [
      BottomNavigationBarItem(
        icon: SvgPicture.asset(
          _tabController.index == 0
              ? BottomBarIcons.home_filled
              : BottomBarIcons.home,
          width: 24,
          height: 24,
          color: _tabController.index == 0 ? AppColors.basePrimaryColor : null,
        ),
        label: "Home",
      ),
      BottomNavigationBarItem(
        icon: SvgPicture.asset(
          _tabController.index == 1
              ? isIndividual
                  ? BottomBarIcons.joined_filled
                  : BottomBarIcons.dashboard_filled
              : isIndividual
                  ? BottomBarIcons.join
                  : BottomBarIcons.dashboard,
          width: 24,
          height: 24,
          color: _tabController.index == 1 ? AppColors.basePrimaryColor : null,
        ),
        label: isIndividual ? "Join" : "Dashboard",
      ),
      BottomNavigationBarItem(
        icon: SvgPicture.asset(
          _tabController.index == 2
              ? BottomBarIcons.donate_filled
              : BottomBarIcons.donate,
          width: 24,
          height: 24,
        ),
        label: "Donate",
      ),
      BottomNavigationBarItem(
        icon: SvgPicture.asset(
          _tabController.index == 3
              ? BottomBarIcons.recycle_filled
              : BottomBarIcons.recycle,
          width: 24,
          height: 24,
          color: _tabController.index == 3 ? AppColors.kGreenColor : null,
        ),
        label: "Recycle",
      ),
      BottomNavigationBarItem(
        icon: SvgPicture.asset(
          _tabController.index == 4
              ? BottomBarIcons.profile_filled
              : BottomBarIcons.profile,
          width: 24,
          height: 24,
          color: _tabController.index == 4 ? AppColors.basePrimaryColor : null,
        ),
        label: "Profile",
      ),
    ];
  }

  Widget _bar() {
    final individual = widget.role == 'Individual';
    final items = <(IconData, IconData, String)>[
      (Icons.home_outlined, Icons.home_rounded, 'Home'),
      (individual ? Icons.groups_outlined : Icons.dashboard_outlined,
          individual ? Icons.groups_rounded : Icons.dashboard_rounded, individual ? 'Join' : 'Dashboard'),
      (Icons.volunteer_activism_outlined, Icons.volunteer_activism_rounded, 'Donate'),
      (Icons.recycling_rounded, Icons.recycling_rounded, 'Recycle'),
      (Icons.person_outline_rounded, Icons.person_rounded, 'Profile'),
    ];
    return Container(
      decoration: const BoxDecoration(
        color: DS.surface,
        border: Border(top: BorderSide(color: DS.line)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
          child: Row(
            children: List.generate(items.length, (i) {
              final on = _tabController.index == i;
              final it = items[i];
              return Expanded(
                child: Semantics(
                  button: true,
                  selected: on,
                  label: it.$3,
                  child: InkWell(
                    onTap: () => _goTo(i),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          curve: Curves.easeOut,
                          width: 52,
                          height: 30,
                          decoration: BoxDecoration(
                            color: on ? DS.saffronTint : Colors.transparent,
                            borderRadius: BorderRadius.circular(DS.rPill),
                          ),
                          child: Icon(on ? it.$2 : it.$1, size: 24, color: on ? DS.saffronDeep : DS.inkSoft),
                        ),
                        const SizedBox(height: 2),
                        Text(it.$3,
                            style: DS.body(11, w: on ? FontWeight.w800 : FontWeight.w600, c: on ? DS.ink : DS.inkSoft, h: 1.2)),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<MainBottomNavBloc, MainBottomNavState>(
      listener: (context, state) {
        // TODO: implement listener
      },
      builder: (context, state) {
        return PopScope(
          canPop: false,
          onPopInvoked: (willPop) async {
            if (willPop) return;
            if (_tabController.index == 0) {
              return await showDialog(
                  context: context,
                  builder: (context) {
                    return ExitConfirmationDialog();
                  });
            } else {
              context.read<MainBottomNavBloc>().add(ChangeTabEvent(index: 0));
              _tabController.index = 0;
            }
            return;
          },
          child: Scaffold(
            body: IndexedStack(
              index: _tabController.index,
              children: _buildScreens(),
            ),
            bottomNavigationBar: _bar(),
            floatingActionButton: _tabController.index == 0
                ? FloatingActionButton.extended(
                    onPressed: () {
                      Navigator.push(context,
                          MaterialPageRoute(builder: (context) => const MapsWidget()));
                    },
                    backgroundColor: DS.ink,
                    foregroundColor: Colors.white,
                    elevation: 6,
                    icon: const Icon(Icons.map_rounded),
                    label: Text('Map', style: DS.body(14, w: FontWeight.w700, c: Colors.white)),
                  )
                : null,
            floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
          ),
        );
      },
    );
  }
}
