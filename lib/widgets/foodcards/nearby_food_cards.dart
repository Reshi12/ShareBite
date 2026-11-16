import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:spoonshare/constants/app_constants.dart';
import 'package:spoonshare/screens/fooddetails/food_details.dart';
import 'package:spoonshare/utils/app_text_style.dart';
import 'package:spoonshare/widgets/foodcards/food_tile.dart';
import 'package:share_plus/share_plus.dart';
import 'package:http/http.dart' as http;
import 'dart:io';
import 'package:path_provider/path_provider.dart';

class NearbyFoodCard extends StatelessWidget {
  const NearbyFoodCard({super.key, this.query = '', this.chip = 'All'});
  final String query;
  final String chip;

  Future<double> _calculateDistance(
      GeoPoint foodLocation, Position userLocation) async {
    double distanceInMeters = Geolocator.distanceBetween(
      userLocation.latitude,
      userLocation.longitude,
      foodLocation.latitude,
      foodLocation.longitude,
    );
    return distanceInMeters;
  }

  String calculateTimeDifference(Timestamp timestamp) {
    final currentTime = DateTime.now();
    final uploadTime = timestamp.toDate();
    final difference = currentTime.difference(uploadTime);

    if (difference.inHours < 1) {
      return '${difference.inMinutes} mins ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} hr ago';
    } else {
      return '${difference.inDays} days ago';
    }
  }

  void _navigateToFoodDetails(BuildContext context, Map<String, dynamic> data) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FoodDetailsScreen(data: data),
      ),
    );
  }

  Widget buildCard(Map<String, dynamic> data, String uploadTime,
      bool isNGOVerified, Position userLocation) {
    final GeoPoint loc = data['location'];
    return Builder(
      builder: (context) => FoodTile(
        data: data,
        uploadTime: uploadTime,
        verified: isNGOVerified,
        past: false,
        distanceM: Geolocator.distanceBetween(userLocation.latitude,
            userLocation.longitude, loc.latitude, loc.longitude),
        onTap: () => _navigateToFoodDetails(context, data),
        onShare: () => _shareFoodCard(data),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('food')
          .doc('sharedfood')
          .collection('foodData')
          .orderBy('timestamp', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Text('Error: ${snapshot.error}');
        }

        if (snapshot.data == null && snapshot.connectionState == ConnectionState.waiting) {
          return const FoodSkeleton();
        }

        List<QueryDocumentSnapshot<Map<String, dynamic>>> foodDocs =
            snapshot.data?.docs ?? [];

        return FutureBuilder<Position>(
          future: userPosition(),
          initialData: lastPosition,
          builder: (context, positionSnapshot) {
            if (positionSnapshot.data == null &&
                positionSnapshot.connectionState == ConnectionState.waiting) {
              return const FoodSkeleton();
            } else if (positionSnapshot.hasError) {
              return Text('Error: ${positionSnapshot.error}');
            }

            Position userLocation = positionSnapshot.data!;

            // Filter and sort food docs by location and verification status
            foodDocs = foodDocs.where((doc) {
              bool isVerified = doc.data()['verified'] ?? false;
              bool isDailyActive = doc.data()['dailyActive'] ??
                  true; // Check if dailyactive is true
              GeoPoint foodLocation = doc.data()['location'];
              double distance = Geolocator.distanceBetween(
                userLocation.latitude,
                userLocation.longitude,
                foodLocation.latitude,
                foodLocation.longitude,
              );

              if (!isDailyActive) {
                bool isFoodPast =
                    isPast(doc.data()); // Check if the food item is past
                return isVerified &&
                    distance <= 30000 &&
                    !isFoodPast; // Show if not past and not dailyactive
              } else {
                return isVerified &&
                    distance <= 30000; // Show if dailyactive is true
              }
            }).toList();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 5),
                ...(foodDocs.where((d) => matchesFood(d.data(), query, chip)).isEmpty
                    ? [FoodEmpty(filtered: query.isNotEmpty || chip != 'All')]
                    : [
                        ...foodDocs.where((d) => matchesFood(d.data(), query, chip)).map((doc) {
                          Map<String, dynamic> data = doc.data();
                          Timestamp timestamp = data['timestamp'];
                          String uploadTime =
                              calculateTimeDifference(timestamp);
                          bool isNGOVerified = data['verified'] ?? false;

                          return GestureDetector(
                            onTap: () => _navigateToFoodDetails(context, data),
                            child: buildCard(
                                data, uploadTime, isNGOVerified, userLocation),
                          );
                        }),
                      ]),
                const SizedBox(height: 5),
              ],
            );
          },
        );
      },
    );
  }

// Function to check if the food item is past its expiration date
  bool isPast(Map<String, dynamic> data) {
    String toDateString = data['toDate']?.trim() ?? '';
    String toTimeString = data['toTime']?.trim() ?? '';

    // Parse to date and time
    DateTime toDate = DateFormat('yyyy-MM-dd').parse(toDateString);
    DateTime toTime = DateFormat('hh:mm a').parse(toTimeString);

    // Combine date and time into a single DateTime object
    DateTime combinedDateTime = DateTime(
      toDate.year,
      toDate.month,
      toDate.day,
      toTime.hour,
      toTime.minute,
    );

    // Format the current date and time
    DateTime currentDateTime = DateTime.now();

    return combinedDateTime.isBefore(currentDateTime);
  }
}

Widget ngoVerifiedWidget() {
  return Container(
    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
    decoration: ShapeDecoration(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(50.r),
        ),
        color: AppColors.kGreenColor),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(
          Icons.check_circle_outline,
          color: AppColors.kWhiteColor,
        ),
        SizedBox(
          width: 4.w,
        ),
        Text(
          "NGO VERIFIED",
          style:
              AppTextStyle.regularSmall.copyWith(color: AppColors.kWhiteColor),
        ),
      ],
    ),
  );
}

// Helper function to truncate text
String _truncateText(String text, int maxLength) {
  return (text.length > maxLength)
      ? '${text.substring(0, maxLength)}...'
      : text;
}

// Helper function to build circular buttons
Widget _circularButton({required IconData icon, required Function() onTap}) {
  return GestureDetector(
    onTap: onTap,
    child: CircleAvatar(
      radius: 20,
      backgroundColor: AppColors.kWhiteColor.withOpacity(0.6),
      child: Icon(
        icon,
        color: AppColors.kBlackColor,
      ),
    ),
  );
}

// Helper function to build custom text widgets
Widget _customText({required String headerText, required String text}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        headerText,
        style: TextStyle(
          fontSize: 10.sp,
          color: Colors.grey,
        ),
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: 4.0),
      Text(
        text,
        style: TextStyle(
          fontSize: 12.sp,
          color: AppColors.kBlackColor,
        ),
      ),
    ],
  );
}

Widget _customVerticalDivider() {
  return Container(
    height: 20.0,
    width: 1.0,
    color: Colors.grey,
    margin: const EdgeInsets.symmetric(horizontal: 8.0),
  );
}

Future<void> _shareImageFromUrl(
    String imageUrl,
    String venue,
    String foodType,
    String address,
    String community,
    String fromdate,
    String fromtime,
    String todate,
    String totime,
    bool dailyactive,
    GeoPoint location) async {
  try {
    http.Response response = await http.get(Uri.parse(imageUrl));

    Directory tempDir = await getTemporaryDirectory();
    File imageFile = File('${tempDir.path}/food_image.jpg');

    await imageFile.writeAsBytes(response.bodyBytes);

    double latitude = location.latitude;
    double longitude = location.longitude;

    String formattedVenue = venue.replaceAll(' ', '%20');

    String googleMapsUrl =
        'https://www.google.com/maps/dir/?api=1&destination=$formattedVenue&destination_place_id=$latitude,$longitude';

    await Share.shareXFiles(
      [XFile(imageFile.path)],
      text: '''
Check out this free food at $venue.
They are offering $foodType, at $address, for the community $community.
The food will be available from $fromdate $fromtime to $todate $totime.
Daily Active: $dailyactive

You can directly go and have food : $googleMapsUrl,


Download the ShareBite app to find more such free food near you:
https://spoonshare.vercel.app/
''',
    );
  } catch (e) {
    print('Error sharing image: $e');
  }
}

void _shareFoodCard(Map<String, dynamic> data) {
  String venue = data['venue'];
  String imageUrl = data['imageUrl'] ?? '';
  String foodType = data['foodType'];
  String address = data['address'];
  String community = data['community'] ?? 'N/A';
  bool dailyActive = data['dailyActive'];
  String fromdate = data['date'] ?? '';
  String fromtime = data['time'] ?? '';
  String todate = data['toDate'] ?? '';
  String totime = data['toTime'] ?? '';
  GeoPoint location = data['location'];

  _shareImageFromUrl(imageUrl, venue, foodType, address, community, fromdate,
      fromtime, todate, totime, dailyActive, location);
}
