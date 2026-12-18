import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';
import '../../widgets/buttons.dart';
import '../../widgets/inputs.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  bool get _valid =>
      _name.text.trim().length > 1 &&
      _email.text.contains('@') &&
      _password.text.length >= 8;

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final ok = await context.read<AppState>().signUp(
          _name.text.trim(),
          _email.text.trim(),
          _password.text,
        );
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).popUntil((r) => r.isFirst);
    } else {
      setState(() {
        _busy = false;
        _error = context.read<AppState>().error ?? 'Could not sign you up.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create account')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(Insets.page),
          children: [
            const Text('Join WeCollab', style: AppText.h1),
            Gaps.h6,
            const Text(
              'Takes a minute. You can connect Instagram and TikTok after.',
              style: AppText.bodyMd,
            ),
            Gaps.h24,
            AppField(
              label: 'Full name',
              child: AppTextField(
                controller: _name,
                hintText: 'Leyla Karimova',
                textInputAction: TextInputAction.next,
                onChanged: (_) => setState(() {}),
              ),
            ),
            Gaps.h16,
            AppField(
              label: 'Email',
              child: AppTextField(
                controller: _email,
                hintText: 'you@example.com',
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                onChanged: (_) => setState(() {}),
              ),
            ),
            Gaps.h16,
            AppField(
              label: 'Password',
              hint: 'At least 8 characters.',
              error: _error,
              child: AppTextField(
                controller: _password,
                hintText: 'Choose a password',
                obscureText: _obscure,
                onChanged: (_) => setState(() {}),
                suffix: IconButton(
                  icon: Icon(
                    _obscure
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    size: 18,
                    color: AppColors.ink3,
                  ),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
            ),
            Gaps.h24,
            AppButton(
              label: 'Create account',
              block: true,
              size: AppButtonSize.lg,
              loading: _busy,
              onPressed: _valid ? _submit : null,
            ),
            Gaps.h16,
            Text(
              'By continuing you agree to the WeCollab terms and privacy '
              'policy.',
              style: AppText.caption,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
