import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/venue.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';
import '../../widgets/buttons.dart';
import '../../widgets/common.dart';
import '../../widgets/flow.dart';
import '../../widgets/inputs.dart';
import 'legal_screens.dart';
import 'support_screen.dart';

void _open(BuildContext context, Widget page) => Navigator.of(context)
    .push(MaterialPageRoute<void>(builder: (_) => page));

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final creator = context.watch<AppState>().creator!;
    final lang = creator.language == 'az' ? 'Azərbaycan' : 'English';
    return FlowScaffold(
      headerTitle: 'Settings',
      background: AppColors.page,
      children: [
        SectionCard(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              MenuRow(
                icon: Icons.notifications_none_rounded,
                title: 'Notifications',
                onTap: () => _open(context, const NotificationSettingsScreen()),
              ),
              const Divider(height: 1),
              MenuRow(
                icon: Icons.mail_outline_rounded,
                title: 'Email and login',
                subtitle: creator.email,
                onTap: () => _open(context, const EmailLoginScreen()),
              ),
              const Divider(height: 1),
              MenuRow(
                icon: Icons.language_rounded,
                title: 'Language',
                value: lang,
                onTap: () => _open(context, const LanguageScreen()),
              ),
              const Divider(height: 1),
              MenuRow(
                icon: Icons.block_rounded,
                title: 'Blocked venues',
                onTap: () => _open(context, const BlockedVenuesScreen()),
              ),
            ],
          ),
        ),
        Gaps.h16,
        SectionCard(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              MenuRow(
                icon: Icons.shield_outlined,
                title: 'Privacy',
                onTap: () => _open(context, const PrivacyScreen()),
              ),
              const Divider(height: 1),
              MenuRow(
                icon: Icons.description_outlined,
                title: 'Terms',
                onTap: () => _open(context, const TermsScreen()),
              ),
              const Divider(height: 1),
              MenuRow(
                icon: Icons.favorite_border_rounded,
                title: 'Creator guidelines',
                onTap: () => _open(context, const GuidelinesScreen()),
              ),
              const Divider(height: 1),
              MenuRow(
                icon: Icons.help_outline_rounded,
                title: 'Support',
                onTap: () => _open(context, const SupportScreen()),
              ),
            ],
          ),
        ),
        Gaps.h16,
        SectionCard(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: MenuRow(
            icon: Icons.delete_outline_rounded,
            title: 'Delete account',
            danger: true,
            onTap: () => _open(context, const DeleteAccountScreen()),
          ),
        ),
      ],
    );
  }
}

/// Switches only; they're kept on this device until the API grows push settings.
class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() => _NotifState();
}

class _NotifState extends State<NotificationSettingsScreen> {
  static final Map<String, bool> _values = {
    'Application updates': true,
    'Visit reminders': true,
    'Messages from venues': true,
    'Tips and news': false,
  };

  @override
  Widget build(BuildContext context) {
    return FlowScaffold(
      headerTitle: 'Notifications',
      title: 'Notifications',
      subtitle: 'Choose what we tell you about.',
      children: [
        for (final e in _values.entries)
          AppSwitchRow(
            title: e.key,
            value: e.value,
            onChanged: (v) => setState(() => _values[e.key] = v),
          ),
      ],
    );
  }
}

class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    Future<void> pick(String code) async {
      try {
        await state.saveProfile(state.creator!.copyWith(language: code));
      } catch (e) {
        if (context.mounted) showError(context, e);
      }
    }

    return FlowScaffold(
      headerTitle: 'Language',
      title: 'Language',
      children: [
        OptionTile(
          label: 'English',
          selected: state.creator!.language == 'en',
          onTap: () => pick('en'),
        ),
        OptionTile(
          label: 'Azərbaycan',
          selected: state.creator!.language == 'az',
          onTap: () => pick('az'),
        ),
        Gaps.h12,
        Text(
          'The app text is English for now. This sets the language of '
          'the emails we send you.',
          style: AppText.sub,
        ),
      ],
    );
  }
}

class EmailLoginScreen extends StatelessWidget {
  const EmailLoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final creator = context.watch<AppState>().creator!;
    return FlowScaffold(
      headerTitle: 'Email and login',
      title: 'Email and login',
      children: [
        SectionCard(
          color: AppColors.lavender,
          child: Row(
            children: [
              const Icon(Icons.mail_outline_rounded, color: AppColors.accent),
              Gaps.w12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(creator.email, style: AppText.bodyStrong),
                    Text(
                      creator.emailVerified ? 'Verified' : 'Not verified',
                      style: AppText.sub,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Gaps.h8,
        MenuRow(
          icon: Icons.lock_outline_rounded,
          title: 'Set password',
          subtitle: 'Change the password you log in with',
          onTap: () => _open(context, const SetPasswordScreen()),
        ),
      ],
    );
  }
}

class SetPasswordScreen extends StatefulWidget {
  const SetPasswordScreen({super.key});

  @override
  State<SetPasswordScreen> createState() => _SetPasswordState();
}

class _SetPasswordState extends State<SetPasswordScreen> {
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_next.text != _confirm.text) {
      setState(() => _error = "The two passwords don't match.");
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await context
          .read<AppState>()
          .repo
          .changePassword(_current.text, _next.text);
      if (!mounted) return;
      showNote(context, 'Password updated.');
      Navigator.of(context).pop();
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FlowScaffold(
      headerTitle: 'Set password',
      title: 'Set password',
      subtitle: 'Use at least 8 characters.',
      primaryLabel: 'Save password',
      loading: _busy,
      onPrimary: _next.text.length >= 8 && !_busy ? _save : null,
      children: [
        AppField(
          label: 'Current password',
          child: AppTextField(
            controller: _current,
            obscureText: true,
            filled: true,
          ),
        ),
        Gaps.h20,
        AppField(
          label: 'New password',
          child: AppTextField(
            controller: _next,
            obscureText: true,
            filled: true,
            onChanged: (_) => setState(() {}),
          ),
        ),
        Gaps.h20,
        AppField(
          label: 'Confirm password',
          child: AppTextField(
            controller: _confirm,
            obscureText: true,
            filled: true,
          ),
        ),
        if (_error != null) ...[
          Gaps.h12,
          Text(_error!, style: AppText.small.copyWith(color: AppColors.rose)),
        ],
      ],
    );
  }
}

class BlockedVenuesScreen extends StatefulWidget {
  const BlockedVenuesScreen({super.key});

  @override
  State<BlockedVenuesScreen> createState() => _BlockedState();
}

class _BlockedState extends State<BlockedVenuesScreen> {
  late Future<List<Venue>> _future =
      context.read<AppState>().repo.blockedVenues();

  Future<void> _unblock(Venue v) async {
    try {
      await context.read<AppState>().unblockVenue(v.id);
      setState(() => _future = context.read<AppState>().repo.blockedVenues());
    } catch (e) {
      if (mounted) showError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FlowScaffold(
      headerTitle: 'Blocked venues',
      children: [
        FutureBuilder<List<Venue>>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Padding(
                padding: EdgeInsets.only(top: 60),
                child: LoadingView(),
              );
            }
            final venues = snap.data ?? const <Venue>[];
            if (venues.isEmpty) {
              return const EmptyState(
                icon: Icons.block_rounded,
                title: 'No blocked venues',
                body: "Venues you block won't show up in your feed.",
              );
            }
            return Column(
              children: [
                for (final v in venues)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: SectionCard(
                      child: Row(
                        children: [
                          Avatar(name: v.name, image: v.logo, size: 40),
                          Gaps.w12,
                          Expanded(child: Text(v.name, style: AppText.h5)),
                          AppButton(
                            label: 'Unblock',
                            variant: AppButtonVariant.secondary,
                            block: false,
                            height: 36,
                            onPressed: () => _unblock(v),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class DeleteAccountScreen extends StatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  State<DeleteAccountScreen> createState() => _DeleteState();
}

class _DeleteState extends State<DeleteAccountScreen> {
  bool _busy = false;

  Future<void> _delete() async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Delete your account?'),
        content: const Text(
          'This removes your profile and cancels open applications and '
          'upcoming visits. It cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(c).pop(false),
            child: const Text('Keep my account'),
          ),
          TextButton(
            onPressed: () => Navigator.of(c).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await context.read<AppState>().deleteAccount();
      if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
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
      headerTitle: 'Delete account',
      title: 'Delete your account',
      subtitle: 'Before you go, here is what happens.',
      primaryLabel: 'Delete account',
      loading: _busy,
      onPrimary: _busy ? null : _delete,
      secondaryLabel: 'Keep my account',
      onSecondary: () => Navigator.of(context).pop(),
      children: [
        for (final line in const [
          'Your profile and connected accounts are removed.',
          'Open applications and upcoming visits are cancelled.',
          'Reviews you left stay, without your name.',
          'You can sign up again later with the same email.',
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.circle, size: 6, color: AppColors.faint),
                Gaps.w12,
                Expanded(child: Text(line, style: AppText.body)),
              ],
            ),
          ),
      ],
    );
  }
}
