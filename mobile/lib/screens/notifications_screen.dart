import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/notification.dart';
import '../state/app_state.dart';
import '../theme/colors.dart';
import '../theme/spacing.dart';
import '../theme/typography.dart';
import '../util/format.dart';
import '../widgets/common.dart';
import 'bookings/booking_detail_screen.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final items = state.notifications;

    return Scaffold(
      backgroundColor: AppColors.page,
      appBar: AppBar(title: const Text('Notifications')),
      body: items.isEmpty
          ? const EmptyState(
              icon: Icons.notifications_none_rounded,
              title: 'All quiet',
              body: 'Invites, accepted applications and deadlines land here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.all(Insets.page),
              itemCount: items.length,
              separatorBuilder: (_, __) => Gaps.h8,
              itemBuilder: (context, i) {
                final n = items[i];
                return AppCard(
                  color: n.read ? AppColors.white : AppColors.accentSoft,
                  border: n.read ? AppColors.line : const Color(0xFFD9CCE9),
                  padding: const EdgeInsets.all(Insets.md),
                  onTap: () {
                    state.markNotificationRead(n.id);
                    if (n.bookingId != null) {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              BookingDetailScreen(bookingId: n.bookingId!),
                        ),
                      );
                    }
                  },
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: n.read ? AppColors.tint : AppColors.white,
                          borderRadius: Corners.rSm,
                        ),
                        child: Icon(
                          _icon(n.kind),
                          size: 17,
                          color: AppColors.accent,
                        ),
                      ),
                      Gaps.w12,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(n.title, style: AppText.label),
                            Gaps.h4,
                            Text(n.body, style: AppText.bodySm),
                            Gaps.h6,
                            Text(Fmt.relative(n.at), style: AppText.micro),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  static IconData _icon(AppNotificationKind kind) => switch (kind) {
        AppNotificationKind.accepted => Icons.check_circle_outline_rounded,
        AppNotificationKind.declined => Icons.cancel_outlined,
        AppNotificationKind.invite => Icons.mail_outline_rounded,
        AppNotificationKind.reminder => Icons.timer_outlined,
        AppNotificationKind.proposal => Icons.event_repeat_outlined,
        AppNotificationKind.content => Icons.play_circle_outline,
        AppNotificationKind.system => Icons.campaign_outlined,
      };
}
