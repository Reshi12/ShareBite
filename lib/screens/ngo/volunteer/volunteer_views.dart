// ignore_for_file: use_build_context_synchronously
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:spoonshare/models/users/user.dart';
import 'package:spoonshare/utils/ds.dart';
import 'package:spoonshare/widgets/app_field.dart';
import 'package:spoonshare/widgets/form_kit.dart';
import 'package:spoonshare/widgets/snackbar.dart';

/// Shared list of volunteers filtered by `verified`. Used by both the approval queue and the roster.
class VolunteerList extends StatelessWidget {
  const VolunteerList({super.key, required this.title, required this.verified, required this.emptyTitle, required this.emptyBody});
  final String title, emptyTitle, emptyBody;
  final bool verified;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title), leading: const BackButton()),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance.collection('volunteers').where('verified', isEqualTo: verified).snapshots(),
        builder: (context, snap) {
          if (snap.hasError) return const EmptyState(title: 'Could not load', body: 'Check your connection and try again.', icon: Icons.cloud_off_rounded);
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final org = UserProfile().getOrganisation();
          final docs = snap.data!.docs.where((d) => org.isEmpty || d.data()['ngo'] == org).toList();
          if (docs.isEmpty) return EmptyState(title: emptyTitle, body: emptyBody, icon: Icons.groups_rounded);
          return ListView(
            padding: const EdgeInsets.fromLTRB(DS.s20, DS.s8, DS.s20, DS.s32),
            children: docs.map((d) => _row(context, d)).toList(),
          );
        },
      ),
    );
  }

  Widget _row(BuildContext context, QueryDocumentSnapshot<Map<String, dynamic>> d) {
    final v = d.data();
    final name = '${v['fullName'] ?? 'Volunteer'}';
    return Padding(
      padding: const EdgeInsets.only(bottom: DS.s12),
      child: Container(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(DS.rLg), boxShadow: DS.lift),
        child: Material(
          color: DS.surface,
          borderRadius: BorderRadius.circular(DS.rLg),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => VolunteerDetails(doc: d, verified: verified))),
            child: Padding(
              padding: const EdgeInsets.all(DS.s16),
              child: Row(children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: DS.saffronTint,
                  child: Text(name.isEmpty ? '?' : name[0].toUpperCase(), style: DS.display(18, c: DS.saffronDeep)),
                ),
                const SizedBox(width: DS.s16),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: DS.body(15, w: FontWeight.w800)),
                    const SizedBox(height: 2),
                    Text('${v['address'] ?? 'No address'}', maxLines: 1, overflow: TextOverflow.ellipsis, style: DS.body(13, c: DS.inkSoft)),
                  ]),
                ),
                const Icon(Icons.chevron_right_rounded, color: DS.inkSoft),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

class VolunteerDetails extends StatelessWidget {
  const VolunteerDetails({super.key, required this.doc, required this.verified});
  final QueryDocumentSnapshot<Map<String, dynamic>> doc;
  final bool verified;

  Future<void> _approve(BuildContext c) async {
    try {
      await doc.reference.update({'verified': true});
      showSuccessSnackbar(c, 'Volunteer approved.');
      Navigator.pop(c);
    } catch (_) {
      showErrorSnackbar(c, 'Could not approve. Try again.');
    }
  }

  Future<void> _remove(BuildContext c) async {
    final ok = await showDialog<bool>(
      context: c,
      builder: (d) => AlertDialog(
        title: Text(verified ? 'Remove volunteer?' : 'Decline request?'),
        content: const Text('This deletes their volunteer record.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(d, true), child: Text(verified ? 'Remove' : 'Decline')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await doc.reference.delete();
      showSuccessSnackbar(c, verified ? 'Volunteer removed.' : 'Request declined.');
      Navigator.pop(c);
    } catch (_) {
      showErrorSnackbar(c, 'Could not complete. Try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final v = doc.data();
    final b = v['birthday'];
    final rows = <(IconData, String, String)>[
      (Icons.mail_outline_rounded, 'Email', '${v['email'] ?? ''}'),
      (Icons.call_outlined, 'Mobile', '${v['mobileNo'] ?? ''}'),
      (Icons.person_outline_rounded, 'Gender', '${v['gender'] ?? ''}'),
      (Icons.cake_outlined, 'Birthday', b is Timestamp ? DateFormat('d MMM yyyy', 'en_US').format(b.toDate()) : ''),
      (Icons.work_outline_rounded, 'Occupation', '${v['occupation'] ?? ''}'),
      (Icons.link_rounded, 'Profile link', '${v['linkedin'] ?? ''}'),
      (Icons.place_outlined, 'Address', '${v['address'] ?? ''}'),
    ].where((r) => r.$3.isNotEmpty).toList();
    return FormPage(
      title: '${v['fullName'] ?? 'Volunteer'}',
      subtitle: verified ? 'Approved volunteer' : 'Waiting for your approval',
      child: Column(children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(DS.s16),
          decoration: BoxDecoration(color: DS.surface, borderRadius: BorderRadius.circular(DS.rLg), boxShadow: DS.lift),
          child: Column(
            children: rows
                .map((r) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Icon(r.$1, size: 20, color: DS.saffronDeep),
                        const SizedBox(width: DS.s12),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(r.$2, style: DS.body(12, w: FontWeight.w600, c: DS.inkSoft)),
                            Text(r.$3, style: DS.body(14, w: FontWeight.w700)),
                          ]),
                        ),
                        if (r.$2 == 'Mobile')
                          IconButton(icon: const Icon(Icons.call_rounded, color: DS.leaf), onPressed: () => openUrl('tel:${r.$3}')),
                      ]),
                    ))
                .toList(),
          ),
        ),
        const SizedBox(height: DS.s24),
        if (!verified)
          SizedBox(width: double.infinity, child: FilledButton(onPressed: () => _approve(context), child: const Text('Approve volunteer'))),
        if (!verified) const SizedBox(height: DS.s12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(foregroundColor: DS.chili, minimumSize: const Size(0, 52)),
            onPressed: () => _remove(context),
            child: Text(verified ? 'Remove volunteer' : 'Decline request'),
          ),
        ),
      ]),
    );
  }
}
