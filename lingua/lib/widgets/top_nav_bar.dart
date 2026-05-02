import 'package:flutter/material.dart';
import 'dart:ui';
import 'dart:async';
import '../core/theme.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';

class AppTopNavBar extends StatefulWidget {
  const AppTopNavBar({Key? key}) : super(key: key);

  @override
  State<AppTopNavBar> createState() => AppTopNavBarState();
}

class AppTopNavBarState extends State<AppTopNavBar> {
  String _userName = '';
  String? _profileUrl;
  int _streak = 0;
  int _gems = 100;
  int _hearts = 5;
  int _gameLevel = 1;
  DateTime? _lastHeartUpdate;
  String _timeUntilNextHeart = '';
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_hearts < 5 && _lastHeartUpdate != null) {
        _calculateTimeRemaining();
      }
    });
  }

  void _calculateTimeRemaining() {
    final now = DateTime.now().toUtc();
    final nextHeartAt = _lastHeartUpdate!.add(const Duration(hours: 2));
    final difference = nextHeartAt.difference(now);

    if (difference.isNegative) {
      // Should have regenerated, reload to sync
      _loadUserData();
    } else {
      final minutes = difference.inMinutes;
      final seconds = difference.inSeconds % 60;
      if (mounted) {
        setState(() {
          _timeUntilNextHeart = "${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}";
        });
      }
    }
  }

  Future<void> refresh() async {
    await _loadUserData();
  }

  Future<void> _loadUserData() async {
    if (AuthService.token != null) {
      try {
        final result = await UserService.getCurrentUser(AuthService.token!);
        if (result['success']) {
          if (mounted) {
            final data = result['data'];
            setState(() {
              _userName = data['full_name'] ?? '';
              _profileUrl = data['profile_image_url'];
              _streak = data['streak'] ?? 0;
              _gems = data['gems'] ?? 100;
              _hearts = data['hearts'] ?? 5;
              _gameLevel = data['game_level'] ?? 1;
              if (data['last_heart_update_at'] != null) {
                _lastHeartUpdate = DateTime.parse(data['last_heart_update_at']).toUtc();
              }
            });
          }
        } else if (result['message'] == 'Session expirée') {
          await AuthService.logout();
          if (mounted) {
            Navigator.pushReplacementNamed(context, '/login');
          }
        }
      } catch (e) {
        print('Error loading user data: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            height: 100, // accommodate safe area
            padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top, left: 24, right: 24),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.6),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF313c0f).withValues(alpha: 0.06),
                  blurRadius: 48,
                  offset: const Offset(0, 32),
                )
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // User Profile & Title
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.primaryContainer, width: 2),
                          color: AppColors.surfaceContainerHighest,
                          image: _profileUrl != null 
                            ? DecorationImage(
                                image: NetworkImage(_profileUrl!),
                                fit: BoxFit.cover,
                              )
                            : null,
                        ),
                        child: _profileUrl == null 
                          ? const Icon(Icons.person, size: 20, color: AppColors.onSurfaceVariant)
                          : null,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _userName.isEmpty ? 'Chargement...' : _userName,
                              style: const TextStyle(
                                fontFamily: 'Plus Jakarta Sans',
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.onSurface,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              'NIVEAU $_gameLevel',
                              style: const TextStyle(
                                fontFamily: 'Plus Jakarta Sans',
                                fontSize: 9,
                                fontWeight: FontWeight.w900,
                                color: AppColors.primary,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // Stats Pills
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 4,
                      )
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('$_streak 🔥', style: const TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.primary)),
                      const SizedBox(width: 10),
                      Text('$_gems 💎', style: const TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.primary)),
                      const SizedBox(width: 10),
                      Row(
                        children: [
                          Text('$_hearts ❤️', style: const TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.error)),
                          if (_hearts < 5 && _timeUntilNextHeart.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(left: 4),
                              child: Text(
                                _timeUntilNextHeart,
                                style: const TextStyle(
                                  fontFamily: 'Plus Jakarta Sans',
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.onSurfaceVariant,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
