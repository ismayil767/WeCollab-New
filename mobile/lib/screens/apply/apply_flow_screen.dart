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
import '../../widgets/pills.dart';
import 'apply_success_screen.dart';

/// Apply: Location → Times → Review, with the three-segment progress bar and
/// white cards on the tinted page.
class ApplyFlowScreen extends StatefulWidget {
  const ApplyFlowScreen({super.key, required this.campaign});

  final Campaign campaign;

  @override
  State<ApplyFlowScreen> createState() => _ApplyFlowScreenState();
}

class _ApplyFlowScreenState extends State<ApplyFlowScreen> {
  int _step = 0;
  String? _location;
  final List<DateTime> _slots = [];
  bool _bringGuest = false;
  bool _confirmed = false;
  bool _sending = false;
  final _phone = TextEditingController();
  final _note = TextEditingController();

  // Times step
  late DateTime _day = _firstBookableDay();

  DateTime _firstBookableDay() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + 1);
  }

  @override
  void initState() {
    super.initState();
    _location = widget.campaign.venue.address;
  }

  @override
  void dispose() {
    _phone.dispose();
    _note.dispose();
    super.dispose();
  }

  bool get _canContinue => switch (_step) {
        0 => _location != null,
        1 => _slots.length == 2,
        _ => _confirmed && !_sending,
      };

  void _next() {
    if (_step < 2) {
      setState(() => _step++);
      return;
    }
    _send();
  }

  Future<void> _send() async {
    setState(() => _sending = true);
    final nav = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<AppState>().apply(
            campaignId: widget.campaign.id,
            slots: _slots,
            guests: _bringGuest ? 2 : 1,
            message: _note.text.trim().isEmpty ? null : _note.text.trim(),
          );
      if (!mounted) return;
      nav.pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => ApplySuccessScreen(campaign: widget.campaign),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _sending = false);
      messenger.showSnackBar(
        SnackBar(content: Text('$e'.replaceFirst('Exception: ', ''))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.page,
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(
              title: 'Apply',
              onBack: () {
                if (_step == 0) {
                  Navigator.of(context).maybePop();
                } else {
                  setState(() => _step--);
                }
              },
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Layout.gutter),
              child: Row(
                children: [
                  for (var i = 0; i < 3; i++) ...[
                    Expanded(
                      child: Container(
                        height: 4,
                        decoration: BoxDecoration(
                          color: i <= _step
                              ? AppColors.accent
                              : AppColors.line,
                          borderRadius: Corners.pill,
                        ),
                      ),
                    ),
                    if (i < 2) Gaps.w10,
                  ],
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  Layout.gutter,
                  28,
                  Layout.gutter,
                  24,
                ),
                children: [
                  Text(_titles[_step], style: AppText.title),
                  Gaps.h20,
                  if (_step == 0) _locationStep(),
                  if (_step == 1) ..._timesStep(),
                  if (_step == 2) ..._reviewStep(),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(
                Layout.gutter,
                12,
                Layout.gutter,
                16,
              ),
              child: AppButton(
                label: _step == 2 ? 'Send application' : 'Continue',
                loading: _sending,
                onPressed: _canContinue ? _next : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static const _titles = [
    'Pick a location',
    'Pick two times',
    'Review and send',
  ];

  // ---- Step 1 -----------------------------------------------------------

  Widget _locationStep() {
    final v = widget.campaign.venue;
    return SectionCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          _LocationRow(
            name: v.name,
            address: '${v.address} · ${v.distanceLabel}',
            hours: v.hoursLabel,
            selected: _location == v.address,
            onTap: () => setState(() => _location = v.address),
          ),
        ],
      ),
    );
  }

  // ---- Step 2 -----------------------------------------------------------

  List<Widget> _timesStep() {
    final days = List.generate(
      7,
      (i) => DateTime(_day.year, _day.month, _day.day + i),
    );
    final times = <DateTime>[
      for (var h = 9; h <= 14; h++) ...[
        DateTime(_day.year, _day.month, _day.day, h, 0),
        DateTime(_day.year, _day.month, _day.day, h, 30),
      ],
    ];

    return [
      SectionCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(_monthName(_day), style: AppText.h3),
                ),
                CircleButton(
                  icon: Icons.chevron_left_rounded,
                  size: 32,
                  background: Colors.transparent,
                  onPressed: () => setState(
                    () => _day = DateTime(
                      _day.year,
                      _day.month,
                      _day.day - 7,
                    ).isBefore(_firstBookableDay())
                        ? _firstBookableDay()
                        : DateTime(_day.year, _day.month, _day.day - 7),
                  ),
                ),
                CircleButton(
                  icon: Icons.chevron_right_rounded,
                  size: 32,
                  background: Colors.transparent,
                  onPressed: () => setState(
                    () =>
                        _day = DateTime(_day.year, _day.month, _day.day + 7),
                  ),
                ),
              ],
            ),
            Gaps.h16,
            SizedBox(
              height: 64,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: days.length,
                separatorBuilder: (_, __) => Gaps.w8,
                itemBuilder: (_, i) => _DayPill(
                  date: days[i],
                  selected: _sameDay(days[i], _day),
                  onTap: () => setState(() {
                    _day = days[i];
                  }),
                ),
              ),
            ),
            Gaps.h16,
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final t in times)
                  SizedBox(
                    width: (MediaQuery.of(context).size.width -
                            Layout.gutter * 2 -
                            Layout.cardPadding * 2 -
                            30) /
                        4,
                    child: ChoicePill(
                      label: Fmt.time(t),
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      selected: _slots.any((s) => s == t),
                      badge: _slotIndex(t) == null
                          ? null
                          : CountBadge(_slotIndex(t)! + 1),
                      onTap: () => _toggleSlot(t),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
      Gaps.h16,
      SectionCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Your two times', style: AppText.h3),
            Gaps.h16,
            Row(
              children: [
                Expanded(child: _slotChip(0)),
                Gaps.w12,
                Expanded(child: _slotChip(1)),
              ],
            ),
          ],
        ),
      ),
      if (widget.campaign.guestsAllowed > 1) ...[
        Gaps.h16,
        SectionCard(
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: AppColors.lavender,
                  borderRadius: Corners.tile,
                ),
                child: const Icon(
                  Icons.person_outline_rounded,
                  color: AppColors.accent,
                  size: 20,
                ),
              ),
              Gaps.w12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Bring a guest', style: AppText.bodyStrong),
                    Gaps.h2,
                    Text(
                      'This campaign allows '
                      '+${widget.campaign.guestsAllowed - 1}',
                      style: AppText.sub,
                    ),
                  ],
                ),
              ),
              Switch(
                value: _bringGuest,
                onChanged: (v) => setState(() => _bringGuest = v),
              ),
            ],
          ),
        ),
      ],
    ];
  }

  int? _slotIndex(DateTime t) {
    final i = _slots.indexWhere((s) => s == t);
    return i == -1 ? null : i;
  }

  void _toggleSlot(DateTime t) {
    setState(() {
      final i = _slots.indexWhere((s) => s == t);
      if (i != -1) {
        _slots.removeAt(i);
      } else if (_slots.length < 2) {
        _slots.add(t);
      }
    });
  }

  Widget _slotChip(int index) {
    final filled = index < _slots.length;
    if (!filled) {
      return Container(
        height: 62,
        decoration: BoxDecoration(
          borderRadius: Corners.button,
          border: Border.all(color: AppColors.line2),
        ),
        child: Row(
          children: [
            Gaps.w12,
            _slotNumber(index, muted: true),
            Gaps.w10,
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    index == 0 ? 'First time' : 'Second time',
                    style: AppText.smallStrong,
                  ),
                  Text('Pick one', style: AppText.small),
                ],
              ),
            ),
          ],
        ),
      );
    }
    final slot = _slots[index];
    return Container(
      height: 62,
      decoration: const BoxDecoration(
        color: AppColors.lavender,
        borderRadius: Corners.button,
      ),
      child: Row(
        children: [
          Gaps.w12,
          _slotNumber(index),
          Gaps.w10,
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${Fmt.weekday(slot)} ${Fmt.date(slot)}',
                  style: AppText.smallStrong,
                ),
                Text(Fmt.time(slot), style: AppText.small),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close_rounded, size: 16),
            color: AppColors.body,
            onPressed: () => setState(() => _slots.removeAt(index)),
          ),
        ],
      ),
    );
  }

  Widget _slotNumber(int index, {bool muted = false}) => Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          color: muted ? AppColors.lavender : AppColors.lavenderDeep,
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Text(
          '${index + 1}',
          style: AppText.pill.copyWith(color: AppColors.accent),
        ),
      );

  // ---- Step 3 -----------------------------------------------------------

  List<Widget> _reviewStep() {
    final c = widget.campaign;
    return [
      SectionCard(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            AppImage(
              c.cover,
              width: 56,
              height: 56,
              radius: Corners.tile,
              placeholderSeed: c.venue.name,
            ),
            Gaps.w12,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    c.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.h5,
                  ),
                  Gaps.h2,
                  Text(c.venue.name, style: AppText.sub),
                ],
              ),
            ),
            StatusPill.campaignType(c.type),
          ],
        ),
      ),
      Gaps.h16,
      SectionCard(
        padding: const EdgeInsets.symmetric(horizontal: Layout.cardPadding),
        child: Column(
          children: [
            _ReviewRow(
              label: 'Location',
              value: c.venue.name,
              onChange: () => setState(() => _step = 0),
            ),
            const Divider(height: 1),
            for (var i = 0; i < _slots.length; i++) ...[
              _ReviewRow(
                label: 'Option ${i + 1}',
                value: Fmt.slot(_slots[i]),
                onChange: () => setState(() => _step = 1),
              ),
              const Divider(height: 1),
            ],
            if (c.guestsAllowed > 1) ...[
              _ReviewRow(
                label: 'Guest',
                value: _bringGuest ? '+1 guest' : 'Just me',
                onChange: () => setState(() => _step = 1),
              ),
              const Divider(height: 1),
            ],
            _ReviewRow(label: 'You post', value: _postsLabel(c)),
          ],
        ),
      ),
      Gaps.h16,
      SectionCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Phone number', style: AppText.h5),
            Gaps.h4,
            Text(
              '${c.venue.name} only sees it once your visit is booked.',
              style: AppText.sub,
            ),
            Gaps.h12,
            TextField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              style: AppText.body.copyWith(color: AppColors.ink),
              decoration: const InputDecoration(
                hintText: '+994 55 000 00 00',
                fillColor: AppColors.surfaceAlt,
              ),
            ),
            Gaps.h20,
            Row(
              children: [
                Expanded(
                  child: Text('Note to the venue', style: AppText.h5),
                ),
                Text('Optional', style: AppText.sub),
              ],
            ),
            Gaps.h12,
            TextField(
              controller: _note,
              maxLines: 4,
              style: AppText.body.copyWith(color: AppColors.ink),
              decoration: const InputDecoration(
                hintText:
                    "What you'd like to film, and who your audience is.",
                fillColor: AppColors.surfaceAlt,
              ),
            ),
            Gaps.h16,
            InkWell(
              onTap: () => setState(() => _confirmed = !_confirmed),
              borderRadius: Corners.button,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: _confirmed
                            ? AppColors.amber
                            : AppColors.white,
                        borderRadius: const BorderRadius.all(
                          Radius.circular(7),
                        ),
                        border: Border.all(
                          color: _confirmed
                              ? AppColors.amber
                              : AppColors.line2,
                        ),
                      ),
                      child: _confirmed
                          ? const Icon(
                              Icons.check_rounded,
                              size: 16,
                              color: AppColors.ink,
                            )
                          : null,
                    ),
                    Gaps.w12,
                    Expanded(
                      child: Text(
                        "I'll post ${_postsLabel(c)}"
                        '${c.tagHandle == null ? '' : ', tag ${c.tagHandle}'}',
                        style: AppText.sub.copyWith(color: AppColors.ink),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ];
  }

  String _postsLabel(Campaign c) {
    final parts = c.deliverables.map((d) => d.shortLabel).toList();
    if (parts.isEmpty) return c.offerSummary;
    if (parts.length == 1) return parts.first;
    return '${parts.sublist(0, parts.length - 1).join(', ')} '
        'and ${parts.last}';
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static const _months = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];

  static String _monthName(DateTime d) => _months[d.month - 1];
}

class _DayPill extends StatelessWidget {
  const _DayPill({
    required this.date,
    required this.selected,
    required this.onTap,
  });

  final DateTime date;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.lavender : AppColors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(Radius.circular(22)),
        side: BorderSide(
          color: selected ? AppColors.accent : AppColors.line2,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 56,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                Fmt.weekday(date),
                style: AppText.small.copyWith(
                  color: selected ? AppColors.accent : AppColors.body,
                ),
              ),
              Text(
                '${date.day}',
                style: AppText.h5.copyWith(
                  color: selected ? AppColors.accent : AppColors.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LocationRow extends StatelessWidget {
  const _LocationRow({
    required this.name,
    required this.address,
    required this.hours,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final String address;
  final String hours;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: Corners.card,
      child: Padding(
        padding: const EdgeInsets.all(Layout.cardPadding),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: AppText.bodyStrong),
                  Gaps.h2,
                  Text(address, style: AppText.sub),
                  Gaps.h2,
                  Text(
                    hours,
                    style: AppText.sub.copyWith(color: AppColors.green),
                  ),
                ],
              ),
            ),
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: selected ? AppColors.accent : AppColors.line2,
            ),
          ],
        ),
      ),
    );
  }
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow({
    required this.label,
    required this.value,
    this.onChange,
  });

  final String label;
  final String value;
  final VoidCallback? onChange;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        children: [
          SizedBox(
            width: 84,
            child: Text(label, style: AppText.body),
          ),
          Expanded(
            child: Text(
              value,
              style: AppText.bodyStrong,
            ),
          ),
          if (onChange != null)
            LinkButton(label: 'Change', onPressed: onChange),
        ],
      ),
    );
  }
}
