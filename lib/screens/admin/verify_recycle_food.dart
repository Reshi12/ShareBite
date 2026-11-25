// ignore_for_file: use_build_context_synchronously
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:spoonshare/screens/recycle/my_pickups.dart';
import 'package:spoonshare/screens/recycle/recycle_data.dart';
import 'package:spoonshare/utils/ds.dart';
import 'package:spoonshare/widgets/app_field.dart';
import 'package:spoonshare/widgets/form_kit.dart';
import 'package:spoonshare/widgets/snackbar.dart';

/// Admin queue for recycling pickups: Pending → Scheduled → Collected.
class VerifyRecycleFood extends StatefulWidget {
  const VerifyRecycleFood({Key? key}) : super(key: key);

  @override
  State<VerifyRecycleFood> createState() => _VerifyRecycleFoodState();
}

class _VerifyRecycleFoodState extends State<VerifyRecycleFood> {
  static const _tabs = [
    ('Pending', RecycleStatus.pending),
    ('Scheduled', RecycleStatus.scheduled),
    ('Done', RecycleStatus.completed),
  ];
  String _tab = RecycleStatus.pending;

  Future<void> _set(DocumentReference ref, String status, String ok) async {
    try {
      await ref.update({'status': status});
      if (mounted) showSuccessSnackbar(context, ok);
    } catch (_) {
      if (mounted) showErrorSnackbar(context, 'Could not update. Try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recycle pickups'), leading: const BackButton()),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(DS.s20, DS.s4, DS.s20, DS.s12),
          child: Row(
            children: _tabs.map((t) {
              final on = _tab == t.$2;
              return Padding(
                padding: const EdgeInsets.only(right: DS.s8),
                child: ChoiceChip(
                  label: Text(t.$1),
                  selected: on,
                  onSelected: (_) => setState(() => _tab = t.$2),
                  showCheckmark: false,
                  selectedColor: DS.saffron,
                ),
              );
            }).toList(),
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: recycleRequests().where('status', isEqualTo: _tab).snapshots(),
            builder: (context, snap) {
              if (!snap.hasData) return const Center(child: CircularProgressIndicator());
              final docs = [...snap.data!.docs]..sort((a, b) => '${a.data()['date']}'.compareTo('${b.data()['date']}'));
              if (docs.isEmpty) {
                return EmptyState(
                  title: _tab == RecycleStatus.pending ? 'Nothing waiting' : 'Nothing here yet',
                  body: 'Recycling requests in this state show up here.',
                  icon: Icons.recycling_rounded,
                );
              }
              return ListView(
                padding: const EdgeInsets.fromLTRB(DS.s20, 0, DS.s20, DS.s32),
                children: docs.map(_card).toList(),
              );
            },
          ),
        ),
      ]),
    );
  }

  Widget _card(QueryDocumentSnapshot<Map<String, dynamic>> x) {
    final r = x.data();
    final status = '${r['status']}';
    final phone = '${r['phone'] ?? ''}';
    return Container(
      margin: const EdgeInsets.only(bottom: DS.s12),
      padding: const EdgeInsets.all(DS.s16),
      decoration: BoxDecoration(color: DS.surface, borderRadius: BorderRadius.circular(DS.rLg), boxShadow: DS.lift),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(recycleSummary(r), style: DS.body(15, w: FontWeight.w800))),
          recycleStatusChip(status),
        ]),
        const SizedBox(height: DS.s8),
        Text('${r['fullName'] ?? ''}  •  ${r['weight']}', style: DS.body(13, w: FontWeight.w600)),
        const SizedBox(height: 4),
        Text(recycleWhen(r), style: DS.body(13, c: DS.inkSoft)),
        const SizedBox(height: 4),
        Text('${r['address']}', style: DS.body(13, c: DS.inkSoft)),
        if ('${r['notes'] ?? ''}'.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text('“${r['notes']}”', style: DS.body(13, c: DS.inkSoft)),
        ],
        if (phone.isNotEmpty)
          InkWell(
            onTap: () => openUrl('tel:$phone'),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.call_outlined, size: 16, color: DS.saffronDeep),
                const SizedBox(width: 6),
                Text(phone, style: DS.body(13, w: FontWeight.w700, c: DS.saffronDeep)),
              ]),
            ),
          ),
        const SizedBox(height: DS.s8),
        if (status == RecycleStatus.pending)
          Row(children: [
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
                onPressed: () => _set(x.reference, RecycleStatus.rejected, 'Request declined.'),
                child: const Text('Decline'),
              ),
            ),
            const SizedBox(width: DS.s12),
            Expanded(
              child: FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
                onPressed: () => _set(x.reference, RecycleStatus.scheduled, 'Pickup scheduled.'),
                child: const Text('Schedule'),
              ),
            ),
          ])
        else if (status == RecycleStatus.scheduled)
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
              onPressed: () => _set(x.reference, RecycleStatus.completed, 'Marked as collected.'),
              child: const Text('Mark as collected'),
            ),
          ),
      ]),
    );
  }
}
