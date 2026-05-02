import 'package:flutter/material.dart';
import '../core/theme.dart';

class TeamSprintScreen extends StatelessWidget {
  const TeamSprintScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: const Text('Sprint d\'Équipe', style: TextStyle(fontWeight: FontWeight.w900)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.secondaryContainer.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Column(
                children: [
                  Icon(Icons.groups_rounded, size: 64, color: AppColors.secondary),
                  SizedBox(height: 16),
                  Text('Niveau 5 : Travaillez Ensemble !', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                  SizedBox(height: 8),
                  Text('Terminez des exercices pour booster le score de votre équipe.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.onSurfaceVariant)),
                ],
              ),
            ),
            const SizedBox(height: 32),
            Expanded(
              child: ListView(
                children: [
                  _buildTeamMember('Aria Rivers', 450, true),
                  _buildTeamMember('Leo Rivers', 320, false),
                  _buildTeamMember('Sam Rivers', 120, false),
                ],
              ),
            ),
            SizedBox(
              width: double.infinity,
              height: 64,
              child: ElevatedButton(
                onPressed: () {},
                child: const Text('REJOINDRE LE SPRINT', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildTeamMember(String name, int xp, bool isLeader) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(backgroundColor: AppColors.primaryContainer, child: const Icon(Icons.person, color: AppColors.primary)),
          const SizedBox(width: 16),
          Expanded(child: Text(name, style: const TextStyle(fontWeight: FontWeight.bold))),
          if (isLeader) Icon(Icons.star, color: Colors.amber.shade700, size: 16),
          const SizedBox(width: 8),
          Text('$xp XP', style: const TextStyle(fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }
}
