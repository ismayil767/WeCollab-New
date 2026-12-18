import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/mock_data.dart';
import '../../models/creator.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';
import '../../widgets/buttons.dart';
import '../../widgets/common.dart';
import '../../widgets/inputs.dart';
import '../../widgets/pills.dart';

/// Profile / Edit: name, bio, handles and interests, on white cards.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final Creator _original = context.read<AppState>().creator!;
  late final _name = TextEditingController(text: _original.name);
  late final _bio = TextEditingController(text: _original.bio ?? '');
  late final _instagram =
      TextEditingController(text: _original.instagram ?? '');
  late final _tiktok = TextEditingController(text: _original.tiktok ?? '');
  late final Set<String> _interests = {..._original.interests};
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _bio.dispose();
    _instagram.dispose();
    _tiktok.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    final navigator = Navigator.of(context);
    await context.read<AppState>().saveProfile(
          _original.copyWith(
            name: _name.text.trim(),
            bio: _bio.text.trim(),
            instagram: _instagram.text.trim(),
            tiktok: _tiktok.text.trim(),
            interests: _interests.toList(),
          ),
        );
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.page,
      body: SafeArea(
        child: Column(
          children: [
            const ScreenHeader(title: 'Edit profile'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  Layout.gutter,
                  8,
                  Layout.gutter,
                  24,
                ),
                children: [
                  SectionCard(
                    child: Column(
                      children: [
                        Avatar(
                          name: _original.name,
                          image: _original.avatar,
                          size: 84,
                        ),
                        Gaps.h12,
                        LinkButton(label: 'Change photo', onPressed: () {}),
                      ],
                    ),
                  ),
                  Gaps.h16,
                  SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppField(
                          label: 'Name',
                          child: AppTextField(
                            controller: _name,
                            filled: true,
                          ),
                        ),
                        Gaps.h20,
                        AppField(
                          label: 'Bio',
                          hint: 'What you film, and who watches it.',
                          child: AppTextField(
                            controller: _bio,
                            maxLines: 4,
                            filled: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Gaps.h16,
                  SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Accounts', style: AppText.h3),
                        Gaps.h16,
                        AppField(
                          label: 'Instagram',
                          child: AppTextField(
                            controller: _instagram,
                            hintText: 'ayselchick',
                            filled: true,
                          ),
                        ),
                        Gaps.h20,
                        AppField(
                          label: 'TikTok',
                          child: AppTextField(
                            controller: _tiktok,
                            hintText: 'aysel.eats',
                            filled: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Gaps.h16,
                  SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Interests', style: AppText.h3),
                        Gaps.h4,
                        Text(
                          'These decide which campaigns we put in front of '
                          'you.',
                          style: AppText.sub,
                        ),
                        Gaps.h16,
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            for (final c in kCategories)
                              ChoicePill(
                                label: c,
                                selected: _interests.contains(c),
                                onTap: () => setState(() {
                                  if (!_interests.remove(c)) {
                                    _interests.add(c);
                                  }
                                }),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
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
              child: AppButton(
                label: 'Save changes',
                loading: _busy,
                onPressed: _busy ? null : _save,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
