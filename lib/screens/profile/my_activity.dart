import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:spoonshare/screens/fooddetails/food_details.dart';
import 'package:spoonshare/services/requests.dart';
import 'package:spoonshare/utils/ds.dart';
import 'package:spoonshare/widgets/form_kit.dart';

Future<void> _openPost(BuildContext context, String id) async {
  final snap = await RequestService.foodRef(id).get();
  if (!context.mounted) return;
  final data = snap.data();
  if (data == null) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('This post was removed.')));
    return;
  }
  data['id'] = snap.id;
  Navigator.push(context, MaterialPageRoute(builder: (_) => FoodDetailsScreen(data: data)));
}

Widget _statusChip(String status) {
  final (label, bg, fg) = switch (status) {
    RequestStatus.accepted => ('Accepted', DS.leafTint, DS.leaf),
    RequestStatus.collected => ('Collected', DS.leafTint, DS.leaf),
    RequestStatus.declined => ('Declined', DS.chili.withValues(alpha: 0.1), DS.chili),
    _ => ('Pending', DS.saffronTint, DS.saffronDeep),
  };
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(DS.rPill)),
    child: Text(label, style: DS.body(11, w: FontWeight.w800, c: fg, h: 1.1)),
  );
}

Widget _tile({required String title, required String subtitle, required String image, required Widget trailing, required VoidCallback onTap}) =>
    Padding(
      padding: const EdgeInsets.only(bottom: DS.s12),
      child: Container(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(DS.rLg), boxShadow: DS.lift),
        child: Material(
          color: DS.surface,
          borderRadius: BorderRadius.circular(DS.rLg),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(DS.s12),
              child: Row(children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(DS.rMd),
                  child: SizedBox(
                    width: 68,
                    height: 68,
                    child: image.isEmpty
                        ? const ColoredBox(color: DS.saffronTint, child: Icon(Icons.restaurant_rounded, color: DS.saffronDeep))
                        : Image(image: photoProvider(image, cacheWidth: 200), fit: BoxFit.cover, gaplessPlayback: true,
                            errorBuilder: (_, __, ___) => const ColoredBox(color: DS.saffronTint)),
                  ),
                ),
                const SizedBox(width: DS.s12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: DS.display(17, w: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis, style: DS.body(12, c: DS.inkSoft)),
                    const SizedBox(height: DS.s8),
                    trailing,
                  ]),
                ),
              ]),
            ),
          ),
        ),
      ),
    );

class MyRequestsScreen extends StatelessWidget {
  const MyRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = RequestService.uid;
    return FormPage(
      title: 'My requests',
      subtitle: 'Meals you asked for, and where each one stands.',
      child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance.collection('users').doc(uid).collection('requests').snapshots(),
        builder: (context, snap) {
          if (!snap.hasData) return const Padding(padding: EdgeInsets.only(top: 80), child: Center(child: CircularProgressIndicator()));
          final docs = [...snap.data!.docs]..sort((a, b) {
              final x = a.data()['createdAt'] as Timestamp?, y = b.data()['createdAt'] as Timestamp?;
              return (y?.millisecondsSinceEpoch ?? 1 << 60).compareTo(x?.millisecondsSinceEpoch ?? 1 << 60);
            });
          if (docs.isEmpty) {
            return const Padding(
              padding: EdgeInsets.only(top: 60),
              child: EmptyState(title: 'No requests yet', body: 'Open a free meal on Home and tap Request this meal.', icon: Icons.front_hand_rounded),
            );
          }
          return Column(
            children: docs.map((x) {
              final r = x.data();
              return _tile(
                title: '${r['venue'] ?? 'Meal'}',
                subtitle: '${r['address'] ?? ''}',
                image: '${r['imageUrl'] ?? ''}',
                trailing: _statusChip('${r['status']}'),
                onTap: () => _openPost(context, x.id),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}

class MyPostsScreen extends StatelessWidget {
  const MyPostsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = RequestService.uid;
    return FormPage(
      title: 'My posts',
      subtitle: 'Meals you shared. Open one to manage its requests.',
      child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('food')
            .doc('sharedfood')
            .collection('foodData')
            .where('userId', isEqualTo: uid)
            .snapshots(),
        builder: (context, snap) {
          if (!snap.hasData) return const Padding(padding: EdgeInsets.only(top: 80), child: Center(child: CircularProgressIndicator()));
          final docs = snap.data!.docs;
          if (docs.isEmpty) {
            return const Padding(
              padding: EdgeInsets.only(top: 60),
              child: EmptyState(title: 'Nothing shared yet', body: 'Use the Give tab to share a free meal.', icon: Icons.restaurant_rounded),
            );
          }
          return Column(
            children: docs.map((x) {
              final d = x.data();
              final closed = d['closed'] == true;
              final verified = d['verified'] == true;
              return _tile(
                title: '${d['venue'] ?? 'Meal'}',
                subtitle: '${d['address'] ?? ''}',
                image: '${d['imageUrl'] ?? ''}',
                trailing: _postChip(closed, verified),
                onTap: () => _openPost(context, x.id),
              );
            }).toList(),
          );
        },
      ),
    );
  }

  static Widget _postChip(bool closed, bool verified) {
    final (label, bg, fg) = closed
        ? ('Closed', DS.line, DS.inkSoft)
        : verified
            ? ('Live', DS.leafTint, DS.leaf)
            : ('Awaiting verification', DS.saffronTint, DS.saffronDeep);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(DS.rPill)),
      child: Text(label, style: DS.body(11, w: FontWeight.w800, c: fg, h: 1.1)),
    );
  }
}
