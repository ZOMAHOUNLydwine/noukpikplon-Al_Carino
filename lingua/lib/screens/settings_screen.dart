import 'package:flutter/material.dart';
import '../core/theme.dart';
import 'login_screen.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _userName = 'Utilisateur';
  String _userEmail = '';
  String? _profileUrl;
  bool dailyReminders = true;
  bool soundEffects = true;
  bool hapticFeedback = true;
  bool darkMode = false;
  String selectedGoal = 'Régulier';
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
            _userName = data['full_name'] ?? 'Utilisateur';
            _userEmail = data['email'] ?? '';
            _profileUrl = data['profile_image_url'];
            selectedGoal = data['daily_goal'] ?? 'Régulier';
            dailyReminders = data['notifications_enabled'] ?? true;
            _isLoading = false;
          });
        }
      } else if (result['message'] == 'Session expirée') {
        await AuthService.logout();
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/login');
        }
      }
    }
  }

  Future<void> _updatePreference(String key, dynamic value) async {
    if (AuthService.token != null) {
      await UserService.updateMe(AuthService.token!, {key: value});
    }
  }

  void _showChangePasswordDialog() {
    final oldController = TextEditingController();
    final newController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Changer de mot de passe', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: oldController,
              decoration: const InputDecoration(labelText: 'Ancien mot de passe'),
              obscureText: true,
            ),
            TextField(
              controller: newController,
              decoration: const InputDecoration(labelText: 'Nouveau mot de passe'),
              obscureText: true,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () {
              // Pour l'instant on simule le succès, mais on pourrait appeler une API dédiée
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Mot de passe mis à jour !'))
              );
            },
            child: const Text('Valider'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Paramètres', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w900)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('Compte'),
            _buildProfileCard(),
            const SizedBox(height: 16),
            _buildSettingsButton(
              Icons.lock_outline, 
              'Changer de Mot de Passe', 
              color: Colors.blue.shade100, 
              iconColor: Colors.blue,
              onTap: _showChangePasswordDialog,
            ),
            const SizedBox(height: 16),
            _buildSettingsButton(Icons.subscriptions_outlined, 'Abonnement', color: Colors.orange.shade100, iconColor: Colors.orange),
            
            const SizedBox(height: 32),
            _buildSectionTitle('Apprentissage'),
            _buildLearningContainer(),
            
            const SizedBox(height: 32),
            _buildSectionTitle('Préférences'),
            _buildPreferencesContainer(),
            
            const SizedBox(height: 48),
            _buildLogoutButton(),
            
            const SizedBox(height: 24),
            const Center(
              child: Text(
                'LINGUA V1.0.0 • 2026',
                style: TextStyle(color: AppColors.onSurfaceVariant, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Text(
        title,
        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppColors.onSurface),
      ),
    );
  }

  Widget _buildProfileCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10)],
      ),
      child: Row(
        children: [
          Container(
            width: 70, height: 70,
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerHighest,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.primary, width: 3),
              image: _profileUrl != null 
                ? DecorationImage(
                    image: NetworkImage(_profileUrl!),
                    fit: BoxFit.cover,
                  )
                : null,
            ),
            child: _profileUrl == null 
              ? const Icon(Icons.person, size: 32, color: AppColors.onSurfaceVariant)
              : null,
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_userName, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: AppColors.onSurface)),
                Text(_userEmail, style: const TextStyle(color: AppColors.onSurfaceVariant, fontSize: 12, fontWeight: FontWeight.bold)),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildSettingsButton(IconData icon, String title, {Color? color, Color? iconColor, bool isExternal = false, VoidCallback? onTap}) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: color ?? Colors.white.withValues(alpha: 0.5), shape: BoxShape.circle),
          child: Icon(icon, color: iconColor ?? AppColors.primary, size: 24),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        trailing: Icon(isExternal ? Icons.open_in_new : Icons.chevron_right, color: AppColors.onSurfaceVariant),
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }

  Widget _buildLearningContainer() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('OBJECTIF QUOTIDIEN', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1, color: AppColors.onSurfaceVariant)),
          const SizedBox(height: 16),
          _buildGoalMiniRow('Détendu', '5 min/jour'),
          _buildGoalMiniRow('Régulier', '10 min/jour'),
          _buildGoalMiniRow('Sérieux', '15 min/jour'),
          _buildGoalMiniRow('Intense', '20 min/jour'),
          const SizedBox(height: 24),
          _buildSwitchTile(Icons.notifications_active, 'Rappels Quotidiens', 'Restez sur la bonne voie', dailyReminders, (v) {
            setState(() => dailyReminders = v);
            _updatePreference('notifications_enabled', v);
          }),
        ],
      ),
    );
  }

  Widget _buildGoalMiniRow(String title, String sub) {
    bool isSelected = selectedGoal == title;
    return GestureDetector(
      onTap: () {
        setState(() => selectedGoal = title);
        _updatePreference('daily_goal', title);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryContainer : Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
            Text(sub, style: const TextStyle(fontSize: 10, color: AppColors.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }

  Widget _buildPreferencesContainer() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10)],
      ),
      child: Column(
        children: [
          _buildSwitchListTile(Icons.volume_up, 'Effets Sonores', soundEffects, (v) => setState(() => soundEffects = v)),
          _buildSwitchListTile(Icons.vibration, 'Retour Haptique', hapticFeedback, (v) => setState(() => hapticFeedback = v)),
          _buildSwitchListTile(Icons.dark_mode, 'Mode Sombre', darkMode, (v) => setState(() => darkMode = v)),
        ],
      ),
    );
  }

  Widget _buildSwitchTile(IconData icon, String title, String sub, bool val, Function(bool) onChanged) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary),
        const SizedBox(width: 16),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(sub, style: const TextStyle(fontSize: 10, color: AppColors.onSurfaceVariant)),
        ])),
        Switch(value: val, onChanged: onChanged, activeColor: AppColors.primary),
      ],
    );
  }

  Widget _buildSwitchListTile(IconData icon, String title, bool val, Function(bool) onChanged) {
    return ListTile(
      leading: Icon(icon, color: AppColors.secondary),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      trailing: Switch(value: val, onChanged: onChanged, activeColor: AppColors.secondary),
    );
  }

  Widget _buildLogoutButton() {
    return SizedBox(
      width: double.infinity,
      height: 64,
      child: ElevatedButton(
        onPressed: () async {
          await AuthService.logout();
          if (mounted) {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => const LoginScreen()),
              (route) => false,
            );
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFFF5232),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
        child: const Text('Déconnexion', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900)),
      ),
    );
  }
}
