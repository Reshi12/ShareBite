import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:spoonshare/l10n/app_localization.dart';
import 'package:spoonshare/utils/ds.dart';
import 'package:spoonshare/utils/label_keys.dart';
import 'package:spoonshare/widgets/foodcards/food_tile.dart';
import 'package:spoonshare/widgets/foodcards/nearby_daily_cards.dart';
import 'package:spoonshare/widgets/foodcards/nearby_food_cards.dart';
import 'package:spoonshare/widgets/foodcards/past_food_cards.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key, required this.name, required this.role, this.onDonate})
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
  String _chip = 'All';
  String _query = '';
  String _city = 'Locating…';
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    _resolveCity();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _resolveCity() async {
    final p = await userPosition(); // live location, else Bengaluru
    var city = 'Bengaluru';
    try {
      final m = await placemarkFromCoordinates(p.latitude, p.longitude);
      if (m.isNotEmpty) {
        final pm = m.first;
        city = [pm.subLocality, pm.locality].where((e) => e != null && e.isNotEmpty).join(', ');
        if (city.isEmpty) city = 'Your area';
      }
    } catch (_) {
      // Geocoder unavailable (e.g. emulator without Play services): keep default.
    }
    if (mounted) setState(() => _city = city);
  }

  void _showNotifications() {
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(DS.s24, DS.s8, DS.s24, DS.s32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(color: DS.saffronTint, shape: BoxShape.circle),
            child: const Icon(Icons.notifications_none_rounded, size: 30, color: DS.saffronDeep),
          ),
          const SizedBox(height: DS.s16),
          Text('You are all caught up', style: DS.display(20, w: FontWeight.w700)),
          const SizedBox(height: DS.s4),
          Text('We will tell you when food is posted near you.',
              textAlign: TextAlign.center, style: DS.body(14, c: DS.inkSoft)),
        ]),
      ),
    );
  }

  String get _first {
    final n = widget.name.trim();
    return n.isEmpty ? 'there' : n.split(' ').first;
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
          padding: const EdgeInsets.fromLTRB(DS.s20, DS.s8, DS.s20, 110), // room for the Map pill
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _header(),
              const SizedBox(height: DS.s20),
              Text('Hi $_first,', style: DS.display(30)),
              const SizedBox(height: DS.s4),
              Text('Hungry? Free meals are nearby.', style: DS.body(15, c: DS.inkSoft)),
              const SizedBox(height: DS.s16),
              _searchBar(),
              const SizedBox(height: DS.s12),
              _chipRow(),
              const SizedBox(height: DS.s20),
              _banner(),
              const SizedBox(height: DS.s24),
              _segments(l),
              const SizedBox(height: DS.s20),
              if (_tab == 0) ...[
                _sectionTitle(l.translate(LabelKey.nearAvailableFoods)!, 'Within 30 km of you'),
                NearbyFoodCard(query: _query, chip: _chip),
                const SizedBox(height: DS.s8),
                _sectionTitle(l.translate(LabelKey.pastFreeFoods)!, 'Recently ended'),
                PastFoodCard(query: _query, chip: _chip),
              ] else ...[
                _sectionTitle('Daily meals', 'Served every day'),
                NearbyDailyFoodCard(dailyActive: true, query: _query, chip: _chip),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _header() => Row(
        children: [
          const Icon(Icons.location_on_rounded, color: DS.saffronDeep, size: 24),
          const SizedBox(width: DS.s8),
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(DS.rSm),
              onTap: () {
                setState(() => _city = 'Locating…');
                _resolveCity();
              },
              child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Pickup near', style: DS.body(12, w: FontWeight.w600, c: DS.inkSoft)),
                Row(children: [
                  Flexible(
                    child: Text(_city,
                        maxLines: 1, overflow: TextOverflow.ellipsis, style: DS.display(17, w: FontWeight.w800)),
                  ),
                  const Icon(Icons.keyboard_arrow_down_rounded, size: 20, color: DS.ink),
                ]),
              ],
            ),
            ),
          ),
          Semantics(
            button: true,
            label: 'Notifications',
            child: Material(
              color: DS.surface,
              shape: const CircleBorder(side: BorderSide(color: DS.line)),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: _showNotifications,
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

  Widget _searchBar() => Container(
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
            hintText: 'Search venue, food or donor',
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

  Widget _chipRow() => SizedBox(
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
              shape: StadiumBorder(side: BorderSide(color: on ? DS.saffron : DS.line)),
              child: InkWell(
                customBorder: const StadiumBorder(),
                onTap: () => setState(() => _chip = c),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: DS.s16),
                  child: Center(
                    child: Text(c, style: DS.body(13, w: FontWeight.w700, c: DS.ink)),
                  ),
                ),
              ),
            );
          },
        ),
      );

  Widget _banner() => Container(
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
              child: Icon(Icons.volunteer_activism_rounded, size: 112, color: Colors.white.withValues(alpha: 0.28)),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Got extra food?', style: DS.display(24)),
                const SizedBox(height: DS.s4),
                SizedBox(
                  width: 210,
                  child: Text('Share it with someone nearby in under two minutes.',
                      style: DS.body(13, w: FontWeight.w600, c: DS.ink.withValues(alpha: 0.82))),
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
                  child: const Text('Donate food'),
                ),
              ],
            ),
          ],
        ),
      );

  Widget _segments(AppLocalization l) {
    String sentence(String t) => t.isEmpty ? t : t[0].toUpperCase() + t.substring(1).toLowerCase();
    final labels = [
      sentence(l.translate(LabelKey.recentlyUploaded)!),
      sentence(l.translate(LabelKey.dailyActive)!),
    ];
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: DS.saffronTint, borderRadius: BorderRadius.circular(DS.rPill)),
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
                    style: DS.body(13, w: on ? FontWeight.w800 : FontWeight.w600, c: on ? DS.ink : DS.inkSoft)),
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
