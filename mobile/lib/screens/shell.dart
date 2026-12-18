import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../theme/colors.dart';
import '../theme/spacing.dart';
import '../theme/typography.dart';
import '../widgets/badges.dart';
import 'bookings/bookings_screen.dart';
import 'content/content_screen.dart';
import 'discover/discover_screen.dart';
import 'profile/profile_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  static const _pages = [
    DiscoverScreen(),
    BookingsScreen(),
    ContentScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final needsYou = context.select<AppState, int>((s) => s.needsYou.length);
    final due = context.select<AppState, int>(
      (s) => s.inProgress.where((b) => !b.deliverablesDone).length,
    );

    return Scaffold(
      backgroundColor: AppColors.page,
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.white,
          border: Border(top: BorderSide(color: AppColors.line)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 62,
            child: Row(
              children: [
                _Tab(
                  icon: Icons.explore_outlined,
                  activeIcon: Icons.explore,
                  label: 'Discover',
                  selected: _index == 0,
                  onTap: () => setState(() => _index = 0),
                ),
                _Tab(
                  icon: Icons.handshake_outlined,
                  activeIcon: Icons.handshake,
                  label: 'Collabs',
                  badge: needsYou,
                  selected: _index == 1,
                  onTap: () => setState(() => _index = 1),
                ),
                _Tab(
                  icon: Icons.play_circle_outline,
                  activeIcon: Icons.play_circle,
                  label: 'Content',
                  badge: due,
                  selected: _index == 2,
                  onTap: () => setState(() => _index = 2),
                ),
                _Tab(
                  icon: Icons.person_outline,
                  activeIcon: Icons.person,
                  label: 'Profile',
                  selected: _index == 3,
                  onTap: () => setState(() => _index = 3),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.badge = 0,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int badge;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.ink : AppColors.faint;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(selected ? activeIcon : icon, size: 23, color: color),
                if (badge > 0)
                  Positioned(
                    right: -8,
                    top: -5,
                    child: CountDot(badge),
                  ),
              ],
            ),
            Gaps.h4,
            Text(
              label,
              style: AppText.micro.copyWith(
                color: color,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
