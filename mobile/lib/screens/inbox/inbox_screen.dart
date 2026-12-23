import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/notification.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';
import '../../util/format.dart';
import '../../widgets/buttons.dart';
import '../../widgets/common.dart';
import '../../widgets/pills.dart';
import '../collabs/booking_detail_screen.dart';

/// Inbox: All / Needs action, grouped by day, each row a pastel avatar with a
/// small kind badge, a bold venue name and a purple action link.
class InboxScreen extends StatefulWidget {
  const InboxScreen({super.key});

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> {
  bool _needsActionOnly = false;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final all = [...state.notifications]..sort((a, b) => b.at.compareTo(a.at));
    final items =
        _needsActionOnly ? all.where((n) => n.kind.needsAction).toList() : all;
    final actionCount = all.where((n) => n.kind.needsAction).length;

    return Container(
      color: AppColors.white,
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Layout.gutter,
                12,
                Layout.gutter,
                0,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(child: Text('Inbox', style: AppText.title)),
                  LinkButton(
                    label: 'Mark all read',
                    onPressed: () {
                      for (final n in all.where((n) => !n.read)) {
                        context.read<AppState>().markNotificationRead(n.id);
                      }
                    },
                  ),
                ],
              ),
            ),
            Gaps.h20,
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Layout.gutter),
              child: Row(
                children: [
                  SegmentPill(
                    label: 'All',
                    selected: !_needsActionOnly,
                    onTap: () => setState(() => _needsActionOnly = false),
                  ),
                  Gaps.w10,
                  SegmentPill(
                    label: 'Needs action',
                    count: actionCount,
                    selected: _needsActionOnly,
                    onTap: () => setState(() => _needsActionOnly = true),
                  ),
                ],
              ),
            ),
            Gaps.h20,
            Expanded(
              child: items.isEmpty
                  ? const EmptyState(
                      icon: Icons.inbox_outlined,
                      title: 'Nothing to read',
                      body:
                          'Invites, replies and content checks from venues '
                          'arrive here.',
                    )
                  : ListView(
                      padding: const EdgeInsets.only(
                        bottom: Layout.navClearance,
                      ),
                      children: _grouped(items),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _grouped(List<AppNotification> items) {
    final out = <Widget>[];
    String? group;
    for (var i = 0; i < items.length; i++) {
      final n = items[i];
      final g = Fmt.dayGroup(n.at);
      if (g != group) {
        group = g;
        out.add(
          Padding(
            padding: EdgeInsets.fromLTRB(
              Layout.gutter,
              out.isEmpty ? 0 : 24,
              Layout.gutter,
              12,
            ),
            child: Text(g, style: AppText.eyebrow),
          ),
        );
      } else {
        out.add(
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: Layout.gutter),
            child: Divider(height: 1),
          ),
        );
      }
      out.add(_InboxRow(item: n));
    }
    return out;
  }
}

class _InboxRow extends StatelessWidget {
  const _InboxRow({required this.item});

  final AppNotification item;

  (IconData, Color, Color) get _badge => switch (item.kind) {
        InboxKind.changeRequested => (
            Icons.priority_high_rounded,
            AppColors.roseSoft,
            AppColors.rose,
          ),
        InboxKind.newTimes => (
            Icons.schedule_rounded,
            AppColors.lavender,
            AppColors.accent,
          ),
        InboxKind.contentFound ||
        InboxKind.accepted =>
          (Icons.check_rounded, AppColors.greenSoft, AppColors.green),
        InboxKind.invited => (
            Icons.mail_outline_rounded,
            AppColors.lavender,
            AppColors.accent,
          ),
        InboxKind.rated => (
            Icons.star_rounded,
            AppColors.sand,
            AppColors.amberInk,
          ),
        InboxKind.declined => (
            Icons.close_rounded,
            AppColors.line,
            AppColors.body,
          ),
        _ => (
            Icons.notifications_none_rounded,
            AppColors.lavender,
            AppColors.accent,
          ),
      };

  @override
  Widget build(BuildContext context) {
    final (icon, badgeBg, badgeFg) = _badge;

    return InkWell(
      onTap: () {
        context.read<AppState>().markNotificationRead(item.id);
        if (item.bookingId != null) {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) =>
                  BookingDetailScreen(bookingId: item.bookingId!),
            ),
          );
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Layout.gutter,
          vertical: 16,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Avatar(name: item.venueName, size: 46),
                Positioned(
                  right: -2,
                  bottom: -2,
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: badgeBg,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.white, width: 2),
                    ),
                    child: Icon(icon, size: 11, color: badgeFg),
                  ),
                ),
              ],
            ),
            Gaps.w12,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: item.venueName,
                          style: AppText.h5,
                        ),
                        TextSpan(
                          text: ' ${item.title}',
                          style: AppText.body.copyWith(color: AppColors.ink),
                        ),
                      ],
                    ),
                  ),
                  if (item.body != null) ...[
                    Gaps.h4,
                    Text(
                      item.kind == InboxKind.changeRequested ||
                              item.kind == InboxKind.rated
                          ? '“${item.body}”'
                          : item.body!,
                      style: AppText.body,
                    ),
                  ],
                  if (item.actionLabel != null) ...[
                    Gaps.h6,
                    Text(
                      item.actionLabel!,
                      style: AppText.bodyStrong
                          .copyWith(color: AppColors.accent),
                    ),
                  ],
                ],
              ),
            ),
            Gaps.w8,
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  children: [
                    Text(Fmt.inboxTime(item.at), style: AppText.sub),
                    if (!item.read) ...[
                      Gaps.w6,
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppColors.accent,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
