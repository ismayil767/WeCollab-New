import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../theme/spacing.dart';
import '../../widgets/flow.dart';
import '../../widgets/inputs.dart';

/// Write to the WeCollab team. Reached from Settings, the refused screen and
/// the reset-password flow.
class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key});

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  static const _topics = [
    'My account',
    'A campaign or booking',
    'Payment or perks',
    'Something else',
  ];
  String _topic = _topics.first;
  final _message = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() => _busy = true);
    try {
      await context
          .read<AppState>()
          .repo
          .contactSupport(_topic, _message.text.trim());
      if (!mounted) return;
      showNote(context, "Thanks, we'll reply by email within a day.");
      Navigator.of(context).pop();
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FlowScaffold(
      title: 'Support',
      subtitle: 'Tell us what happened and the WeCollab team will help.',
      primaryLabel: 'Send message',
      loading: _busy,
      onPrimary: _message.text.trim().isEmpty || _busy ? null : _send,
      children: [
        for (final t in _topics)
          OptionTile(
            label: t,
            selected: t == _topic,
            onTap: () => setState(() => _topic = t),
          ),
        Gaps.h16,
        AppField(
          label: 'Message',
          child: AppTextField(
            controller: _message,
            filled: true,
            maxLines: 5,
            hintText: 'What can we help with?',
            onChanged: (_) => setState(() {}),
          ),
        ),
      ],
    );
  }
}
