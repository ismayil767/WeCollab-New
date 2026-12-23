import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/creator.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';
import '../../widgets/code_input.dart';
import '../../widgets/common.dart';
import '../../widgets/flow.dart';
import '../../widgets/inputs.dart';
import '../../widgets/interest_picker.dart';
import 'review_screens.dart';

/// The steps after "Create account": verify the email, connect accounts, tell
/// venues about yourself, pick interests, then send the profile for review.
class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({super.key});

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  static const _steps = 4;
  int _step = 0;
  bool _busy = false;

  // Verify
  String _code = '';
  String? _devCode;
  String? _codeError;

  // Connect
  late final TextEditingController _instagram;
  final _tiktok = TextEditingController();

  // About
  late final TextEditingController _name;
  final _bio = TextEditingController();
  final _birth = TextEditingController();
  final _city = TextEditingController(text: 'Baku');
  String _gender = 'Woman';

  // Interests
  Set<String> _interests = {};

  @override
  void initState() {
    super.initState();
    final c = context.read<AppState>().creator;
    _name = TextEditingController(text: c?.name ?? '');
    // Already known when the account was created with Instagram.
    _instagram = TextEditingController(text: c?.instagram ?? '');
    _sendCode();
  }

  @override
  void dispose() {
    for (final c in [_instagram, _tiktok, _name, _bio, _birth, _city]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _sendCode() async {
    try {
      final dev = await context.read<AppState>().repo.resendCode();
      if (mounted) setState(() => _devCode = dev);
    } catch (_) {
      // The code was already sent at sign-up; a failed resend can wait.
    }
  }

  Creator get _creator => context.read<AppState>().creator!;

  Future<void> _next() async {
    final state = context.read<AppState>();
    setState(() {
      _busy = true;
      _codeError = null;
    });
    try {
      switch (_step) {
        case 0:
          await state.repo.verifyEmail(_code);
        case 1:
          state.applyCreator(await state.repo.updateProfile(_creator.copyWith(
            instagram: _instagram.text.trim().replaceAll('@', ''),
            tiktok: _tiktok.text.trim().replaceAll('@', ''),
          )));
        case 2:
          state.applyCreator(await state.repo.updateProfile(_creator.copyWith(
            name: _name.text.trim().isEmpty ? null : _name.text.trim(),
            bio: _bio.text.trim(),
            city: _city.text.trim().isEmpty ? null : _city.text.trim(),
          )));
        case 3:
          await state.repo.updateProfile(
            _creator.copyWith(categories: _interests.toList()),
          );
          state.applyCreator(await state.repo.submitForReview());
          if (!mounted) return;
          await Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const ReviewQueueScreen(fromOnboarding: true),
            ),
          );
          return;
      }
      if (mounted) setState(() => _step++);
    } catch (e) {
      if (!mounted) return;
      if (_step == 0) {
        setState(() => _codeError = e.toString());
      } else {
        showError(context, e);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final back = _step == 0
        ? null
        : () => setState(() {
              _step--;
              _codeError = null;
            });

    final (title, subtitle, label, enabled, children) = switch (_step) {
      0 => (
          'Enter the code',
          'We sent a 6-digit code to ${_creator.email}',
          'Verify',
          _code.length == 6,
          _verify(),
        ),
      1 => (
          'Connect your accounts',
          'Venues see your real numbers, so you never send screenshots.',
          'Continue',
          _instagram.text.trim().isNotEmpty,
          _connect(),
        ),
      2 => (
          'About you',
          'What venues see on your profile.',
          'Continue',
          _name.text.trim().isNotEmpty,
          _about(),
        ),
      _ => (
          'What do you post about?',
          "Pick up to 5. We'll show these campaigns first.",
          'Submit profile',
          _interests.isNotEmpty,
          _interestsStep(),
        ),
    };

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) back?.call();
      },
      child: FlowScaffold(
        canGoBack: _step > 0,
        step: _step + 1,
        steps: _steps,
        title: title,
        subtitle: subtitle,
        primaryLabel: label,
        loading: _busy,
        onPrimary: enabled && !_busy ? _next : null,
        children: children,
      ),
    );
  }

  List<Widget> _verify() => [
        CodeInput(onChanged: (v) => setState(() => _code = v)),
        if (_codeError != null) ...[
          Gaps.h12,
          Text(_codeError!, style: AppText.small.copyWith(color: AppColors.rose)),
        ],
        if (_devCode != null) ...[
          Gaps.h16,
          Text(
            'Development build: your code is $_devCode',
            style: AppText.sub,
          ),
        ],
        Gaps.h20,
        Center(
          child: TextButton(
            onPressed: _sendCode,
            child: Text(
              "Didn't get it? Resend",
              style: AppText.label.copyWith(color: AppColors.accent),
            ),
          ),
        ),
      ];

  List<Widget> _connect() => [
        _AccountField(
          icon: Icons.camera_alt_outlined,
          name: 'Instagram',
          controller: _instagram,
          onChanged: (_) => setState(() {}),
        ),
        Gaps.h16,
        _AccountField(
          icon: Icons.music_note_rounded,
          name: 'TikTok',
          optional: true,
          controller: _tiktok,
        ),
        Gaps.h24,
        Text(
          'Instagram must be a Creator or Business account. We read '
          'followers, audience and recent posts, never your messages.',
          style: AppText.sub,
        ),
      ];

  List<Widget> _about() => [
        AppField(
          label: 'Full name',
          child: AppTextField(
            controller: _name,
            filled: true,
            onChanged: (_) => setState(() {}),
          ),
        ),
        Gaps.h20,
        AppField(
          label: 'Short bio',
          child: AppTextField(
            controller: _bio,
            filled: true,
            maxLines: 3,
            hintText: 'Food and coffee spots around Baku',
          ),
        ),
        Gaps.h20,
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: AppField(
                label: 'Date of birth',
                child: AppTextField(
                  controller: _birth,
                  filled: true,
                  hintText: '12 Apr 1999',
                ),
              ),
            ),
            Gaps.w12,
            Expanded(
              child: AppField(
                label: 'Gender',
                child: DropdownButtonFormField<String>(
                  initialValue: _gender,
                  items: [
                    for (final g in ['Woman', 'Man', 'Other'])
                      DropdownMenuItem(value: g, child: Text(g)),
                  ],
                  onChanged: (v) => setState(() => _gender = v ?? _gender),
                ),
              ),
            ),
          ],
        ),
        Gaps.h20,
        AppField(
          label: 'City',
          child: AppTextField(controller: _city, filled: true),
        ),
      ];

  List<Widget> _interestsStep() => [
        InterestPicker(
          selected: _interests,
          onChanged: (v) => setState(() => _interests = v),
        ),
        Gaps.h20,
        interestCounter(_interests.length, 5),
      ];
}

class _AccountField extends StatelessWidget {
  const _AccountField({
    required this.icon,
    required this.name,
    required this.controller,
    this.optional = false,
    this.onChanged,
  });

  final IconData icon;
  final String name;
  final TextEditingController controller;
  final bool optional;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      border: AppColors.line,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: AppColors.ink),
              Gaps.w10,
              Expanded(child: Text(name, style: AppText.h5)),
              if (optional) Text('Optional', style: AppText.sub),
            ],
          ),
          Gaps.h12,
          AppTextField(
            controller: controller,
            filled: true,
            hintText: '@yourhandle',
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
