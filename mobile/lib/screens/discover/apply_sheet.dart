import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/campaign.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';
import '../../util/format.dart';
import '../../widgets/buttons.dart';
import '../../widgets/common.dart';
import '../../widgets/inputs.dart';

Future<void> showApplySheet(BuildContext context, Campaign campaign) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _ApplySheet(campaign: campaign),
  );
}

/// Apply in two steps: pick visit times, then add a note and send.
class _ApplySheet extends StatefulWidget {
  const _ApplySheet({required this.campaign});
  final Campaign campaign;

  @override
  State<_ApplySheet> createState() => _ApplySheetState();
}

class _ApplySheetState extends State<_ApplySheet> {
  final _message = TextEditingController();
  final _slots = <DateTime>[];
  int _guests = 1;
  int _step = 0;
  bool _busy = false;

  static const _times = [12, 14, 16, 18, 20];

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  List<DateTime> get _days {
    final now = DateTime.now();
    return List.generate(
      14,
      (i) => DateTime(now.year, now.month, now.day + i + 1),
    );
  }

  void _toggleSlot(DateTime slot) {
    setState(() {
      final existing = _slots.indexWhere((s) => s == slot);
      if (existing != -1) {
        _slots.removeAt(existing);
      } else if (_slots.length < 3) {
        _slots.add(slot);
      }
    });
  }

  Future<void> _send() async {
    setState(() => _busy = true);
    final state = context.read<AppState>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    await state.apply(
      campaignId: widget.campaign.id,
      slots: List.of(_slots)..sort(),
      guests: _guests,
      message: _message.text.trim().isEmpty ? null : _message.text.trim(),
    );
    if (!mounted) return;
    navigator
      ..pop()
      ..pop();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          'Applied to ${widget.campaign.venue.name}. '
          'You will hear back within 6 days.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Insets.page,
              0,
              Insets.page,
              Insets.md,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _step == 0 ? 'Pick your times' : 'Add a note',
                        style: AppText.h2,
                      ),
                      Gaps.h4,
                      Text(
                        _step == 0
                            ? 'Choose up to three slots that work for you.'
                            : 'Tell ${widget.campaign.venue.name} why you fit.',
                        style: AppText.caption,
                      ),
                    ],
                  ),
                ),
                Text('${_step + 1}/2', style: AppText.caption),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: _step == 0
                ? _SlotPicker(
                    controller: scrollController,
                    days: _days,
                    times: _times,
                    selected: _slots,
                    onToggle: _toggleSlot,
                    guests: _guests,
                    guestsAllowed: widget.campaign.guestsAllowed,
                    onGuests: (g) => setState(() => _guests = g),
                  )
                : _Review(
                    controller: scrollController,
                    campaign: widget.campaign,
                    slots: _slots,
                    guests: _guests,
                    message: _message,
                  ),
          ),
          Container(
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.line)),
            ),
            padding: const EdgeInsets.all(Insets.lg),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  if (_step == 1) ...[
                    AppButton(
                      label: 'Back',
                      variant: AppButtonVariant.secondary,
                      size: AppButtonSize.lg,
                      onPressed: () => setState(() => _step = 0),
                    ),
                    Gaps.w12,
                  ],
                  Expanded(
                    child: AppButton(
                      label: _step == 0 ? 'Continue' : 'Send application',
                      block: true,
                      size: AppButtonSize.lg,
                      loading: _busy,
                      onPressed: _step == 0
                          ? (_slots.isEmpty
                              ? null
                              : () => setState(() => _step = 1))
                          : _send,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SlotPicker extends StatelessWidget {
  const _SlotPicker({
    required this.controller,
    required this.days,
    required this.times,
    required this.selected,
    required this.onToggle,
    required this.guests,
    required this.guestsAllowed,
    required this.onGuests,
  });

  final ScrollController controller;
  final List<DateTime> days;
  final List<int> times;
  final List<DateTime> selected;
  final ValueChanged<DateTime> onToggle;
  final int guests;
  final int guestsAllowed;
  final ValueChanged<int> onGuests;

  @override
  Widget build(BuildContext context) {
    return ListView(
      controller: controller,
      padding: const EdgeInsets.all(Insets.page),
      children: [
        if (guestsAllowed > 1) ...[
          const Text('Who is coming', style: AppText.label),
          Gaps.h8,
          Row(
            children: [
              for (var g = 1; g <= guestsAllowed; g++)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: AppChip(
                    label: g == 1 ? 'Just me' : '$g people',
                    selected: guests == g,
                    onTap: () => onGuests(g),
                  ),
                ),
            ],
          ),
          Gaps.h20,
        ],
        Row(
          children: [
            const Expanded(
              child: Text('Times that work for you', style: AppText.label),
            ),
            Text('${selected.length}/3', style: AppText.caption),
          ],
        ),
        Gaps.h12,
        for (final day in days)
          Padding(
            padding: const EdgeInsets.only(bottom: Insets.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${Fmt.weekday(day)} ${Fmt.date(day)}',
                  style: AppText.caption,
                ),
                Gaps.h8,
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final h in times)
                      Builder(
                        builder: (_) {
                          final slot = DateTime(
                            day.year,
                            day.month,
                            day.day,
                            h,
                          );
                          final isSelected = selected.contains(slot);
                          return AppChip(
                            label:
                                '${h.toString().padLeft(2, '0')}:00',
                            selected: isSelected,
                            onTap: () => onToggle(slot),
                          );
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Review extends StatelessWidget {
  const _Review({
    required this.controller,
    required this.campaign,
    required this.slots,
    required this.guests,
    required this.message,
  });

  final ScrollController controller;
  final Campaign campaign;
  final List<DateTime> slots;
  final int guests;
  final TextEditingController message;

  @override
  Widget build(BuildContext context) {
    final sorted = List.of(slots)..sort();
    return ListView(
      controller: controller,
      padding: const EdgeInsets.all(Insets.page),
      children: [
        AppCard(
          color: AppColors.soft,
          child: Column(
            children: [
              DetailRow(
                icon: Icons.storefront_outlined,
                label: 'Venue',
                value: campaign.venue.shortLabel,
              ),
              DetailRow(
                icon: Icons.local_offer_outlined,
                label: 'Offer',
                value: campaign.name,
              ),
              DetailRow(
                icon: Icons.group_outlined,
                label: 'Guests',
                value: guests == 1 ? 'Just me' : '$guests people',
              ),
              DetailRow(
                icon: Icons.event_outlined,
                label: 'Times offered',
                value: '',
                valueWidget: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final s in sorted)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 2),
                        child: Text(Fmt.slot(s), style: AppText.label),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Gaps.h20,
        AppField(
          label: 'Message to the venue',
          optional: true,
          hint: 'A line or two about what you would shoot.',
          child: AppTextField(
            controller: message,
            hintText: 'I would focus on the pour-over bar and the terrace…',
            maxLines: 5,
            minLines: 4,
          ),
        ),
        Gaps.h20,
        Container(
          padding: const EdgeInsets.all(Insets.md),
          decoration: const BoxDecoration(
            color: AppColors.accentSoft,
            borderRadius: Corners.rMd,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.lock_clock_outlined,
                size: 16,
                color: AppColors.accent,
              ),
              Gaps.w8,
              Expanded(
                child: Text(
                  'Applications expire after 6 days. If the venue proposes a '
                  'different time, you will get a notification.',
                  style: AppText.bodySm.copyWith(color: AppColors.accent),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
