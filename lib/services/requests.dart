import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:spoonshare/models/users/user.dart';

/// Request → accept → collected flow for shared meals.
///
/// A request lives under the post (`.../foodData/{id}/requests/{requesterUid}`)
/// and is mirrored to `users/{uid}/requests/{id}` so "My requests" is a plain
/// per-user read with no collection-group index.
class RequestStatus {
  static const pending = 'pending';
  static const accepted = 'accepted';
  static const declined = 'declined';
  static const collected = 'collected';
}

class RequestService {
  static final _db = FirebaseFirestore.instance;

  static String? get uid => FirebaseAuth.instance.currentUser?.uid;

  static DocumentReference<Map<String, dynamic>> foodRef(String id) =>
      _db.collection('food').doc('sharedfood').collection('foodData').doc(id);

  static DocumentReference<Map<String, dynamic>> _mirror(String userId, String foodId) =>
      _db.collection('users').doc(userId).collection('requests').doc(foodId);

  static Stream<DocumentSnapshot<Map<String, dynamic>>> myRequest(String foodId) =>
      foodRef(foodId).collection('requests').doc(uid).snapshots();

  static Stream<QuerySnapshot<Map<String, dynamic>>> requestsFor(String foodId) =>
      foodRef(foodId).collection('requests').orderBy('createdAt').snapshots();

  static bool isHost(Map<String, dynamic> food) => uid != null && food['userId'] == uid;

  /// Admins and NGO accounts can manage any post (demo posts have no owner).
  static bool canManage(Map<String, dynamic> food) {
    final role = UserProfile().getRole();
    return isHost(food) || role == 'Admin' || role == 'NGO';
  }

  static Future<void> request(Map<String, dynamic> food) async {
    final me = uid!;
    final id = food['id'] as String;
    final p = UserProfile();
    final base = {
      'foodId': id,
      'venue': food['venue'] ?? '',
      'status': RequestStatus.pending,
      'createdAt': FieldValue.serverTimestamp(),
    };
    final batch = _db.batch();
    batch.set(foodRef(id).collection('requests').doc(me), {
      ...base,
      'requesterId': me,
      'name': p.getFullName(),
      'phone': p.getContactNumber(),
    });
    batch.set(_mirror(me, id), {
      ...base,
      'imageUrl': food['imageUrl'] ?? '',
      'address': food['address'] ?? '',
      'hostName': food['fullName'] ?? '',
    });
    await batch.commit();
  }

  static Future<void> cancel(String foodId) async {
    final me = uid!;
    final batch = _db.batch();
    batch.delete(foodRef(foodId).collection('requests').doc(me));
    batch.delete(_mirror(me, foodId));
    await batch.commit();
  }

  static Future<void> setStatus(String foodId, String requesterId, String status) async {
    final batch = _db.batch();
    batch.update(foodRef(foodId).collection('requests').doc(requesterId), {'status': status});
    batch.update(_mirror(requesterId, foodId), {'status': status});
    await batch.commit();
  }

  static Future<void> setClosed(String foodId, bool closed) =>
      foodRef(foodId).update({'closed': closed});
}
