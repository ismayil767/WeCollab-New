import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/creator_repository.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';
import '../../widgets/flow.dart';
import '../../widgets/inputs.dart';

/// The one extra step for a new account from Instagram, which doesn't share
/// an email address. Onboarding (verify the code, and so on) follows.
class InstagramEmailScreen extends StatefulWidget {
  const InstagramEmailScreen({super.key, required this.details});

  final InstagramNeedsEmail details;

  @override
  State<InstagramEmailScreen> createState() => _InstagramEmailScreenState();
}

class _InstagramEmailScreenState extends State<InstagramEmailScreen> {
  final _email = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final navigator = Navigator.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await context
          .read<AppState>()
          .completeInstagram(widget.details.pending, _email.text.trim());
      navigator.popUntil((r) => r.isFirst);
    } catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = e.toString().replaceFirst('Exception: ', '');
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final username = widget.details.username;
    return FlowScaffold(
      title: 'One more thing',
      subtitle: "Instagram doesn't share your email. Add it so we can send "
          'booking updates${username == null ? '' : ' for @$username'}.',
      primaryLabel: 'Continue',
      loading: _busy,
      onPrimary: _email.text.contains('@') && !_busy ? _submit : null,
      children: [
        AppField(
          label: 'Email',
          child: AppTextField(
            controller: _email,
            hintText: 'you@mail.com',
            keyboardType: TextInputType.emailAddress,
            filled: true,
            autofillHints: const [AutofillHints.email],
            onChanged: (_) => setState(() {}),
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
