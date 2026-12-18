import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/booking.dart';
import '../../models/content_item.dart';
import '../../models/enums.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';
import '../../widgets/buttons.dart';
import '../../widgets/pills.dart';

Future<void> showSubmitContentSheet(BuildContext context, Booking booking) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.white,
    builder: (_) => SubmitContentSheet(booking: booking),
  );
}

/// Collabs / Add reel: pick a type, paste the link, send it to the venue.
class SubmitContentSheet extends StatefulWidget {
  const SubmitContentSheet({super.key, required this.booking});

  final Booking booking;

  @override
  State<SubmitContentSheet> createState() => _SubmitContentSheetState();
}

class _SubmitContentSheetState extends State<SubmitContentSheet> {
  late ContentType _type =
      widget.booking.campaign.deliverables.first.type;
  late Platform _platform =
      widget.booking.campaign.deliverables.first.platform;
  final _url = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _url.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _busy = true);
    final state = context.read<AppState>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    await state.submitContent(
      widget.booking.id,
      ContentItem(
        id: 'ct-${DateTime.now().millisecondsSinceEpoch}',
        bookingId: widget.booking.id,
        type: _type,
        platform: _platform,
        thumbnail: widget.booking.campaign.cover,
        url: _url.text.trim(),
        postedAt: DateTime.now(),
        campaignName: widget.booking.campaign.name,
        venueName: widget.booking.campaign.venue.name,
      ),
    );
    navigator.pop();
    messenger.showSnackBar(
      const SnackBar(content: Text('Sent to the venue')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        Layout.gutter,
        8,
        Layout.gutter,
        inset + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Add content', style: AppText.title),
          Gaps.h8,
          Text(
            'Paste the link once it is live. '
            '${widget.booking.campaign.venue.name} checks it from there.',
            style: AppText.body,
          ),
          Gaps.h24,
          Text('Type', style: AppText.h5),
          Gaps.h12,
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final t in ContentType.values)
                ChoicePill(
                  label: t.label,
                  selected: _type == t,
                  onTap: () => setState(() => _type = t),
                ),
            ],
          ),
          Gaps.h20,
          Text('Platform', style: AppText.h5),
          Gaps.h12,
          Wrap(
            spacing: 10,
            children: [
              for (final p in Platform.values)
                ChoicePill(
                  label: p.label,
                  selected: _platform == p,
                  onTap: () => setState(() => _platform = p),
                ),
            ],
          ),
          Gaps.h20,
          Text('Link', style: AppText.h5),
          Gaps.h12,
          TextField(
            controller: _url,
            keyboardType: TextInputType.url,
            style: AppText.body.copyWith(color: AppColors.ink),
            decoration: const InputDecoration(
              hintText: 'https://instagram.com/...',
              fillColor: AppColors.surfaceAlt,
            ),
          ),
          Gaps.h24,
          AppButton(
            label: 'Send to venue',
            loading: _busy,
            onPressed: _busy ? null : _submit,
          ),
        ],
      ),
    );
  }
}
