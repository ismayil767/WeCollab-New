import 'package:flutter/material.dart';

import '../../models/booking.dart';
import '../../models/enums.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';
import '../../util/format.dart';
import '../../widgets/badges.dart';
import '../../widgets/common.dart';

class BookingCard extends StatelessWidget {
  const BookingCard({
    super.key,
    required this.booking,
    required this.onTap,
  });

  final Booking booking;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = booking.campaign;
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(Insets.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppImage(
                c.cover,
                width: 64,
                height: 64,
                radius: Corners.rMd,
              ),
              Gaps.w12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c.venue.shortLabel,
                      style: AppText.caption,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Gaps.h4,
                    Text(
                      c.name,
                      style: AppText.h3.copyWith(fontSize: 15.5),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Gaps.h8,
                    Row(
                      children: [
                        AppBadge.bookingStatus(booking.status),
                        if (booking.invited) ...[
                          Gaps.w6,
                          const AppBadge(
                            'Invited',
                            tone: BadgeTone.accent,
                            icon: Icons.mail_outline_rounded,
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (_footer != null) ...[
            const Divider(height: 20),
            _footer!,
          ],
        ],
      ),
    );
  }

  Widget? get _footer {
    switch (booking.status) {
      case BookingStatus.applied:
        if (booking.proposedSlots.isNotEmpty) {
          return const _FooterLine(
            icon: Icons.event_repeat_outlined,
            text: 'The venue proposed new times — your move',
            tone: AppColors.primaryInk,
          );
        }
        if (booking.invited) {
          return const _FooterLine(
            icon: Icons.mail_outline_rounded,
            text: 'You were invited — respond to accept',
            tone: AppColors.accent,
          );
        }
        return _FooterLine(
          icon: Icons.hourglass_empty_rounded,
          text: booking.expiresAt == null
              ? 'Waiting on the venue'
              : 'Waiting on the venue · '
                  '${Fmt.countdown(booking.expiresAt!)}',
        );
      case BookingStatus.upcoming:
        return _FooterLine(
          icon: Icons.event_available_outlined,
          text: booking.visitAt == null
              ? 'Visit to be confirmed'
              : 'Visit ${Fmt.slot(booking.visitAt!)}',
          tone: AppColors.info,
        );
      case BookingStatus.inProgress:
        final left =
            booking.deliverablesRequired - booking.deliverablesSubmitted;
        return _FooterLine(
          icon: Icons.upload_outlined,
          text: booking.contentDueAt == null
              ? '$left to submit'
              : '$left to submit · due '
                  '${Fmt.date(booking.contentDueAt!)}',
          tone: AppColors.accent,
        );
      case BookingStatus.completed:
        return _FooterLine(
          icon: Icons.check_circle_outline_rounded,
          text: '${booking.content.length} pieces delivered',
          tone: AppColors.success,
        );
      default:
        final reason = booking.declineReason ?? booking.cancelReason;
        return reason == null
            ? null
            : _FooterLine(icon: Icons.info_outline_rounded, text: reason);
    }
  }
}

class _FooterLine extends StatelessWidget {
  const _FooterLine({
    required this.icon,
    required this.text,
    this.tone = AppColors.muted,
  });

  final IconData icon;
  final String text;
  final Color tone;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: tone),
        Gaps.w8,
        Expanded(
          child: Text(
            text,
            style: AppText.caption.copyWith(color: tone),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
