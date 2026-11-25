import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:location/location.dart' as location;
import 'package:permission_handler/permission_handler.dart';
import 'package:spoonshare/screens/fooddetails/food_details.dart';
import 'package:spoonshare/screens/fooddetails/water_details.dart';
import 'package:spoonshare/utils/bengaluru.dart';
import 'package:spoonshare/utils/ds.dart';

const _bengaluru = bengaluruCenter;

// Quiet basemap: hide business/transit clutter so our markers read first.
const _mapStyle = '''
[
  {"featureType":"poi.business","stylers":[{"visibility":"off"}]},
  {"featureType":"poi.medical","stylers":[{"visibility":"off"}]},
  {"featureType":"transit.station","stylers":[{"visibility":"off"}]},
  {"featureType":"poi.park","elementType":"geometry","stylers":[{"color":"#dcefd3"}]},
  {"featureType":"water","elementType":"geometry","stylers":[{"color":"#cfe6f5"}]}
]
''';

class MapsWidget extends StatefulWidget {
  const MapsWidget({super.key});

  @override
  State<MapsWidget> createState() => _MapsWidgetState();
}

class _MapsWidgetState extends State<MapsWidget> {
  GoogleMapController? _map;
  LatLng _center = _bengaluru;
  bool _live = false; // true once we have a real GPS fix
  late BitmapDescriptor _foodIcon, _ngoIcon, _waterIcon;
  late final Future<void> _ready;

  final _food = <Marker>[], _ngo = <Marker>[], _water = <Marker>[];
  bool _showFood = true, _showNgo = true, _showWater = true;

  @override
  void initState() {
    super.initState();
    _ready = _load();
  }

  Future<void> _load() async {
    await Future.wait([_loadIcons(), _locate()]);
    await _loadMarkers();
  }

  Future<void> _locate() async {
    try {
      final status = await Permission.location.request();
      if (!status.isGranted) return;
      final l = await location.Location().getLocation().timeout(const Duration(seconds: 8));
      // Use the live fix only inside Bengaluru; otherwise stay centred on the city.
      if (l.latitude != null && l.longitude != null && inBengaluru(l.latitude!, l.longitude!)) {
        _center = LatLng(l.latitude!, l.longitude!);
        _live = true;
      }
    } catch (_) {
      // Keep Bengaluru.
    }
  }

  Future<void> _recenter() async {
    await _locate();
    _map?.animateCamera(CameraUpdate.newLatLngZoom(_center, 14));
    if (mounted) setState(() {});
  }

  Future<Uint8List> _bytes(String path, int width) async {
    final data = await rootBundle.load(path);
    final codec = await ui.instantiateImageCodec(data.buffer.asUint8List(), targetWidth: width);
    final fi = await codec.getNextFrame();
    return (await fi.image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
  }

  Future<void> _loadIcons() async {
    _foodIcon = BitmapDescriptor.bytes(await _bytes('assets/images/marker_icon.png', 120), width: 38);
    _ngoIcon = BitmapDescriptor.bytes(await _bytes('assets/images/ngo_marker.png', 120), width: 38);
    _waterIcon = BitmapDescriptor.bytes(await _bytes('assets/images/water.png', 120), width: 38);
  }

  bool _isPast(Map<String, dynamic> data) {
    try {
      final toDate = DateFormat('yyyy-MM-dd').parse((data['toDate'] ?? '').toString().trim());
      final toTime = DateFormat('hh:mm a').parse((data['toTime'] ?? '').toString().trim());
      return DateTime(toDate.year, toDate.month, toDate.day, toTime.hour, toTime.minute)
          .isBefore(DateTime.now());
    } catch (_) {
      return false; // unparseable dates: keep the pin rather than hide food
    }
  }

  Future<void> _loadMarkers() async {
    final db = FirebaseFirestore.instance;
    try {
      final food = await db.collection('food').doc('sharedfood').collection('foodData').get();
      for (final doc in food.docs) {
        final d = doc.data();
        d['id'] = doc.id;
        if (d['closed'] == true) continue;
        final GeoPoint g = d['location'];
        final daily = d['dailyActive'] ?? true;
        if (!(d['verified'] ?? true)) continue;
        if (!daily && _isPast(d)) continue;
        _food.add(Marker(
          markerId: MarkerId('food_${doc.id}'),
          position: LatLng(g.latitude, g.longitude),
          icon: _foodIcon,
          infoWindow: InfoWindow(
            title: d['venue'],
            snippet: 'Tap for details',
            onTap: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => FoodDetailsScreen(data: d))),
          ),
        ));
      }

      final ngos = await db.collection('ngos').where('verified', isEqualTo: true).get();
      for (final doc in ngos.docs) {
        final GeoPoint g = doc['location'];
        _ngo.add(Marker(
          markerId: MarkerId('ngo_${doc.id}'),
          position: LatLng(g.latitude, g.longitude),
          icon: _ngoIcon,
          infoWindow: InfoWindow(title: doc['ngoName'], snippet: 'NGO'),
        ));
      }

      final water = await db
          .collection('water')
          .doc('sharedWater')
          .collection('waterData')
          .where('verified', isEqualTo: true)
          .get();
      for (final doc in water.docs) {
        final GeoPoint g = doc['location'];
        _water.add(Marker(
          markerId: MarkerId('water_${doc.id}'),
          position: LatLng(g.latitude, g.longitude),
          icon: _waterIcon,
          infoWindow: InfoWindow(
            title: doc['venue'],
            snippet: 'Drinking water',
            onTap: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => WaterDetailsScreen(waterDoc: doc))),
          ),
        ));
      }
    } catch (e) {
      debugPrint('Map markers failed: $e');
    }
  }

  Set<Marker> get _visible => {
        if (_showFood) ..._food,
        if (_showNgo) ..._ngo,
        if (_showWater) ..._water,
      };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<void>(
        future: _ready,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator(color: DS.saffron));
          }
          return Stack(
            children: [
              GoogleMap(
                initialCameraPosition: CameraPosition(target: _center, zoom: 13),
                style: _mapStyle,
                cameraTargetBounds: CameraTargetBounds(bengaluruBounds),
                minMaxZoomPreference: const MinMaxZoomPreference(10, 19),
                onMapCreated: (c) => _map = c,
                markers: _visible,
                myLocationEnabled: _live,
                myLocationButtonEnabled: false,
                zoomControlsEnabled: false,
                mapToolbarEnabled: false,
                padding: const EdgeInsets.only(bottom: 24),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(DS.s16, DS.s8, DS.s16, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        _circle(Icons.arrow_back_rounded, 'Back', () => Navigator.pop(context)),
                        const SizedBox(width: DS.s12),
                        Expanded(child: _titlePill()),
                      ]),
                      const SizedBox(height: DS.s12),
                      SizedBox(
                        height: 40,
                        child: ListView(scrollDirection: Axis.horizontal, children: [
                          _chip('Food', Icons.restaurant_rounded, _showFood, DS.saffron,
                              () => setState(() => _showFood = !_showFood)),
                          const SizedBox(width: DS.s8),
                          _chip('NGOs', Icons.volunteer_activism_rounded, _showNgo, DS.leaf,
                              () => setState(() => _showNgo = !_showNgo)),
                          const SizedBox(width: DS.s8),
                          _chip('Water', Icons.water_drop_rounded, _showWater, const Color(0xFF2B8CD6),
                              () => setState(() => _showWater = !_showWater)),
                        ]),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                right: DS.s16,
                bottom: DS.s24 + MediaQuery.of(context).padding.bottom,
                child: _circle(Icons.my_location_rounded, 'Centre on my location', _recenter, big: true),
              ),
              if (!_live)
                Positioned(
                  left: DS.s16,
                  bottom: DS.s24 + MediaQuery.of(context).padding.bottom,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: DS.s12, vertical: DS.s8),
                    decoration: BoxDecoration(
                      color: DS.ink.withValues(alpha: 0.88),
                      borderRadius: BorderRadius.circular(DS.rPill),
                    ),
                    child: Text('Showing Bengaluru', style: DS.body(12, w: FontWeight.w700, c: Colors.white)),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _circle(IconData icon, String label, VoidCallback onTap, {bool big = false}) => Semantics(
        button: true,
        label: label,
        child: Material(
          color: DS.surface,
          elevation: 3,
          shadowColor: Colors.black26,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(
              width: big ? 52 : 46,
              height: big ? 52 : 46,
              child: Icon(icon, color: big ? DS.saffronDeep : DS.ink),
            ),
          ),
        ),
      );

  Widget _titlePill() => Container(
        height: 46,
        padding: const EdgeInsets.symmetric(horizontal: DS.s16),
        decoration: BoxDecoration(
          color: DS.surface,
          borderRadius: BorderRadius.circular(DS.rPill),
          boxShadow: DS.lift,
        ),
        child: Row(children: [
          const Icon(Icons.location_on_rounded, size: 20, color: DS.saffronDeep),
          const SizedBox(width: DS.s8),
          Text('Free food near you', style: DS.display(17, w: FontWeight.w700)),
        ]),
      );

  Widget _chip(String label, IconData icon, bool on, Color color, VoidCallback onTap) => Material(
        color: on ? DS.surface : DS.surface.withValues(alpha: 0.82),
        elevation: on ? 3 : 0,
        shadowColor: Colors.black26,
        shape: StadiumBorder(side: BorderSide(color: on ? color : DS.line, width: on ? 1.5 : 1)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: DS.s12),
            child: Row(children: [
              Icon(icon, size: 16, color: on ? color : DS.inkSoft),
              const SizedBox(width: 6),
              Text(label, style: DS.body(13, w: FontWeight.w700, c: on ? DS.ink : DS.inkSoft)),
            ]),
          ),
        ),
      );
}
