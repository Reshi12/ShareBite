import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:spoonshare/screens/recycle/recycle_data.dart';
import 'package:spoonshare/utils/ds.dart';
import 'package:spoonshare/widgets/form_kit.dart';
import 'package:spoonshare/widgets/snackbar.dart';

Widget recycleStatusChip(String status) {
  final (label, bg, fg) = switch (status) {
    RecycleStatus.scheduled => ('Scheduled', DS.leafTint, DS.leaf),
    RecycleStatus.completed => ('Collected', DS.leafTint, DS.leaf),
    RecycleStatus.rejected => ('Declined', DS.chili.withValues(alpha: 0.1), DS.chili),
    RecycleStatus.cancelled => ('Cancelled', DS.line, DS.inkSoft),
    _ => ('Pending', DS.saffronTint, DS.saffronDeep),
  };
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(DS.rPill)),
    child: Text(label, style: DS.body(11, w: FontWeight.w800, c: fg, h: 1.1)),
  );
}

String recycleSummary(Map<String, dynamic> r) =>
    ((r['categories'] as List?) ?? const []).map((e) => categoryById('$e').label).join(', ');

String recycleWhen(Map<String, dynamic> r) {
  try {
    final d = DateFormat('EEE, d MMM').format(DateFormat('yyyy-MM-dd').parse('${r['date']}'));
    return '$d  •  ${r['slot']}';
  } catch (_) {
    return '${r['date']}  •  ${r['slot']}';
  }
}

class MyPickupsScreen extends StatelessWidget {
  const MyPickupsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    return FormPage(
      title: 'My pickups',
      subtitle: 'Your recycling requests and their status.',
      child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: recycleRequests().where('userId', isEqualTo: uid).snapshots(),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Padding(padding: EdgeInsets.only(top: 80), child: Center(child: CircularProgressIndicator()));
          }
          final docs = [...snap.data!.docs]..sort((a, b) {
              final x = a.data()['timestamp'] as Timestamp?, y = b.data()['timestamp'] as Timestamp?;
              return (y?.millisecondsSinceEpoch ?? 1 << 60).compareTo(x?.millisecondsSinceEpoch ?? 1 << 60);
            });
          if (docs.isEmpty) {
            return const Padding(
              padding: EdgeInsets.only(top: 60),
              child: EmptyState(title: 'No pickups yet', body: 'Request one from the Recycle tab.', icon: Icons.recycling_rounded),
            );
          }
          return Column(children: docs.map((x) => _card(context, x)).toList());
        },
      ),
    );
  }

  Widget _card(BuildContext context, QueryDocumentSnapshot<Map<String, dynamic>> x) {
    final r = x.data();
    final status = '${r['status']}';
    return Container(
      margin: const EdgeInsets.only(bottom: DS.s12),
      padding: const EdgeInsets.all(DS.s16),
      decoration: BoxDecoration(color: DS.surface, borderRadius: BorderRadius.circular(DS.rLg), boxShadow: DS.lift),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(recycleSummary(r), style: DS.body(15, w: FontWeight.w800))),
          const SizedBox(width: DS.s8),
          recycleStatusChip(status),
        ]),
        const SizedBox(height: DS.s8),
        _line(Icons.scale_outlined, '${r['weight']}'),
        _line(Icons.event_outlined, recycleWhen(r)),
        _line(Icons.place_outlined, '${r['address']}'),
        if (status == RecycleStatus.pending) ...[
          const SizedBox(height: DS.s12),
          OutlinedButton(
            style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
            onPressed: () async {
              try {
                await x.reference.update({'status': RecycleStatus.cancelled});
                if (context.mounted) showSuccessSnackbar(context, 'Pickup cancelled.');
              } catch (_) {
                if (context.mounted) showErrorSnackbar(context, 'Could not cancel. Try again.');
              }
            },
            child: const Text('Cancel request'),
          ),
        ],
      ]),
    );
  }

  Widget _line(IconData i, String t) => Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(i, size: 16, color: DS.inkSoft),
          const SizedBox(width: 8),
          Expanded(child: Text(t, style: DS.body(13, c: DS.inkSoft))),
        ]),
      );
}
