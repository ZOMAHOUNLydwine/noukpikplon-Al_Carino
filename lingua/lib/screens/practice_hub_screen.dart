import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../widgets/top_nav_bar.dart';
import 'dart:ui';

class PracticeHubScreen extends StatelessWidget {
  const PracticeHubScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Stack(
        children: [
          // Main Content
          SingleChildScrollView(
            padding: const EdgeInsets.only(top: 100, bottom: 120, left: 24, right: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildMissionSection(),
                const SizedBox(height: 40),
                _buildPracticeGrid(context),
                const SizedBox(height: 40),
                _buildWeeklyPerformance(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMissionSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('OBJECTIF ATTEINT', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 2, color: AppColors.onSurfaceVariant)),
                SizedBox(height: 4),
                Text('Mission du Jour', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 32, fontWeight: FontWeight.w900, color: AppColors.onSurface)),
              ],
            ),
            const Text('80%', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 32, fontWeight: FontWeight.w900, color: AppColors.primary)),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          height: 24,
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: 0.8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryContainer],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Align(
                alignment: Alignment.centerRight,
                child: Container(
                  width: 10,
                  height: 24,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2), // Light reflection
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Row(
          children: [
            const Icon(Icons.auto_awesome, color: AppColors.primary, size: 16),
            const SizedBox(width: 8),
            const Expanded(
              child: Text('Terminez 2 exercices de plus pour atteindre votre objectif quotidien !', style: TextStyle(fontFamily: 'Be Vietnam Pro', fontWeight: FontWeight.w600, color: AppColors.onSurfaceVariant)),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPracticeGrid(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Calculate a more responsive aspect ratio
        final double screenHeight = MediaQuery.of(context).size.height;
        final double aspectRatio = screenHeight > 800 ? 0.8 : 0.7;

        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: aspectRatio,
          children: [
            _buildPracticeCard(
              context: context,
              title: 'Flashcards de Vocabulaire',
              subtitle: 'Maîtrisez 20 nouveaux mots aujourd\'hui grâce à la répétition espacée.',
              icon: Icons.style,
              color: AppColors.surfaceContainerLow,
              iconBgColor: AppColors.primaryContainer,
              iconColor: AppColors.onPrimaryContainer,
              textColor: AppColors.onSurface,
              route: '/vocabulary_flashcards',
              borderColor: AppColors.surfaceContainerHighest,
            ),
            _buildPracticeCard(
              context: context,
              title: 'Sprint d\'Écoute',
              subtitle: 'Aiguisez votre oreille avec des dialogues à grande vitesse.',
              icon: Icons.headset,
              color: AppColors.secondaryContainer,
              iconBgColor: Colors.white.withValues(alpha: 0.5),
              iconColor: AppColors.onSecondaryContainer,
              textColor: AppColors.onSecondaryContainer,
              route: '/listening_sprint',
              borderColor: AppColors.secondaryDim.withValues(alpha: 0.3),
            ),
            _buildPracticeCard(
              context: context,
              title: 'Atelier d\'Expression Orale',
              subtitle: 'Retours de prononciation par IA pour les voyelles difficiles.',
              icon: Icons.mic,
              color: AppColors.surfaceContainer,
              iconBgColor: AppColors.surfaceContainerHigh,
              iconColor: AppColors.primary,
              textColor: AppColors.onSurface,
              route: '/speaking_workshop',
              borderColor: AppColors.surfaceContainerHighest,
            ),
            _buildPracticeCard(
              context: context,
              title: 'Révision Personnalisée',
              subtitle: 'Corrigeons ces erreurs difficiles des leçons de la semaine dernière.',
              icon: Icons.history_edu,
              color: AppColors.tertiaryContainer,
              iconBgColor: AppColors.onTertiary.withValues(alpha: 0.2),
              iconColor: AppColors.onTertiary,
              textColor: AppColors.onTertiary,
              route: '/personalized_review',
              borderColor: AppColors.tertiaryDim,
            ),
          ],
        );
      }
    );
  }

  Widget _buildPracticeCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required Color iconBgColor,
    required Color iconColor,
    required Color textColor,
    required String route,
    required Color borderColor,
  }) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, route),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
          border: Border(bottom: BorderSide(color: borderColor, width: 4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: iconBgColor,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            const SizedBox(height: 12),
            Text(
              title, 
              style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 16, fontWeight: FontWeight.bold, color: textColor, height: 1.2),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Text(
                subtitle,
                style: TextStyle(fontFamily: 'Be Vietnam Pro', fontSize: 11, fontWeight: FontWeight.w500, color: textColor.withValues(alpha: 0.8), height: 1.3),
                overflow: TextOverflow.fade,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeeklyPerformance() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: const Color(0xFF313c0f).withValues(alpha: 0.04), blurRadius: 40, offset: const Offset(0, 8))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'Performance Hebdomadaire',
                  style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.onSurface),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.calendar_today, size: 12, color: AppColors.onSurfaceVariant),
                    SizedBox(width: 4),
                    Text('12-18 MAI', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.onSurfaceVariant)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          SizedBox(
            height: 150,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _buildBar('L', 0.4, false),
                _buildBar('M', 0.65, false),
                _buildBar('M', 0.95, true),
                _buildBar('J', 0.5, false),
                _buildBar('V', 0.75, false),
                _buildBar('S', 0.3, false),
                _buildBar('D', 0.2, false),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Divider(color: AppColors.outlineVariant, thickness: 0.5),
          const SizedBox(height: 24),
          Row(
            children: [
              SizedBox(
                width: 60,
                height: 40,
                child: Stack(
                  children: [
                    Positioned(
                      left: 0,
                      child: Container(
                        width: 40, height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                          image: const DecorationImage(image: NetworkImage('https://lh3.googleusercontent.com/aida-public/AB6AXuDOZL3Y-zd5W8TJEq6Dcb0eBqFIDw52TTNqR1U0dC5k3ZQEltTHC2RskGyoAdVcOelBL5yJ4K3INCLPmUamYQqT_jQia6uG50CUNLDU0LrUI_maew9kXIaNd6-E7ZK9SaeRNuSmY_2pT0ErA1SNCM0cfBJDV-hgb3imbu4rq-2fNW5cLlUbo-sXcvyhsiUSlvE3U4X8SGNtu5U2IU2LeoKWlvHwXgUsdejnsumCje0aVYHtJ65vc0NI5ibWuxRq8lu0zPePuJs0yd05'), fit: BoxFit.cover),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 20,
                      child: Container(
                        width: 40, height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                          image: const DecorationImage(image: NetworkImage('https://lh3.googleusercontent.com/aida-public/AB6AXuBuKYtjqf__RWGb-SF5S1zU4CMTrjNdAtRG3TbqNrVMkdvU8C3PilLjjCjnTSVWU2VdJFxK2R_QLFZvMgFVJfXkqWPc9V2PfkuH5H1Vdx03aKr9dtA0t4bYilAMFP--io_TnEreR-5rJb5JSPS2PcFlIEKO6V_U_Kb__6ApL3HqozUCWKKrqdp6mpqu26sUXM8Ta3MLG7JAreJqxiAo69UlMnmrBsg-wBtEl5GCaqGchl2bt79tYIoIYZN5tJx9svGkiWm4R89Uk1kg'), fit: BoxFit.cover),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Expanded(
                child: Text('Vous faites mieux que 84 % de vos amis !', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.onSurfaceVariant)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBar(String label, double heightFraction, bool isToday) {
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: FractionallySizedBox(
                heightFactor: heightFraction,
                child: Container(
                  width: 32,
                  decoration: BoxDecoration(
                    color: isToday ? null : AppColors.surfaceContainer,
                    gradient: isToday ? const LinearGradient(colors: [AppColors.primary, AppColors.primaryContainer], begin: Alignment.bottomCenter, end: Alignment.topCenter) : null,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
                  ),
                  child: !isToday ? Container(
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
                    ),
                  ) : null,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontWeight: FontWeight.bold,
              color: isToday ? AppColors.primary : AppColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
