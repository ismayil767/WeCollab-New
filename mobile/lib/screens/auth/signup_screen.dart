import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';
import '../../widgets/buttons.dart';
import '../../widgets/common.dart';
import '../../widgets/inputs.dart';
import 'login_screen.dart';
import 'social_row.dart';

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
        _error =
            context.read<AppState>().error ?? 'Could not create the account.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          children: [
            const ScreenHeader(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  Layout.gutter,
                  32,
                  Layout.gutter,
                  24,
                ),
                children: [
                  Text('Create your account', style: AppText.title),
                  Gaps.h12,
                  Text(
                    'Apply to campaigns around Baku and keep track of every '
                    'collab in one place.',
                    style: AppText.body,
                  ),
                  Gaps.h28,
                  const SocialRow(),
                  Gaps.h28,
                  AppField(
                    label: 'Name',
                    child: AppTextField(
                      controller: _name,
                      hintText: 'Aysel Mammadova',
                      filled: true,
                      autofillHints: const [AutofillHints.name],
                    ),
                  ),
                  Gaps.h20,
                  AppField(
                    label: 'Email',
                    child: AppTextField(
                      controller: _email,
                      hintText: 'you@mail.com',
                      keyboardType: TextInputType.emailAddress,
                      filled: true,
                      autofillHints: const [AutofillHints.email],
                    ),
                  ),
                  Gaps.h20,
                  AppField(
                    label: 'Password',
                    hint: 'At least 8 characters.',
                    child: AppTextField(
                      controller: _password,
                      obscureText: _obscure,
                      filled: true,
                      autofillHints: const [AutofillHints.newPassword],
                      suffix: IconButton(
                        icon: Icon(
                          _obscure
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          size: 18,
                        ),
                        color: AppColors.body,
                        onPressed: () =>
                            setState(() => _obscure = !_obscure),
                      ),
                    ),
                  ),
                  if (_error != null) ...[
                    Gaps.h12,
                    Text(
                      _error!,
                      style: AppText.small.copyWith(color: AppColors.rose),
                    ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Layout.gutter,
                0,
                Layout.gutter,
                16,
              ),
              child: Column(
                children: [
                  AppButton(
                    label: 'Create account',
                    loading: _busy,
                    onPressed: _busy ? null : _submit,
                  ),
                  Gaps.h16,
                  GestureDetector(
                    onTap: () => Navigator.of(context).pushReplacement(
                      MaterialPageRoute<void>(
                        builder: (_) => const LoginScreen(),
                      ),
                    ),
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: 'Already have an account? ',
                            style: AppText.body,
                          ),
                          TextSpan(text: 'Log in', style: AppText.bodyStrong),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
