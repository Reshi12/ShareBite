import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:spoonshare/services/requests.dart';
import 'package:spoonshare/utils/ds.dart';
import 'package:spoonshare/widgets/app_field.dart';
import 'package:spoonshare/widgets/snackbar.dart';

/// The "request this meal" card (for visitors) or the request inbox (for hosts).
class RequestSection extends StatefulWidget {
  const RequestSection({super.key, required this.data});
  final Map<String, dynamic> data;

  @override
  State<RequestSection> createState() => _RequestSectionState();
}

class _RequestSectionState extends State<RequestSection> {
  bool _busy = false;

  Map<String, dynamic> get d => widget.data;
  String get id => d['id'] as String;

  Future<void> _run(Future<void> Function() job, {String? ok}) async {
    setState(() => _busy = true);
    try {
      await job();
      if (ok != null && mounted) showSuccessSnackbar(context, ok);
    } catch (_) {
      if (mounted) showErrorSnackbar(context, 'That did not go through. Check your connection and try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (d['id'] == null) return const SizedBox.shrink();
    return RequestService.canManage(d) ? _host() : _visitor();
  }

  // ---------------------------------------------------------------- visitor

  Widget _visitor() {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: RequestService.myRequest(id),
      builder: (context, snap) {
        final status = snap.data?.data()?['status'] as String?;
        if (d['closed'] == true && status == null) {
          return _panel(Icons.block_rounded, DS.inkSoft, 'This post is closed',
              'The host is no longer sharing this meal.', null);
        }
        switch (status) {
          case null:
            return _panel(
              Icons.front_hand_rounded,
              DS.saffronDeep,
              'Want this meal?',
              'Send a request. The host will confirm, then you can collect it.',
              BusyButton(label: 'Request this meal', busy: _busy, onPressed: () => _run(() => RequestService.request(d), ok: 'Request sent.')),
            );
          case RequestStatus.pending:
            return _panel(
              Icons.hourglass_top_rounded,
              DS.saffronDeep,
              'Request sent',
              'Waiting for the host to confirm.',
              OutlinedButton(
                onPressed: _busy ? null : () => _run(() => RequestService.cancel(id), ok: 'Request cancelled.'),
                child: const Text('Cancel request'),
              ),
            );
          case RequestStatus.accepted:
            return _panel(Icons.check_circle_rounded, DS.leaf, 'You are confirmed',
                'Go to the address below and collect your meal. Use Get directions to navigate.', null);
          case RequestStatus.collected:
            return _panel(Icons.celebration_rounded, DS.leaf, 'Collected', 'Enjoy your meal. Thank you for using ShareBite.', null);
          default: // declined
            return _panel(
              Icons.cancel_rounded,
              DS.chili,
              'Not available this time',
              'The host could not confirm your request.',
              OutlinedButton(
                onPressed: _busy ? null : () => _run(() => RequestService.cancel(id)),
                child: const Text('Remove'),
              ),
            );
        }
      },
    );
  }

  // ------------------------------------------------------------------- host

  Widget _host() {
    final closed = d['closed'] == true;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Requests', style: DS.display(20, w: FontWeight.w700)),
      const SizedBox(height: DS.s12),
      StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: RequestService.requestsFor(id),
        builder: (context, snap) {
          final docs = snap.data?.docs ?? [];
          if (snap.connectionState == ConnectionState.waiting && docs.isEmpty) {
            return const Padding(padding: EdgeInsets.all(DS.s16), child: Center(child: CircularProgressIndicator()));
          }
          if (docs.isEmpty) {
            return _panel(Icons.inbox_rounded, DS.inkSoft, 'No requests yet', 'People who ask for this meal will show up here.', null);
          }
          return Column(children: docs.map((x) => _requestTile(x.id, x.data())).toList());
        },
      ),
      const SizedBox(height: DS.s12),
      OutlinedButton.icon(
        onPressed: _busy ? null : () => _run(() => RequestService.setClosed(id, !closed), ok: closed ? 'Post reopened.' : 'Post closed.'),
        icon: Icon(closed ? Icons.lock_open_rounded : Icons.lock_outline_rounded, size: 18),
        label: Text(closed ? 'Reopen this post' : 'Close this post'),
      ),
    ]);
  }

  Widget _requestTile(String requesterId, Map<String, dynamic> r) {
    final status = r['status'] as String? ?? RequestStatus.pending;
    final name = (r['name'] as String?)?.trim().isNotEmpty == true ? r['name'] as String : 'Someone nearby';
    final phone = (r['phone'] as String?) ?? '';
    return Container(
      margin: const EdgeInsets.only(bottom: DS.s12),
      padding: const EdgeInsets.all(DS.s16),
      decoration: BoxDecoration(color: DS.surface, borderRadius: BorderRadius.circular(DS.rMd), boxShadow: DS.lift),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(name, style: DS.body(15, w: FontWeight.w800))),
          _chip(status),
        ]),
        if (phone.isNotEmpty) ...[
          const SizedBox(height: 4),
          InkWell(
            onTap: () => openUrl('tel:$phone'),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.call_outlined, size: 16, color: DS.saffronDeep),
                const SizedBox(width: 6),
                Text(phone, style: DS.body(13, w: FontWeight.w700, c: DS.saffronDeep)),
              ]),
            ),
          ),
        ],
        if (status == RequestStatus.pending || status == RequestStatus.accepted) ...[
          const SizedBox(height: DS.s12),
          Row(children: [
            if (status == RequestStatus.pending) ...[
              Expanded(
                child: OutlinedButton(
                  onPressed: _busy ? null : () => _run(() => RequestService.setStatus(id, requesterId, RequestStatus.declined)),
                  style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
                  child: const Text('Decline'),
                ),
              ),
              const SizedBox(width: DS.s12),
              Expanded(
                child: FilledButton(
                  onPressed: _busy ? null : () => _run(() => RequestService.setStatus(id, requesterId, RequestStatus.accepted), ok: 'Request accepted.'),
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
                  child: const Text('Accept'),
                ),
              ),
            ] else
              Expanded(
                child: FilledButton(
                  onPressed: _busy ? null : () => _run(() => RequestService.setStatus(id, requesterId, RequestStatus.collected), ok: 'Marked as collected.'),
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
                  child: const Text('Mark as collected'),
                ),
              ),
          ]),
        ],
      ]),
    );
  }

  // ---------------------------------------------------------------- shared

  Widget _chip(String status) {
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

  Widget _panel(IconData icon, Color color, String title, String body, Widget? action) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(DS.s20),
        decoration: BoxDecoration(color: DS.surface, borderRadius: BorderRadius.circular(DS.rLg), boxShadow: DS.lift),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(icon, color: color),
            const SizedBox(width: DS.s12),
            Expanded(child: Text(title, style: DS.display(18, w: FontWeight.w700))),
          ]),
          const SizedBox(height: DS.s8),
          Text(body, style: DS.body(13, c: DS.inkSoft)),
          if (action != null) ...[const SizedBox(height: DS.s16), SizedBox(width: double.infinity, child: action)],
        ]),
      );
}
