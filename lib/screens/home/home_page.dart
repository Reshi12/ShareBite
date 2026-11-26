import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:spoonshare/models/users/user.dart';
import 'package:geocoding/geocoding.dart';
import 'package:spoonshare/l10n/app_localization.dart';
import 'package:spoonshare/utils/ds.dart';
import 'package:spoonshare/utils/label_keys.dart';
import 'package:spoonshare/widgets/address_picker.dart';
import 'package:spoonshare/widgets/foodcards/food_tile.dart';
import 'package:spoonshare/widgets/foodcards/nearby_daily_cards.dart';
import 'package:spoonshare/widgets/foodcards/nearby_food_cards.dart';
import 'package:spoonshare/widgets/foodcards/past_food_cards.dart';
import 'package:spoonshare/widgets/foodcards/recycle_feed.dart';
import 'package:spoonshare/screens/recycle/recycle_data.dart';
import 'package:spoonshare/screens/recycle/recycle_pickup.dart';

class HomePage extends StatefulWidget {
  const HomePage(
      {Key? key, required this.name, required this.role, this.onDonate})
      : super(key: key);
  final String name;
  final String role;
  final VoidCallback? onDonate;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const _chips = ['All', 'Veg', 'Non-Veg', 'Saved'];

  int _tab = 0;
  int _mode = 0; // 0 = food, 1 = items (recycling / things to give away)
  String _cat = 'all';
  String? _volunteerNgo; // set when an NGO has approved this user as a volunteer
  String _chip = 'All';
  String _query = '';
  String _city = 'Locating…';
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    _init();
    _loadVolunteerBadge();
  }

  Future<void> _loadVolunteerBadge() async {
    try {
      final p = UserProfile();
      await p.loadUserProfile();
      final col = FirebaseFirestore.instance.collection('volunteers');
      final uid = FirebaseAuth.instance.currentUser?.uid;
      final emails = {
        p.getEmail().trim(),
        p.getEmail().trim().toLowerCase(),
        FirebaseAuth.instance.currentUser?.email?.trim() ?? '',
      }..remove('');
      final queries = [
        if (uid != null) col.where('userId', isEqualTo: uid).get(),
        for (final e in emails) col.where('email', isEqualTo: e).get(),
      ];
      for (final snap in await Future.wait(queries)) {
        for (final d in snap.docs) {
          if (d.data()['verified'] == true) {
            if (mounted) setState(() => _volunteerNgo = '${d.data()['ngo'] ?? ''}');
            return;
          }
        }
      }
    } catch (_) {
      // No badge if it cannot be checked.
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _init() async {
    await loadManualLocation();
    if (mounted) _resolveCity();
  }

  Future<void> _changeLocation(AppLocalization l) async {
    final picked = await showModalBottomSheet<Object>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
            DS.s20, 0, DS.s20, MediaQuery.of(ctx).viewInsets.bottom + DS.s24),
        child: SingleChildScrollView(
          child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.tr('changeLocation', 'Change pickup area'),
                    style: DS.display(20, w: FontWeight.w700)),
                const SizedBox(height: DS.s4),
                Text(
                    l.tr('changeLocationSub',
                        'Food near this place will be shown.'),
                    style: DS.body(13, c: DS.inkSoft)),
                const SizedBox(height: DS.s16),
                AddressPicker(
                    label: l.tr('pickupNear', 'Pickup near'),
                    onPicked: (p) {
                      if (p != null) Navigator.pop(ctx, p);
                    }),
                const SizedBox(height: DS.s8),
                TextButton.icon(
                  onPressed: () => Navigator.pop(ctx, 'live'),
                  icon: const Icon(Icons.my_location_rounded, size: 18),
                  label: Text(l.tr('useLiveLocation', 'Use my live location')),
                ),
              ]),
        ),
      ),
    );
    if (picked == null || !mounted) return;
    if (picked is PickedPlace) {
      await setManualLocation(picked.lat, picked.lng, picked.address);
    } else {
      await setManualLocation(null, null, null);
    }
    if (!mounted) return;
    setState(() => _city = l.tr('locating', 'Locating…'));
    _resolveCity();
  }

  Future<void> _resolveCity() async {
    if (manualPosition != null && (manualLabel ?? '').isNotEmpty) {
      if (mounted) setState(() => _city = manualLabel!);
      return;
    }
    final p =
        await userPosition(); // chosen area, else live location, else Bengaluru
    var city = 'Bengaluru';
    try {
      final m = await placemarkFromCoordinates(p.latitude, p.longitude);
      if (m.isNotEmpty) {
        final pm = m.first;
        city = [pm.subLocality, pm.locality]
            .where((e) => e != null && e.isNotEmpty)
            .join(', ');
        if (city.isEmpty) city = 'Your area';
      }
    } catch (_) {
      // Geocoder unavailable (e.g. emulator without Play services): keep default.
    }
    if (mounted) setState(() => _city = city);
  }

  void _showNotifications(AppLocalization l) {
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(DS.s24, DS.s8, DS.s24, DS.s32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
                color: DS.saffronTint, shape: BoxShape.circle),
            child: const Icon(Icons.notifications_none_rounded,
                size: 30, color: DS.saffronDeep),
          ),
          const SizedBox(height: DS.s16),
          Text(l.tr('caughtUp', 'You are all caught up'),
              style: DS.display(20, w: FontWeight.w700)),
          const SizedBox(height: DS.s4),
          Text(
              l.tr('caughtUpSub',
                  'We will tell you when food is posted near you.'),
              textAlign: TextAlign.center,
              style: DS.body(14, c: DS.inkSoft)),
        ]),
      ),
    );
  }

  String get _first {
    final n = widget.name.trim();
    return n.isEmpty ? 'there' : n.split(' ').first;
  }

  String _chipLabel(AppLocalization l, String chip) {
    switch (chip) {
      case 'All':
        return l.tr('chipAll', 'All');
      case 'Veg':
        return l.tr('chipVeg', 'Veg');
      case 'Non-Veg':
        return l.tr('chipNonVeg', 'Non-Veg');
      case 'Saved':
        return l.tr('chipSaved', 'Saved');
      default:
        return chip;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalization.of(context)!;
    return SafeArea(
      bottom: false,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusScope.of(context).unfocus(),
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(
              DS.s20, DS.s8, DS.s20, 110), // room for the Map pill
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _header(l),
              const SizedBox(height: DS.s20),
              Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                Expanded(
                  child: Text('${l.tr('hiGreeting', 'Hi')} $_first,',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DS.display(30)),
                ),
                const SizedBox(width: DS.s12),
                _modeSwitch(l),
              ]),
              const SizedBox(height: DS.s4),
              Text(
                  _mode == 0
                      ? l.tr('hungrySubtitle', 'Hungry? Free meals are nearby.')
                      : l.tr('itemsSubtitle',
                          'Pickup requests for items near you.'),
                  style: DS.body(15, c: DS.inkSoft)),
              const SizedBox(height: DS.s16),
              _searchBar(l),
              const SizedBox(height: DS.s12),
              _mode == 0 ? _chipRow(l) : _categoryRow(),
              const SizedBox(height: DS.s20),
              _mode == 0 ? _banner(l) : _itemsBanner(l),
              const SizedBox(height: DS.s24),
              if (_mode == 1) ...[
                _sectionTitle(l.tr('itemsTitle', 'Items to collect'),
                    l.tr('itemsWithin', 'Open requests within 30 km of you')),
                RecycleFeed(query: _query, category: _cat),
              ] else ...[
                _segments(l),
                const SizedBox(height: DS.s20),
                if (_tab == 0) ...[
                  _sectionTitle(
                      l.tr(LabelKey.nearAvailableFoods,
                          'Near By Available Foods'),
                      l.tr('within30Km', 'Within 30 km of you')),
                  NearbyFoodCard(query: _query, chip: _chip),
                  const SizedBox(height: DS.s8),
                  _sectionTitle(l.tr(LabelKey.pastFreeFoods, 'Past Free Foods'),
                      l.tr('recentlyEnded', 'Recently ended')),
                  PastFoodCard(query: _query, chip: _chip),
                ] else ...[
                  _sectionTitle(l.tr('dailyMeals', 'Daily meals'),
                      l.tr('servedEveryDay', 'Served every day')),
                  NearbyDailyFoodCard(
                      dailyActive: true, query: _query, chip: _chip),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(AppLocalization l) => Row(
        children: [
          const Icon(Icons.location_on_rounded,
              color: DS.saffronDeep, size: 24),
          const SizedBox(width: DS.s8),
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(DS.rSm),
              onTap: () => _changeLocation(l),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.tr('pickupNear', 'Pickup near'),
                      style: DS.body(12, w: FontWeight.w600, c: DS.inkSoft)),
                  Row(children: [
                    Flexible(
                      child: Text(
                          _city == 'Locating…'
                              ? l.tr('locating', 'Locating…')
                              : _city,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: DS.display(17, w: FontWeight.w800)),
                    ),
                    const Icon(Icons.keyboard_arrow_down_rounded,
                        size: 20, color: DS.ink),
                  ]),
                ],
              ),
            ),
          ),
          if (_volunteerNgo != null) ...[
            _volunteerBadge(l),
            const SizedBox(width: DS.s8),
          ],
          Semantics(
            button: true,
            label: 'Notifications',
            child: Material(
              color: DS.surface,
              shape: const CircleBorder(side: BorderSide(color: DS.line)),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => _showNotifications(l),
                child: const SizedBox(
                  width: 44,
                  height: 44,
                  child: Icon(Icons.notifications_none_rounded, color: DS.ink),
                ),
              ),
            ),
          ),
        ],
      );

  Widget _volunteerBadge(AppLocalization l) => Semantics(
        button: true,
        label: 'Verified volunteer',
        child: Material(
          color: DS.leafTint,
          shape: const StadiumBorder(side: BorderSide(color: DS.leaf)),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: () => showModalBottomSheet<void>(
              context: context,
              builder: (_) => Padding(
                padding: const EdgeInsets.fromLTRB(DS.s24, DS.s8, DS.s24, DS.s32),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: const BoxDecoration(color: DS.leafTint, shape: BoxShape.circle),
                    child: const Icon(Icons.verified_rounded, size: 34, color: DS.leaf),
                  ),
                  const SizedBox(height: DS.s16),
                  Text(l.tr('verifiedVolunteer', 'Verified volunteer'), style: DS.display(20, w: FontWeight.w700)),
                  const SizedBox(height: DS.s4),
                  Text(
                    (_volunteerNgo ?? '').isEmpty
                        ? l.tr('volunteerApproved', 'Approved by your NGO.')
                        : '${l.tr('volunteerWith', 'Approved by')} $_volunteerNgo',
                    textAlign: TextAlign.center,
                    style: DS.body(14, c: DS.inkSoft),
                  ),
                ]),
              ),
            ),
            child: Container(
              height: 36,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.verified_rounded, size: 16, color: DS.leaf),
                const SizedBox(width: 4),
                Text(l.tr('volunteerBadge', 'Volunteer'), style: DS.body(12, w: FontWeight.w800, c: DS.leaf, h: 1.1)),
              ]),
            ),
          ),
        ),
      );

  Widget _searchBar(AppLocalization l) => Container(
        decoration: BoxDecoration(
          color: DS.surface,
          borderRadius: BorderRadius.circular(DS.rPill),
          boxShadow: DS.lift,
        ),
        child: TextField(
          controller: _search,
          onChanged: (v) => setState(() => _query = v),
          textInputAction: TextInputAction.search,
          style: DS.body(15),
          cursorColor: DS.saffronDeep,
          decoration: InputDecoration(
            hintText: _mode == 0
                ? l.tr('searchHint', 'Search venue, food or donor')
                : l.tr('searchItemsHint', 'Search items or area'),
            hintStyle: DS.body(15, c: DS.inkSoft),
            prefixIcon: const Icon(Icons.search_rounded, color: DS.saffronDeep),
            suffixIcon: _query.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear search',
                    icon: const Icon(Icons.close_rounded, color: DS.inkSoft),
                    onPressed: () {
                      _search.clear();
                      setState(() => _query = '');
                    },
                  ),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ),
      );

  Widget _modeSwitch(AppLocalization l) {
    Widget seg(int i, IconData icon, String label) {
      final on = _mode == i;
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() {
          _mode = i;
          _chip = 'All';
          _cat = 'all';
        }),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: on ? DS.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(DS.rPill),
            boxShadow: on ? DS.lift : null,
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 16, color: on ? DS.saffronDeep : DS.inkSoft),
            const SizedBox(width: 4),
            Text(label,
                style: DS.body(12,
                    w: on ? FontWeight.w800 : FontWeight.w600,
                    c: on ? DS.ink : DS.inkSoft,
                    h: 1.1)),
          ]),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
          color: DS.saffronTint, borderRadius: BorderRadius.circular(DS.rPill)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        seg(0, Icons.ramen_dining_rounded, l.tr('modeFood', 'Food')),
        seg(1, Icons.recycling_rounded, l.tr('modeItems', 'Items')),
      ]),
    );
  }

  Widget _categoryRow() {
    final all = [
      const RecycleCategory('all', 'All', '', Icons.apps_rounded),
      ...recycleCategories
    ];
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: all.length,
        separatorBuilder: (_, __) => const SizedBox(width: DS.s8),
        itemBuilder: (_, i) {
          final c = all[i];
          final on = c.id == _cat;
          return Material(
            color: on ? DS.leaf : DS.surface,
            shape:
                StadiumBorder(side: BorderSide(color: on ? DS.leaf : DS.line)),
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: () => setState(() => _cat = c.id),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: DS.s16),
                child: Center(
                  child: Text(c.label,
                      style: DS.body(13,
                          w: FontWeight.w700, c: on ? Colors.white : DS.ink)),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _itemsBanner(AppLocalization l) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(DS.s20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(DS.rLg),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF34C16B), Color(0xFF16A34A)],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -8,
              bottom: -14,
              child: Icon(Icons.recycling_rounded,
                  size: 112, color: Colors.white.withValues(alpha: 0.28)),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.tr('itemsBannerTitle', 'Have items to give?'),
                    style: DS.display(24, c: Colors.white)),
                const SizedBox(height: DS.s4),
                SizedBox(
                  width: 210,
                  child: Text(
                      l.tr('itemsBannerSub',
                          'Clothes, paper, plastic, e-waste and more. Request a free pickup.'),
                      style: DS.body(13,
                          w: FontWeight.w600,
                          c: Colors.white.withValues(alpha: 0.92))),
                ),
                const SizedBox(height: DS.s16),
                FilledButton(
                  onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const RecyclePickupScreen())),
                  style: FilledButton.styleFrom(
                    backgroundColor: DS.ink,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(0, 44),
                    padding: const EdgeInsets.symmetric(horizontal: DS.s20),
                    shape: const StadiumBorder(),
                    textStyle: DS.body(14, w: FontWeight.w700),
                  ),
                  child: Text(l.tr('requestPickupBtn', 'Request pickup')),
                ),
              ],
            ),
          ],
        ),
      );

  Widget _chipRow(AppLocalization l) => SizedBox(
        height: 40,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: _chips.length,
          separatorBuilder: (_, __) => const SizedBox(width: DS.s8),
          itemBuilder: (_, i) {
            final c = _chips[i];
            final on = c == _chip;
            return Material(
              color: on ? DS.saffron : DS.surface,
              shape: StadiumBorder(
                  side: BorderSide(color: on ? DS.saffron : DS.line)),
              child: InkWell(
                customBorder: const StadiumBorder(),
                onTap: () => setState(() => _chip = c),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: DS.s16),
                  child: Center(
                    child: Text(_chipLabel(l, c),
                        style: DS.body(13, w: FontWeight.w700, c: DS.ink)),
                  ),
                ),
              ),
            );
          },
        ),
      );

  Widget _banner(AppLocalization l) => Container(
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
        child: Stack(
          children: [
            Positioned(
              right: -8,
              bottom: -14,
              child: Icon(Icons.volunteer_activism_rounded,
                  size: 112, color: Colors.white.withValues(alpha: 0.28)),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.tr('gotExtraFood', 'Got extra food?'),
                    style: DS.display(24)),
                const SizedBox(height: DS.s4),
                SizedBox(
                  width: 210,
                  child: Text(
                      l.tr('gotExtraFoodSub',
                          'Share it with someone nearby in under two minutes.'),
                      style: DS.body(13,
                          w: FontWeight.w600,
                          c: DS.ink.withValues(alpha: 0.82))),
                ),
                const SizedBox(height: DS.s16),
                FilledButton(
                  onPressed: widget.onDonate,
                  style: FilledButton.styleFrom(
                    backgroundColor: DS.ink,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(0, 44),
                    padding: const EdgeInsets.symmetric(horizontal: DS.s20),
                    shape: const StadiumBorder(),
                    textStyle: DS.body(14, w: FontWeight.w700),
                  ),
                  child: Text(l.tr('donateFoodBtn', 'Donate food')),
                ),
              ],
            ),
          ],
        ),
      );

  Widget _segments(AppLocalization l) {
    String sentence(String t) =>
        t.isEmpty ? t : t[0].toUpperCase() + t.substring(1).toLowerCase();
    final labels = [
      sentence(l.translate(LabelKey.recentlyUploaded)!),
      sentence(l.translate(LabelKey.dailyActive)!),
    ];
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
          color: DS.saffronTint, borderRadius: BorderRadius.circular(DS.rPill)),
      child: Row(
        children: List.generate(2, (i) {
          final on = _tab == i;
          return Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() => _tab = i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: on ? DS.surface : Colors.transparent,
                  borderRadius: BorderRadius.circular(DS.rPill),
                  boxShadow: on ? DS.lift : null,
                ),
                child: Text(labels[i],
                    style: DS.body(13,
                        w: on ? FontWeight.w800 : FontWeight.w600,
                        c: on ? DS.ink : DS.inkSoft)),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _sectionTitle(String title, String sub) => Padding(
        padding: const EdgeInsets.only(bottom: DS.s12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: DS.display(22)),
            const SizedBox(height: 2),
            Text(sub, style: DS.body(13, c: DS.inkSoft)),
          ],
        ),
      );
}
