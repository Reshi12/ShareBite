import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// ShareBite currently operates in Bengaluru only.
const bengaluruCenter = LatLng(12.9716, 77.5946);

/// Camera / pick limits, roughly the BBMP metro area plus the airport side.
final bengaluruBounds = LatLngBounds(
  southwest: const LatLng(12.70, 77.35),
  northeast: const LatLng(13.25, 77.90),
);

/// True when the point is within 60 km of the city centre.
bool inBengaluru(double lat, double lng) =>
    Geolocator.distanceBetween(bengaluruCenter.latitude, bengaluruCenter.longitude, lat, lng) <= 60000;

const outsideBengaluruMessage = 'ShareBite works in Bengaluru for now. Choose a place inside the city.';
