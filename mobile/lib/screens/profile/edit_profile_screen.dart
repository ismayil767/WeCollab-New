import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/mock_data.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';
import '../../widgets/buttons.dart';
import '../../widgets/common.dart';
import '../../widgets/inputs.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController _name;
  late final TextEditingController _handle;
  late final TextEditingController _bio;
  late final TextEditingController _instagram;
  late final TextEditingController _tiktok;
  late Set<String> _categories;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final c = context.read<AppState>().creator!;
    _name = TextEditingController(text: c.name);
    _handle = TextEditingController(text: c.handle);
    _bio = TextEditingController(text: c.bio ?? '');
    _instagram = TextEditingController(text: c.instagram ?? '');
    _tiktok = TextEditingController(text: c.tiktok ?? '');
    _categories = {...c.categories};
  }

  @override
  void dispose() {
    _name.dispose();
    _handle.dispose();
    _bio.dispose();
    _instagram.dispose();
    _tiktok.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    final state = context.read<AppState>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    await state.saveProfile(
      state.creator!.copyWith(
        name: _name.text.trim(),
        handle: _handle.text.trim(),
        bio: _bio.text.trim(),
        instagram: _instagram.text.trim(),
        tiktok: _tiktok.text.trim(),
        categories: _categories.toList(),
      ),
    );
    if (!mounted) return;
    navigator.pop();
    messenger.showSnackBar(const SnackBar(content: Text('Profile saved.')));
  }

  @override
  Widget build(BuildContext context) {
    final creator = context.watch<AppState>().creator!;

    return Scaffold(
      backgroundColor: AppColors.page,
      appBar: AppBar(title: const Text('Edit profile')),
      body: ListView(
        padding: const EdgeInsets.all(Insets.page),
        children: [
          Center(
            child: Column(
              children: [
                Avatar(
                  image: creator.avatar,
                  name: creator.name,
                  size: 86,
                  ring: true,
                ),
                Gaps.h12,
                AppButton(
                  label: 'Change photo',
                  size: AppButtonSize.sm,
                  variant: AppButtonVariant.secondary,
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Image picker is not wired up yet.'),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Gaps.h24,
          AppField(
            label: 'Full name',
            child: AppTextField(controller: _name),
          ),
          Gaps.h16,
          AppField(
            label: 'Handle',
            hint: 'How venues find you in WeCollab.',
            child: AppTextField(controller: _handle),
          ),
          Gaps.h16,
          AppField(
            label: 'Bio',
            optional: true,
            child: AppTextField(
              controller: _bio,
              maxLines: 5,
              minLines: 3,
              hintText: 'What you shoot, and who follows you.',
            ),
          ),
          Gaps.h20,
          const Text('What you cover', style: AppText.label),
          Gaps.h8,
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in kCategories)
                AppChip(
                  label: c,
                  selected: _categories.contains(c),
                  onTap: () => setState(() {
                    if (_categories.contains(c)) {
                      _categories.remove(c);
                    } else {
                      _categories.add(c);
                    }
                  }),
                ),
            ],
          ),
          Gaps.h24,
          const SectionHeader('Social accounts'),
          Gaps.h12,
          AppField(
            label: 'Instagram',
            child: AppTextField(
              controller: _instagram,
              hintText: 'your.handle',
              prefixIcon: Icons.alternate_email_rounded,
            ),
          ),
          Gaps.h16,
          AppField(
            label: 'TikTok',
            child: AppTextField(
              controller: _tiktok,
              hintText: 'your.handle',
              prefixIcon: Icons.alternate_email_rounded,
            ),
          ),
          Gaps.h24,
          AppButton(
            label: 'Save changes',
            block: true,
            size: AppButtonSize.lg,
            loading: _busy,
            onPressed: _save,
          ),
          Gaps.h24,
        ],
      ),
    );
  }
}
