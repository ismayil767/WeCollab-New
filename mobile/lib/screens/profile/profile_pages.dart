import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';
import '../../widgets/buttons.dart';
import '../../widgets/common.dart';
import '../../widgets/flow.dart';
import '../../widgets/inputs.dart';
import '../../widgets/interest_picker.dart';
import '../feed/campaign_card.dart';

/// Profile > Interests: the same chips as onboarding, saved on "Save".
class InterestsScreen extends StatefulWidget {
  const InterestsScreen({super.key});

  @override
  State<InterestsScreen> createState() => _InterestsScreenState();
}

class _InterestsScreenState extends State<InterestsScreen> {
  late Set<String> _picked =
      context.read<AppState>().creator!.categories.toSet();
  bool _busy = false;

  Future<void> _save() async {
    final state = context.read<AppState>();
    setState(() => _busy = true);
    try {
      await state.saveProfile(
        state.creator!.copyWith(categories: _picked.toList()),
      );
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        setState(() => _busy = false);
        showError(context, e);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return FlowScaffold(
      headerTitle: 'Interests',
      title: 'What do you post about?',
      subtitle: "Pick up to 5. We'll show these campaigns first.",
      primaryLabel: 'Save',
      loading: _busy,
      onPrimary: _picked.isEmpty || _busy ? null : _save,
      children: [
        InterestPicker(
          selected: _picked,
          onChanged: (v) => setState(() => _picked = v),
        ),
        Gaps.h20,
        interestCounter(_picked.length, 5),
      ],
    );
  }
}

/// Profile > Saved campaigns.
class SavedCampaignsScreen extends StatelessWidget {
  const SavedCampaignsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final saved = context.watch<AppState>().savedCampaigns;
    return FlowScaffold(
      headerTitle: 'Saved campaigns',
      background: AppColors.page,
      children: [
        if (saved.isEmpty)
          const EmptyState(
            icon: Icons.bookmark_border_rounded,
            title: 'Nothing saved yet',
            body: 'Tap the bookmark on a campaign to keep it here.',
          )
        else
          Wrap(
            spacing: 12,
            runSpacing: 16,
            children: [
              for (final c in saved)
                CampaignCard(
                  campaign: c,
                  width: (MediaQuery.of(context).size.width -
                          Layout.gutter * 2 -
                          12) /
                      2,
                ),
            ],
          ),
      ],
    );
  }
}

/// Profile > Connected accounts: edit the handles, or disconnect one.
class ConnectedAccountsScreen extends StatefulWidget {
  const ConnectedAccountsScreen({super.key});

  @override
  State<ConnectedAccountsScreen> createState() => _ConnectedState();
}

class _ConnectedState extends State<ConnectedAccountsScreen> {
  Future<void> _set(String network, String? handle) async {
    final state = context.read<AppState>();
    final c = state.creator!;
    try {
      // copyWith ignores null, so an empty string means "removed".
      await state.saveProfile(
        network == 'instagram'
            ? c.copyWith(instagram: handle ?? '')
            : c.copyWith(tiktok: handle ?? ''),
      );
    } catch (e) {
      if (mounted) showError(context, e);
    }
  }

  Future<void> _connect(String network) async {
    final controller = TextEditingController();
    final handle = await showAppSheet<String>(
      context,
      builder: (c) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Connect $network', style: AppText.h2),
          Gaps.h8,
          Text(
            'Venues see your real numbers, so you never send screenshots.',
            style: AppText.body,
          ),
          Gaps.h16,
          AppTextField(
            controller: controller,
            filled: true,
            hintText: '@yourhandle',
          ),
          Gaps.h16,
          AppButton(
            label: 'Connect',
            onPressed: () => Navigator.of(c)
                .pop(controller.text.trim().replaceAll('@', '')),
          ),
        ],
      ),
    );
    if (handle != null && handle.isNotEmpty) {
      await _set(network.toLowerCase(), handle);
    }
  }

  Future<void> _disconnect(String network) async {
    final ok = await showAppSheet<bool>(
      context,
      builder: (c) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Disconnect $network?', style: AppText.h2),
          Gaps.h8,
          Text(
            'Venues will no longer see these numbers, and you may not be '
            'able to apply to campaigns that need them.',
            style: AppText.body,
          ),
          Gaps.h16,
          AppButton(
            label: 'Disconnect',
            variant: AppButtonVariant.danger,
            onPressed: () => Navigator.of(c).pop(true),
          ),
          Gaps.h8,
          AppButton(
            label: 'Keep connected',
            variant: AppButtonVariant.quiet,
            onPressed: () => Navigator.of(c).pop(false),
          ),
        ],
      ),
    );
    if (ok == true) await _set(network.toLowerCase(), null);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AppState>().creator!;
    Widget row(IconData icon, String network, String? handle) {
      final connected = handle != null && handle.isNotEmpty;
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: SectionCard(
          child: Row(
            children: [
              Icon(icon, color: AppColors.ink),
              Gaps.w12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(network, style: AppText.h5),
                    Text(
                      connected ? '@$handle' : 'Not connected',
                      style: AppText.sub,
                    ),
                  ],
                ),
              ),
              AppButton(
                label: connected ? 'Disconnect' : 'Connect',
                variant: connected
                    ? AppButtonVariant.secondary
                    : AppButtonVariant.primary,
                block: false,
                height: 36,
                onPressed: () =>
                    connected ? _disconnect(network) : _connect(network),
              ),
            ],
          ),
        ),
      );
    }

    return FlowScaffold(
      headerTitle: 'Connected accounts',
      background: AppColors.page,
      children: [
        row(Icons.camera_alt_outlined, 'Instagram', c.instagram),
        row(Icons.music_note_rounded, 'TikTok', c.tiktok),
        Gaps.h8,
        Text(
          'Instagram must be a Creator or Business account. We read '
          'followers, audience and recent posts, never your messages.',
          style: AppText.sub,
        ),
      ],
    );
  }
}

/// Profile > Invite: a code to share. There is no sharing plugin yet, so it is
/// copied to the clipboard.
class InviteScreen extends StatelessWidget {
  const InviteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AppState>().creator!;
    final code = c.handle.replaceAll('@', '').toUpperCase();
    final text =
        'Join me on WeCollab and get free visits in return for content. '
        'Use my code $code when you sign up.';
    return FlowScaffold(
      headerTitle: 'Invite',
      title: 'Invite a creator friend',
      subtitle: 'Bring someone you rate. They get in with your word.',
      primaryLabel: 'Copy invite message',
      onPrimary: () {
        Clipboard.setData(ClipboardData(text: text));
        showNote(context, 'Invite message copied.');
      },
      children: [
        SectionCard(
          color: AppColors.lavender,
          child: Column(
            children: [
              Text('YOUR CODE', style: AppText.eyebrow),
              Gaps.h8,
              Text(
                code,
                style: AppText.title.copyWith(color: AppColors.accent),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Profile > Portfolio: the grid, with an add-by-link sheet and removal.
class PortfolioScreen extends StatelessWidget {
  const PortfolioScreen({super.key});

  Future<void> _add(BuildContext context) async {
    final controller = TextEditingController();
    final url = await showAppSheet<String>(
      context,
      builder: (c) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Add to portfolio', style: AppText.h2),
          Gaps.h8,
          Text('Paste a link to a photo of your best work.', style: AppText.body),
          Gaps.h16,
          AppTextField(
            controller: controller,
            filled: true,
            keyboardType: TextInputType.url,
            hintText: 'https://',
          ),
          Gaps.h16,
          AppButton(
            label: 'Add',
            onPressed: () => Navigator.of(c).pop(controller.text.trim()),
          ),
        ],
      ),
    );
    if (url == null || url.isEmpty || !context.mounted) return;
    final state = context.read<AppState>();
    try {
      await state.saveProfile(
        state.creator!.copyWith(portfolio: [...state.creator!.portfolio, url]),
      );
    } catch (e) {
      if (context.mounted) showError(context, e);
    }
  }

  Future<void> _remove(BuildContext context, String path) async {
    final state = context.read<AppState>();
    try {
      await state.saveProfile(state.creator!.copyWith(
        portfolio: [...state.creator!.portfolio]..remove(path),
      ));
    } catch (e) {
      if (context.mounted) showError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = context.watch<AppState>().creator!.portfolio;
    return FlowScaffold(
      headerTitle: 'Portfolio',
      background: AppColors.page,
      primaryLabel: 'Add a photo',
      onPrimary: () => _add(context),
      children: [
        if (items.isEmpty)
          const EmptyState(
            icon: Icons.photo_library_outlined,
            title: 'Your portfolio is empty',
            body: 'Venues look here first. Add your best work.',
          )
        else
          LayoutBuilder(
            builder: (context, box) {
              final w = (box.maxWidth - 24) / 3;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final p in items)
                    GestureDetector(
                      onLongPress: () => _remove(context, p),
                      child: AppImage(
                        p,
                        width: w,
                        height: w * 4 / 3,
                        radius: Corners.tile,
                        placeholderSeed: p,
                      ),
                    ),
                ],
              );
            },
          ),
        if (items.isNotEmpty) ...[
          Gaps.h16,
          Text('Press and hold a photo to remove it.', style: AppText.sub),
        ],
      ],
    );
  }
}
