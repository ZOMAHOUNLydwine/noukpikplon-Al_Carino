import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../widgets/top_nav_bar.dart';
import 'dart:ui';

import '../services/auth_service.dart';
import '../services/user_service.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({Key? key}) : super(key: key);

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  int _currentTab = 0; // 0: Global, 1: Friends
  bool _isLoading = true;
  List<dynamic> _leagues = [];
  dynamic _currentLeague;
  List<dynamic> _leaderboard = [];
  dynamic _currentUserRank;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      // Load leagues
      final leaguesResponse = await http.get(
        Uri.parse('https://delia-widowly-architecturally.ngrok-free.dev/api/v1/social/leagues'),
        headers: {'Authorization': 'Bearer ${AuthService.token}'},
      );
      
      if (leaguesResponse.statusCode == 200) {
        _leagues = json.decode(utf8.decode(leaguesResponse.bodyBytes));
      }

      // Load user info to get league_id
      final userResponse = await http.get(
        Uri.parse('https://delia-widowly-architecturally.ngrok-free.dev/api/v1/users/me'),
        headers: {'Authorization': 'Bearer ${AuthService.token}'},
      );
      
      if (userResponse.statusCode == 200) {
        final userData = json.decode(utf8.decode(userResponse.bodyBytes));
        if (userData['league_id'] != null && _leagues.isNotEmpty) {
          _currentLeague = _leagues.firstWhere((l) => l['id'] == userData['league_id'], orElse: () => null);
        } else if (_leagues.isNotEmpty) {
          _currentLeague = _leagues[0]; // Fallback to first league
        }
      }

      await _fetchLeaderboard();
    } catch (e) {
      print('Error loading leaderboard: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _fetchLeaderboard() async {
    try {
      final endpoint = _currentTab == 0 ? 'global' : 'friends';
      final response = await http.get(
        Uri.parse('https://delia-widowly-architecturally.ngrok-free.dev/api/v1/social/leaderboard/$endpoint'),
        headers: {'Authorization': 'Bearer ${AuthService.token}'},
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        if (mounted) {
          setState(() {
            _leaderboard = data;
            // Find current user rank
            final currentUserId = AuthService.token != null ? 1 : 0; // Simplified for now, should get from User data
            // Actually better to check full_name or id from userData fetched above
          });
        }
      }
    } catch (e) {
      print('Error fetching leaderboard: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.only(top: 100, bottom: 120, left: 24, right: 24),
            child: Column(
              children: [
                _buildLeagueHeaderCard(),
                const SizedBox(height: 32),
                _buildTabNavigation(),
                const SizedBox(height: 24),
                _buildLeaderboardList(),
                const SizedBox(height: 40),
                _buildSocialCTA(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLeagueHeaderCard() {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [AppColors.primary, AppColors.primaryDim], begin: Alignment.topLeft, end: Alignment.bottomRight),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.3), blurRadius: 40, offset: const Offset(0, 20))],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
               Row(
                 crossAxisAlignment: CrossAxisAlignment.start,
                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
                 children: [
                   const Expanded(
                     child: Column(
                       crossAxisAlignment: CrossAxisAlignment.start,
                       children: [
                         Text('Ligue de Bronze', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 24, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: -0.5)),
                         SizedBox(height: 4),
                         Text("Le top 10 passe en Ligue d'Argent", style: TextStyle(fontFamily: 'Be Vietnam Pro', fontSize: 14, fontWeight: FontWeight.w500, color: Colors.white70)),
                       ],
                     ),
                   ),
                   Container(
                     padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                     decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(16)),
                     child: const Column(
                       children: [
                         Text('SE TERMINE DANS', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white70, letterSpacing: 1)),
                         Text('2j 14h', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 18, fontWeight: FontWeight.w900, color: Colors.white)),
                       ],
                     ),
                   )
                 ],
               ),
               const SizedBox(height: 24),
               Stack(
                 children: [
                   Container(
                     height: 16,
                     decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(8)),
                   ),
                   FractionallySizedBox(
                     widthFactor: 0.75,
                     child: Container(
                       height: 16,
                       decoration: BoxDecoration(color: AppColors.tertiaryFixed, borderRadius: BorderRadius.circular(8), boxShadow: [BoxShadow(color: AppColors.tertiaryFixed.withValues(alpha: 0.6), blurRadius: 15)]),
                     ),
                   ),
                 ],
               ),
               const SizedBox(height: 12),
               const Row(
                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
                 children: [
                   Text('RANG ACTUEL : 4ÈME', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1, color: Colors.white)),
                   Text('ZONE DE PROMOTION', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1, color: Colors.white)),
                 ],
               )
            ],
          ),
        ),
        Positioned(
          top: -48,
          right: -16,
          child: Transform.rotate(
            angle: 0.2,
            child: const Icon(Icons.emoji_events, size: 120, color: AppColors.tertiaryFixed),
          ),
        ),
      ],
    );
  }

  Widget _buildTabNavigation() {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(color: AppColors.surfaceContainerLow, borderRadius: BorderRadius.circular(32)),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () {
                if (_currentTab != 0) {
                  setState(() => _currentTab = 0);
                  _fetchLeaderboard();
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: _currentTab == 0 ? AppColors.surfaceContainerHighest : Colors.transparent, 
                  borderRadius: BorderRadius.circular(24)
                ),
                alignment: Alignment.center,
                child: Text('Mondial', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontWeight: FontWeight.bold, fontSize: 14, color: _currentTab == 0 ? AppColors.primary : AppColors.onSurface.withValues(alpha: 0.5))),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () {
                if (_currentTab != 1) {
                  setState(() => _currentTab = 1);
                  _fetchLeaderboard();
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: _currentTab == 1 ? AppColors.surfaceContainerHighest : Colors.transparent, 
                  borderRadius: BorderRadius.circular(24)
                ),
                alignment: Alignment.center,
                child: Text('Amis', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontWeight: FontWeight.bold, fontSize: 14, color: _currentTab == 1 ? AppColors.primary : AppColors.onSurface.withValues(alpha: 0.5))),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLeaderboardList() {
    if (_leaderboard.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Text('Aucun utilisateur dans ce classement pour le moment.', style: TextStyle(fontFamily: 'Be Vietnam Pro', color: AppColors.onSurfaceVariant)),
      );
    }

    return Column(
      children: List.generate(_leaderboard.length, (index) {
        final entry = _leaderboard[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _buildRankRow(
            rank: entry['rank'],
            name: entry['full_name'],
            xp: '${entry['xp']} XP',
            imgUrl: entry['profile_image_url'] ?? '',
            borderColor: entry['rank'] == 1 ? AppColors.tertiaryContainer : (entry['rank'] == 2 ? Colors.grey.shade200 : (entry['rank'] == 3 ? Colors.orange.shade200 : AppColors.surfaceVariant)),
            iconColor: entry['rank'] == 1 ? AppColors.tertiaryFixed : (entry['rank'] == 2 ? Colors.grey.shade400 : (entry['rank'] == 3 ? Colors.orange.shade400 : null)),
            trendIcon: Icons.trending_up,
            trendColor: AppColors.primary,
          ),
        );
      }),
    );
  }

  Widget _buildRankRow({required int rank, required String name, required String xp, Color? iconColor, required String imgUrl, required Color borderColor, String? label, required IconData trendIcon, required Color trendColor, bool faded = false}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: faded ? AppColors.surfaceContainerLow.withValues(alpha: 0.5) : AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 40,
            child: Center(
              child: rank <= 3 
                ? Icon(Icons.workspace_premium, color: iconColor)
                : Text(rank.toString(), style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.onSurface.withValues(alpha: 0.3))),
            ),
          ),
          Container(
            width: 56, height: 56,
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: borderColor, width: 4)),
            child: ClipOval(child: Image.network(imgUrl, fit: BoxFit.cover)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 16, fontWeight: FontWeight.bold, color: faded ? AppColors.onSurface.withValues(alpha: 0.7) : AppColors.onSurface)),
                Text(xp, style: TextStyle(fontFamily: 'Be Vietnam Pro', fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.onSurface.withValues(alpha: 0.6))),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (label != null) ...[
                Text(label, style: const TextStyle(fontFamily: 'Be Vietnam Pro', fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: -0.5, fontStyle: FontStyle.italic, color: AppColors.tertiary)),
                const SizedBox(height: 2),
              ],
              Icon(trendIcon, color: trendColor),
            ],
          )
        ],
      ),
    );
  }

  void _showFindFriendsDialog() {
    String searchQuery = '';
    List<dynamic> results = [];
    bool isSearching = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Text('Trouver des Amis', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: InputDecoration(
                  hintText: 'Nom ou email...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onChanged: (v) => searchQuery = v,
                onSubmitted: (v) async {
                  setModalState(() => isSearching = true);
                  try {
                    final response = await http.get(
                      Uri.parse('https://delia-widowly-architecturally.ngrok-free.dev/api/v1/social/friends/search?query=$searchQuery'),
                      headers: {'Authorization': 'Bearer ${AuthService.token}'},
                    );
                    if (response.statusCode == 200) {
                      setModalState(() {
                        results = json.decode(utf8.decode(response.bodyBytes));
                        isSearching = false;
                      });
                    }
                  } catch (e) {
                    setModalState(() => isSearching = false);
                  }
                },
              ),
              const SizedBox(height: 16),
              if (isSearching) const CircularProgressIndicator(),
              if (results.isNotEmpty) 
                SizedBox(
                  height: 200,
                  width: double.infinity,
                  child: ListView.builder(
                    itemCount: results.length,
                    itemBuilder: (context, index) {
                      final user = results[index];
                      return ListTile(
                        leading: CircleAvatar(child: Text(user['full_name'][0])),
                        title: Text(user['full_name']),
                        trailing: IconButton(
                          icon: const Icon(Icons.person_add, color: AppColors.primary),
                          onPressed: () async {
                            await http.post(
                              Uri.parse('https://delia-widowly-architecturally.ngrok-free.dev/api/v1/social/friends/add/${user['id']}'),
                              headers: {'Authorization': 'Bearer ${AuthService.token}'},
                            );
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ami ajouté !')));
                          },
                        ),
                      );
                    },
                  ),
                )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSocialCTA() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: -48,
            bottom: -48,
            child: Icon(Icons.group_add, size: 160, color: AppColors.onSurface.withValues(alpha: 0.1)),
          ),
          Column(
            children: [
              const Text('Envie de sociabiliser ?', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 24, fontWeight: FontWeight.w900, color: AppColors.onSurface)),
              const SizedBox(height: 8),
              Text("Connectez-vous avec vos amis et boostez vos séries respectives !", textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Be Vietnam Pro', fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.onSurface.withValues(alpha: 0.7))),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _showFindFriendsDialog,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 8,
                  shadowColor: Colors.black26,
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('Trouver des Amis', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white)),
              ),
            ],
          ),
        ],
      ),
    );
  }


}
