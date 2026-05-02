import 'package:flutter/material.dart';
import '../core/theme.dart';
import 'package:lingua/widgets/bottom_nav_bar.dart';
import 'package:lingua/screens/learning_path_screen.dart';
import 'package:lingua/screens/practice_hub_screen.dart';
import 'package:lingua/screens/leaderboard_screen.dart';
import 'package:lingua/screens/profile_stats_screen.dart';

import 'package:lingua/widgets/top_nav_bar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tabIndex = 0;
  final GlobalKey<AppTopNavBarState> _topNavKey = GlobalKey<AppTopNavBarState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      extendBody: true,
      body: Stack(
        children: [
          IndexedStack(
            index: _tabIndex,
            children: const [
              LearningPathScreen(),
              PracticeHubScreen(),
              LeaderboardScreen(),
              ProfileStatsScreen(),
            ],
          ),
          AppTopNavBar(key: _topNavKey),
        ],
      ),
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: _tabIndex,
        onTabSelected: (index) {
          setState(() {
            _tabIndex = index;
          });
          // Optional: refresh user data when switching tabs
          _topNavKey.currentState?.refresh();
        },
      ),
    );
  }
}
