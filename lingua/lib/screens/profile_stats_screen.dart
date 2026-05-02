import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../widgets/top_nav_bar.dart';
import 'settings_screen.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';
import 'dart:ui';

class ProfileStatsScreen extends StatefulWidget {
  const ProfileStatsScreen({Key? key}) : super(key: key);

  @override
  State<ProfileStatsScreen> createState() => _ProfileStatsScreenState();
}

class _ProfileStatsScreenState extends State<ProfileStatsScreen> {
  String _userName = '';
  String? _profileUrl;
  int _xp = 0;
  int _streak = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    if (AuthService.token != null) {
      final result = await UserService.getCurrentUser(AuthService.token!);
      if (result['success']) {
        if (mounted) {
          final data = result['data'];
          setState(() {
            _userName = data['full_name'] ?? '';
            _profileUrl = data['profile_image_url'];
            _xp = data['xp'] ?? 0;
            _streak = data['streak'] ?? 0;
            _isLoading = false;
          });
        }
      } else {
        if (mounted) setState(() => _isLoading = false);
      }
    } else {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.only(top: 100, bottom: 100, left: 24, right: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildProfileHero(context),
                const SizedBox(height: 32),
                const Text('Votre Progression', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.onSurface)),
                const SizedBox(height: 24),
                _buildBentoGrid(),
                const SizedBox(height: 32),
                _buildAchievementsHeader(),
                const SizedBox(height: 24),
                _buildAchievementsGrid(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileHero(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              GestureDetector(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const SettingsScreen())),
                child: Container(
                  width: 44, height: 44,
                  decoration: const BoxDecoration(color: AppColors.surfaceContainerHighest, shape: BoxShape.circle),
                  child: const Icon(Icons.settings, color: AppColors.onSurface, size: 24),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Transform.rotate(
                    angle: -0.05,
                    child: Container(
                      width: 110, height: 110,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 20, offset: const Offset(0, 10))],
                        image: _profileUrl != null 
                          ? DecorationImage(
                              image: NetworkImage(_profileUrl!),
                              fit: BoxFit.cover,
                            )
                          : null,
                      ),
                      child: _profileUrl == null 
                        ? const Icon(Icons.person, size: 48, color: AppColors.onSurfaceVariant)
                        : null,
                    ),
                  ),
                  Positioned(
                    bottom: -4, right: -4,
                    child: Transform.rotate(
                      angle: 0.1,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(10), boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 8)]),
                        child: const Icon(Icons.verified, color: AppColors.onPrimary, size: 18),
                      ),
                    ),
                  )
                ],
              ),
              const SizedBox(width: 24),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_userName, style: const TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.onSurface, letterSpacing: -0.5)),
                    const Text('Inscrit(e) en avril 2026', style: TextStyle(fontFamily: 'Be Vietnam Pro', fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.onSurfaceVariant)),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _buildTag('VOIE POLYGLOTTE', AppColors.secondaryContainer, AppColors.onSecondaryContainer),
                        _buildTag('ADOPTEUR PRÉCOCE', AppColors.tertiaryContainer, AppColors.onTertiaryContainer),
                      ],
                    )
                  ],
                ),
              )
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTag(String txt, Color bg, Color textC) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      child: Text(txt, style: TextStyle(fontFamily: 'Plus Jakarta Sans', color: textC, fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
    );
  }

  Widget _buildBentoGrid() {
    return Column(
      children: [
        Row(
          children: [
             Expanded(child: _buildStatItem('$_xp', 'XP Total', Icons.stars, AppColors.surfaceContainerHighest, iconColor: AppColors.tertiaryFixed, textColor: AppColors.onSurface, isDark: false)),
             const SizedBox(width: 16),
             Expanded(child: _buildStatItem('$_streak', 'Jours de Série', Icons.local_fire_department, AppColors.errorContainer, isDark: true)),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
             Expanded(child: _buildStatItem('Bronze', 'Ligue Actuelle', Icons.shield, AppColors.secondary, isDark: true, iconColor: AppColors.secondaryFixed)),
             const SizedBox(width: 16),
             Expanded(child: _buildStatItem('#100+', 'Rang Mondial', Icons.leaderboard, AppColors.primary, isDark: true, iconColor: AppColors.primaryContainer)),
          ],
        ),
      ],
    );
  }

  Widget _buildStatItem(String val, String label, IconData icon, Color bg, {bool isDark = false, Color? iconColor, Color? textColor}) {
    return Container(
      height: 192,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(24)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: iconColor ?? (isDark ? Colors.white : AppColors.primary), size: 36),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(val, style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 28, fontWeight: FontWeight.w900, color: textColor ?? (isDark ? Colors.white : AppColors.onSurface))),
              Text(label.toUpperCase(), style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 12, fontWeight: FontWeight.bold, color: isDark ? Colors.white.withValues(alpha: 0.8) : AppColors.onSurfaceVariant, letterSpacing: -0.5)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementsHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        const Text('Succès', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.onSurface)),
        const Text('0 / 24 Débloqués', style: TextStyle(fontFamily: 'Be Vietnam Pro', fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.primary)),
      ],
    );
  }

  Widget _buildAchievementsGrid() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 3,
      mainAxisSpacing: 24,
      crossAxisSpacing: 24,
      childAspectRatio: 0.75,
      children: [
        _buildAchievement('PREMIERS PAS', Icons.lock, AppColors.onSurfaceVariant, null, locked: true),
        _buildAchievement('RAT DE BIBLIOTHÈQUE', Icons.lock, AppColors.onSurfaceVariant, null, locked: true),
        _buildAchievement('VÉTÉRAN', Icons.lock, AppColors.onSurfaceVariant, null, locked: true),
        _buildAchievement('DÉMON DE LA VITESSE', Icons.lock, AppColors.onSurfaceVariant, null, locked: true),
        _buildAchievement('OISEAU DE NUIT', Icons.lock, AppColors.onSurfaceVariant, null, locked: true),
        _buildAchievement('LÉGENDAIRE', Icons.lock, AppColors.onSurfaceVariant, null, locked: true),
      ],
    );
  }

  Widget _buildAchievement(String title, IconData icon, Color iconC, List<Color>? gradientColors, {bool locked = false}) {
    return Column(
      children: [
        Container(
          width: 80, height: 80,
          decoration: BoxDecoration(
            gradient: gradientColors != null ? LinearGradient(colors: gradientColors, begin: Alignment.topLeft, end: Alignment.bottomRight) : null,
            color: locked ? AppColors.surfaceContainerHighest : null,
            shape: BoxShape.circle,
            border: Border.all(color: locked ? AppColors.surfaceVariant : AppColors.surfaceContainerHighest, width: 4),
            boxShadow: locked ? [] : [const BoxShadow(color: Colors.black12, blurRadius: 15)],
          ),
          child: Icon(icon, color: iconC, size: 36),
        ),
        const SizedBox(height: 12),
        Text(title, textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 10, fontWeight: FontWeight.bold, color: locked ? AppColors.onSurfaceVariant : AppColors.onSurface, letterSpacing: -0.5)),
      ],
    );
  }

}
