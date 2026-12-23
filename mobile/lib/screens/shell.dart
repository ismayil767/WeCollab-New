import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../theme/colors.dart';
import '../widgets/nav_bar.dart';
import 'collabs/collabs_screen.dart';
import 'feed/feed_screen.dart';
import 'inbox/inbox_screen.dart';
import 'profile/profile_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final needsYou = state.needsYou.length;
    final unread = state.unreadCount;

    return Scaffold(
      backgroundColor: AppColors.white,
      extendBody: true,
      body: IndexedStack(
        index: _index,
        children: const [
          FeedScreen(),
          CollabsScreen(),
          InboxScreen(),
          ProfileScreen(),
        ],
      ),
      bottomNavigationBar: FloatingNavBar(
        index: _index,
        onChanged: (i) => setState(() => _index = i),
        items: [
          const NavItem(icon: Icons.explore_outlined, label: 'Explore'),
          NavItem(
            icon: Icons.calendar_today_outlined,
            label: 'Collabs',
            badge: needsYou,
          ),
          NavItem(
            icon: Icons.inbox_outlined,
            label: 'Inbox',
            badge: unread,
          ),
          const NavItem(icon: Icons.person_outline, label: 'Profile'),
        ],
      ),
    );
  }
}
