import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';
import '../../widgets/code_input.dart';
import '../../widgets/flow.dart';
import '../../widgets/inputs.dart';
import '../settings/support_screen.dart';

/// Reset password in three steps: email, the code we sent, a new password.
///
/// The Figma frames show a reset *link*; the API issues a 6-digit code, so the
/// middle step asks for that instead.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key, this.initialEmail = ''});

  final String initialEmail;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  int _step = 0;
  bool _busy = false;
  String? _error;
  String? _devCode;
  late final _email = TextEditingController(text: widget.initialEmail);
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  String _code = '';

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _send() => _run(() async {
        final repo = context.read<AppState>().repo;
        final dev = await repo.requestPasswordReset(_email.text);
        if (mounted) {
          setState(() {
            _devCode = dev;
            _step = 1;
          });
        }
      });

  Future<void> _verify() => _run(() async {
        await context
            .read<AppState>()
            .repo
            .verifyResetCode(_email.text, _code);
        if (mounted) setState(() => _step = 2);
      });

  Future<void> _reset() => _run(() async {
        if (_password.text != _confirm.text) {
          throw Exception("The two passwords don't match.");
        }
        await context
            .read<AppState>()
            .repo
            .resetPassword(_email.text, _code, _password.text);
        if (!mounted) return;
        showNote(context, 'Password updated. Log in with the new one.');
        Navigator.of(context).pop();
      });

  @override
  Widget build(BuildContext context) {
    final error = _error == null
        ? <Widget>[]
        : [
            Gaps.h12,
            Text(_error!, style: AppText.small.copyWith(color: AppColors.rose)),
          ];

    return switch (_step) {
      0 => FlowScaffold(
          title: 'Reset password',
          subtitle: "We'll email you a code to set a new one.",
          primaryLabel: 'Send code',
          loading: _busy,
          onPrimary: _email.text.contains('@') && !_busy ? _send : null,
          children: [
            AppField(
              label: 'Email',
              child: AppTextField(
                controller: _email,
                filled: true,
                keyboardType: TextInputType.emailAddress,
                hintText: 'aysel@mail.com',
                onChanged: (_) => setState(() {}),
              ),
            ),
            ...error,
          ],
        ),
      1 => FlowScaffold(
          title: 'Check your email',
          subtitle: 'We sent a 6-digit code to ${_email.text.trim()}. '
              'It works for 30 minutes.',
          primaryLabel: 'Continue',
          loading: _busy,
          onPrimary: _code.length == 6 && !_busy ? _verify : null,
          secondaryLabel: "Didn't get it? Resend",
          onSecondary: _busy ? null : _send,
          children: [
            CodeInput(onChanged: (v) => setState(() => _code = v)),
            ...error,
            if (_devCode != null) ...[
              Gaps.h16,
              Text(
                'Development build: your code is $_devCode',
                style: AppText.sub,
              ),
            ],
          ],
        ),
      _ => FlowScaffold(
          title: 'Enter new password',
          subtitle: 'It should be different from the previous one.',
          primaryLabel: 'Confirm',
          loading: _busy,
          onPrimary:
              _password.text.length >= 8 && !_busy ? _reset : null,
          footer: TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SupportScreen()),
            ),
            child: Text('Need help? Contact support', style: AppText.sub),
          ),
          children: [
            AppField(
              label: 'New password',
              hint: 'At least 8 characters.',
              child: AppTextField(
                controller: _password,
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
            ...error,
          ],
        ),
    };
  }
}
