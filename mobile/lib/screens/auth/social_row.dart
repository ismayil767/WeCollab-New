import 'package:flutter/material.dart';

import '../../theme/colors.dart';
import '../../theme/spacing.dart';

/// Google / Apple / Instagram, as outlined tiles. They are placeholders until
/// the creator API exposes the matching sign-in routes.
class SocialRow extends StatelessWidget {
  const SocialRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final icon in const [
          Icons.g_mobiledata_rounded,
          Icons.apple_rounded,
          Icons.camera_alt_outlined,
        ]) ...[
          Expanded(
            child: Material(
              color: AppColors.white,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: Corners.button,
                side: const BorderSide(color: AppColors.line2),
              ),
              child: InkWell(
                onTap: () {},
                child: SizedBox(
                  height: 52,
                  child: Icon(icon, size: 24, color: AppColors.ink),
                ),
              ),
            ),
          ),
          if (icon != Icons.camera_alt_outlined) Gaps.w12,
        ],
      ],
    );
  }
}
