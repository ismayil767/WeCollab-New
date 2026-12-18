import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/booking.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';
import '../../widgets/common.dart';
import 'booking_card.dart';
import 'booking_detail_screen.dart';

class BookingsScreen extends StatelessWidget {
  const BookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    final tabs = <({String label, List<Booking> items, String emptyTitle, String emptyBody})>[
      (
        label: 'Applied',
        items: state.openApplications,
        emptyTitle: 'No open applications',
        emptyBody: 'Apply from Discover and they will show up here.',
      ),
      (
        label: 'Upcoming',
        items: state.upcoming,
        emptyTitle: 'Nothing booked yet',
        emptyBody: 'Once a venue accepts you, the visit lands here.',
      ),
      (
        label: 'To deliver',
        items: state.inProgress,
        emptyTitle: 'Nothing due',
        emptyBody: 'Deliverables appear here after you visit.',
      ),
      (
        label: 'Done',
        items: [...state.completed, ...state.archived],
        emptyTitle: 'No history yet',
        emptyBody: 'Completed and closed collabs are kept here.',
      ),
    ];

    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
        backgroundColor: AppColors.page,
        appBar: AppBar(
          toolbarHeight: 62,
          title: const Padding(
            padding: EdgeInsets.only(left: 4),
            child: Text('Your collabs', style: AppText.h1),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(46),
            child: Align(
              alignment: Alignment.centerLeft,
              child: TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                padding: const EdgeInsets.symmetric(horizontal: Insets.md),
                tabs: [
                  for (final t in tabs)
                    Tab(
                      height: 44,
                      child: Row(
                        children: [
                          Text(t.label),
                          if (t.items.isNotEmpty) ...[
                            Gaps.w6,
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 1,
                              ),
                              decoration: const BoxDecoration(
                                color: AppColors.tint,
                                borderRadius: Corners.rPill,
                              ),
                              child: Text(
                                '${t.items.length}',
                                style: AppText.micro.copyWith(
                                  color: AppColors.ink3,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        body: TabBarView(
          children: [
            for (final t in tabs)
              _BookingList(
                items: t.items,
                emptyTitle: t.emptyTitle,
                emptyBody: t.emptyBody,
                onRefresh: state.refresh,
              ),
          ],
        ),
      ),
    );
  }
}

class _BookingList extends StatelessWidget {
  const _BookingList({
    required this.items,
    required this.emptyTitle,
    required this.emptyBody,
    required this.onRefresh,
  });

  final List<Booking> items;
  final String emptyTitle;
  final String emptyBody;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return EmptyState(
        icon: Icons.inbox_outlined,
        title: emptyTitle,
        body: emptyBody,
      );
    }
    return RefreshIndicator(
      color: AppColors.accent,
      onRefresh: onRefresh,
      child: ListView.separated(
        padding: const EdgeInsets.all(Insets.page),
        itemCount: items.length,
        separatorBuilder: (_, __) => Gaps.h12,
        itemBuilder: (context, i) => BookingCard(
          booking: items[i],
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => BookingDetailScreen(bookingId: items[i].id),
            ),
          ),
        ),
      ),
    );
  }
}
