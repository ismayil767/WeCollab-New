import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';
import 'instagram_email_screen.dart';

/// Google / Apple / Instagram, as outlined tiles. Instagram signs in; the
/// other two are placeholders until the creator API has routes for them.
class SocialRow extends StatefulWidget {
  const SocialRow({super.key});

  @override
  State<SocialRow> createState() => _SocialRowState();
}

class _SocialRowState extends State<SocialRow> {
  bool _busy = false;
  String? _error;

  Future<void> _instagram() async {
    final state = context.read<AppState>();
    final navigator = Navigator.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final next = await state.signInWithInstagram();
      if (!mounted) return;
      if (next != null) {
        await navigator.push(
          MaterialPageRoute<void>(
            builder: (_) => InstagramEmailScreen(details: next),
          ),
        );
      } else if (state.signedIn) {
        navigator.popUntil((r) => r.isFirst);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _Tile(
              label: 'Continue with Google',
              onTap: () {},
              child: const Icon(Icons.g_mobiledata_rounded, size: 24),
            ),
            Gaps.w12,
            _Tile(
              label: 'Continue with Apple',
              onTap: () {},
              child: const Icon(Icons.apple_rounded, size: 24),
            ),
            Gaps.w12,
            _Tile(
              label: 'Continue with Instagram',
              onTap: _busy ? null : _instagram,
              child: _busy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.camera_alt_outlined, size: 24),
            ),
          ],
        ),
        if (_error != null) ...[
          Gaps.h12,
          Text(_error!, style: AppText.small.copyWith(color: AppColors.rose)),
        ],
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.label, required this.onTap, required this.child});

  final String label;
  final VoidCallback? onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Tooltip(
        message: label,
        child: Material(
          color: AppColors.white,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: Corners.button,
            side: const BorderSide(color: AppColors.line2),
          ),
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              height: 52,
              child: IconTheme(
                data: const IconThemeData(color: AppColors.ink),
                child: Center(child: child),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
