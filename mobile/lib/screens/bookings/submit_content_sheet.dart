import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/booking.dart';
import '../../models/campaign.dart';
import '../../models/content_item.dart';
import '../../models/enums.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';
import '../../widgets/buttons.dart';
import '../../widgets/common.dart';
import '../../widgets/inputs.dart';

Future<void> showSubmitContentSheet(BuildContext context, Booking booking) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _SubmitSheet(booking: booking),
  );
}

class _SubmitSheet extends StatefulWidget {
  const _SubmitSheet({required this.booking});
  final Booking booking;

  @override
  State<_SubmitSheet> createState() => _SubmitSheetState();
}

class _SubmitSheetState extends State<_SubmitSheet> {
  final _url = TextEditingController();
  ContentType _type = ContentType.reel;
  Platform _platform = Platform.instagram;
  String? _thumbnail;
  bool _busy = false;

  /// Stand-ins for a real picker. Swapping in `image_picker` only changes
  /// where `_thumbnail` comes from.
  static const _samples = [
    'assets/img/content/1.jpg',
    'assets/img/content/2.jpg',
    'assets/img/content/4.jpg',
    'assets/img/content/6.jpg',
    'assets/img/content/8.jpg',
  ];

  @override
  void initState() {
    super.initState();
    final deliverables = widget.booking.campaign.deliverables;
    const fallback = Deliverable(
      count: 1,
      type: ContentType.reel,
      platform: Platform.instagram,
    );
    final next = deliverables.isEmpty ? fallback : deliverables.first;
    _type = next.type;
    _platform = next.platform;
  }

  @override
  void dispose() {
    _url.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _busy = true);
    final state = context.read<AppState>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    await state.submitContent(
      widget.booking.id,
      ContentItem(
        id: 'ct-${DateTime.now().millisecondsSinceEpoch}',
        bookingId: widget.booking.id,
        type: _type,
        platform: _platform,
        thumbnail: _thumbnail ?? _samples.first,
        url: _url.text.trim().isEmpty ? null : _url.text.trim(),
        postedAt: DateTime.now(),
        campaignName: widget.booking.campaign.name,
        venueName: widget.booking.campaign.venue.name,
      ),
    );
    if (!mounted) return;
    navigator.pop();
    messenger.showSnackBar(
      const SnackBar(content: Text('Submitted. The venue has been notified.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      expand: false,
      builder: (context, controller) => Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(
              Insets.page,
              0,
              Insets.page,
              Insets.md,
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text('Submit content', style: AppText.h2),
            ),
          ),
          const Divider(),
          Expanded(
            child: ListView(
              controller: controller,
              padding: const EdgeInsets.all(Insets.page),
              children: [
                const Text('Pick the file', style: AppText.label),
                Gaps.h8,
                SizedBox(
                  height: 96,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _samples.length,
                    separatorBuilder: (_, __) => Gaps.w8,
                    itemBuilder: (_, i) {
                      final path = _samples[i];
                      final selected = _thumbnail == path;
                      return GestureDetector(
                        onTap: () => setState(() => _thumbnail = path),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: Corners.rMd,
                            border: Border.all(
                              color: selected
                                  ? AppColors.accent
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: AppImage(
                            path,
                            width: 74,
                            height: 92,
                            radius: Corners.rSm,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Gaps.h8,
                Text(
                  'A real build swaps this row for the device gallery.',
                  style: AppText.micro,
                ),
                Gaps.h20,
                const Text('Type', style: AppText.label),
                Gaps.h8,
                Wrap(
                  spacing: 8,
                  children: [
                    for (final t in ContentType.values)
                      AppChip(
                        label: t.label,
                        selected: _type == t,
                        onTap: () => setState(() => _type = t),
                      ),
                  ],
                ),
                Gaps.h20,
                const Text('Platform', style: AppText.label),
                Gaps.h8,
                Wrap(
                  spacing: 8,
                  children: [
                    for (final p in Platform.values)
                      AppChip(
                        label: p.label,
                        selected: _platform == p,
                        onTap: () => setState(() => _platform = p),
                      ),
                  ],
                ),
                Gaps.h20,
                AppField(
                  label: 'Link to the post',
                  optional: true,
                  hint: 'Add it once it is live so metrics can be pulled in.',
                  child: AppTextField(
                    controller: _url,
                    hintText: 'https://instagram.com/p/…',
                    keyboardType: TextInputType.url,
                  ),
                ),
              ],
            ),
          ),
          Container(
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.line)),
            ),
            padding: const EdgeInsets.all(Insets.lg),
            child: SafeArea(
              top: false,
              child: AppButton(
                label: 'Submit',
                block: true,
                size: AppButtonSize.lg,
                loading: _busy,
                onPressed: _thumbnail == null ? null : _submit,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
