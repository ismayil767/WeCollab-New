import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';
import '../../widgets/buttons.dart';
import '../../widgets/common.dart';
import '../../widgets/inputs.dart';
import 'forgot_password_screen.dart';
import 'signup_screen.dart';
import 'social_row.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController(text: 'aysel@mail.com');
  final _password = TextEditingController(text: 'wecollab');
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
                  Text('Welcome back', style: AppText.title),
                  Gaps.h12,
                  Text(
                    'Log in to see your collabs and new campaigns.',
                    style: AppText.body,
                  ),
                  Gaps.h28,
                  const SocialRow(),
                  Gaps.h28,
                  const _OrDivider(),
                  Gaps.h28,
                  AppField(
                    label: 'Email',
                    child: AppTextField(
                      controller: _email,
                      hintText: 'aysel@mail.com',
                      keyboardType: TextInputType.emailAddress,
                      filled: true,
                      autofillHints: const [AutofillHints.email],
                    ),
                  ),
                  Gaps.h20,
                  Row(
                    children: [
                      Expanded(child: Text('Password', style: AppText.h5)),
                      LinkButton(
                        label: 'Forgot password?',
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => ForgotPasswordScreen(
                              initialEmail: _email.text.trim(),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Gaps.h10,
                  AppTextField(
                    controller: _password,
                    obscureText: _obscure,
                    filled: true,
                    autofillHints: const [AutofillHints.password],
                    suffix: IconButton(
                      icon: Icon(
                        _obscure
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 18,
                      ),
                      color: AppColors.body,
                      onPressed: () => setState(() => _obscure = !_obscure),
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
                    label: 'Continue',
                    loading: _busy,
                    onPressed: _busy ? null : _submit,
                  ),
                  Gaps.h16,
                  GestureDetector(
                    onTap: () => Navigator.of(context).pushReplacement(
                      MaterialPageRoute<void>(
                        builder: (_) => const SignupScreen(),
                      ),
                    ),
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: 'New to WeCollab? ',
                            style: AppText.body,
                          ),
                          TextSpan(
                            text: 'Create account',
                            style: AppText.bodyStrong,
                          ),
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

class _OrDivider extends StatelessWidget {
  const _OrDivider();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider(height: 1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text('or with email', style: AppText.sub),
        ),
        const Expanded(child: Divider(height: 1)),
      ],
    );
  }
}
