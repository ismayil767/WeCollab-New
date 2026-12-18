import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';
import '../../widgets/buttons.dart';
import '../../widgets/inputs.dart';
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController(text: 'leyla@wecollab.az');
  final _password = TextEditingController(text: 'Password123!');
  bool _obscure = true;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final ok = await context
        .read<AppState>()
        .signIn(_email.text.trim(), _password.text);
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).popUntil((r) => r.isFirst);
    } else {
      setState(() {
        _busy = false;
        _error = context.read<AppState>().error ?? 'Could not sign you in.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Log in')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(Insets.page),
          children: [
            const Text('Welcome back', style: AppText.h1),
            Gaps.h6,
            const Text(
              'Your applications, visits and deliverables are waiting.',
              style: AppText.bodyMd,
            ),
            Gaps.h24,
            AppField(
              label: 'Email',
              child: AppTextField(
                controller: _email,
                hintText: 'you@example.com',
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
              ),
            ),
            Gaps.h16,
            AppField(
              label: 'Password',
              error: _error,
              child: AppTextField(
                controller: _password,
                hintText: 'Your password',
                obscureText: _obscure,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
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
            Gaps.h8,
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Password reset goes through the API.'),
                  ),
                ),
                child: Text(
                  'Forgot password?',
                  style: AppText.label.copyWith(color: AppColors.accent),
                ),
              ),
            ),
            Gaps.h16,
            AppButton(
              label: 'Log in',
              block: true,
              size: AppButtonSize.lg,
              loading: _busy,
              onPressed: _submit,
            ),
            Gaps.h24,
            Row(
              children: const [
                Expanded(child: Divider()),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text('or', style: AppText.caption),
                ),
                Expanded(child: Divider()),
              ],
            ),
            Gaps.h16,
            AppButton(
              label: 'Continue with Instagram',
              icon: Icons.camera_alt_outlined,
              block: true,
              size: AppButtonSize.lg,
              variant: AppButtonVariant.secondary,
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Instagram sign-in runs through the API OAuth flow.',
                  ),
                ),
              ),
            ),
            Gaps.h24,
            Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(
                    builder: (_) => const SignupScreen(),
                  ),
                ),
                child: Text.rich(
                  TextSpan(
                    text: 'New here? ',
                    style: AppText.bodySm,
                    children: [
                      TextSpan(
                        text: 'Create an account',
                        style: AppText.label.copyWith(color: AppColors.accent),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
