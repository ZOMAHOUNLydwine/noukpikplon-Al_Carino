import 'package:flutter/material.dart';
import '../core/theme.dart';
import 'dart:ui';

class PersonalizedReviewScreen extends StatelessWidget {
  const PersonalizedReviewScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                _buildHeader(context),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                    child: Column(
                      children: [
                        _buildHeroSection(),
                        const SizedBox(height: 32),
                        _buildSmartMistakeDrillCard(),
                        const SizedBox(height: 32),
                        _buildRecentMistakesSection(),
                        const SizedBox(height: 48),
                        _buildGridLinks(),
                        const SizedBox(height: 40),
                        _buildMascotQuote(),
                        const SizedBox(height: 120), // Bottom padding for nav
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          

        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      height: 64,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back, color: AppColors.primary),
                onPressed: () => Navigator.pop(context),
              ),
              const SizedBox(width: 8),
              const Text('Pratique', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.onSurface, letterSpacing: -0.5)),
            ],
          ),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.tertiaryContainer.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.tertiary.withValues(alpha: 0.1)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.bolt, color: AppColors.tertiaryFixed, size: 20),
                    SizedBox(width: 8),
                    Text('124', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.tertiary)),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              const Icon(Icons.favorite, color: Color(0xFF58CC02), size: 28),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeroSection() {
    return Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 80, height: 80,
              decoration: BoxDecoration(
                color: AppColors.tertiaryContainer.withValues(alpha: 0.3),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.auto_fix_high, size: 40, color: AppColors.tertiary),
            ),
            Positioned(
              top: -4, right: -4,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.errorContainer,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.background, width: 2),
                ),
                child: const Text('8 NOUVEAUX', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontWeight: FontWeight.bold, fontSize: 10, color: AppColors.onErrorContainer)),
              ),
            )
          ],
        ),
        const SizedBox(height: 24),
        const Text('Révision Personnalisée', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: -0.5, color: AppColors.onSurface)),
        const SizedBox(height: 12),
        const Text("Transformons ces faiblesses en forces !", textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Be Vietnam Pro', fontSize: 16, color: AppColors.onSurfaceVariant)),
      ],
    );
  }

  Widget _buildSmartMistakeDrillCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [AppColors.tertiary, AppColors.tertiaryDim], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: AppColors.tertiary.withValues(alpha: 0.15), blurRadius: 40, offset: const Offset(0, 20))],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            right: -24,
            bottom: -24,
            child: Icon(Icons.psychology, size: 120, color: Colors.white.withValues(alpha: 0.1)),
          ),
          Column(
            children: [
              const Text('Exercice d\'Erreurs Intelligentes', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
              const SizedBox(height: 8),
              Text('Révisez les 8 mots avec lesquels vous avez eu des difficultés récemment', style: TextStyle(fontFamily: 'Be Vietnam Pro', fontSize: 14, color: Colors.white.withValues(alpha: 0.9))),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.tertiary,
                  elevation: 8,
                  shadowColor: Colors.black26,
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Lancer le Quiz Concentré', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontWeight: FontWeight.bold, fontSize: 16)),
                    SizedBox(width: 8),
                    Icon(Icons.arrow_forward, size: 20),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRecentMistakesSection() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Erreurs Récentes', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.onSurface)),
            Text('Tout Effacer', style: TextStyle(fontFamily: 'Be Vietnam Pro', fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.tertiary)),
          ],
        ),
        const SizedBox(height: 24),
        _buildMistakeItem(
          icon: Icons.translate,
          iconBg: AppColors.errorContainer.withValues(alpha: 0.1),
          iconColor: AppColors.error,
          word: "l'ordinateur",
          reason: 'Confondue avec : "le téléviseur"',
          priority: 'Haute Priorité',
          priorityColor: AppColors.error,
          level: 3,
        ),
        const SizedBox(height: 16),
        _buildMistakeItem(
          icon: Icons.record_voice_over,
          iconBg: AppColors.secondaryContainer.withValues(alpha: 0.2),
          iconColor: AppColors.secondary,
          word: "bibliothèque",
          reason: 'Erreur de prononciation (2 tentatives)',
          priority: 'Moyenne',
          priorityColor: AppColors.onSurfaceVariant.withValues(alpha: 0.6),
          level: 2,
        ),
        const SizedBox(height: 16),
        _buildMistakeItem(
          icon: Icons.spellcheck,
          iconBg: AppColors.primaryContainer.withValues(alpha: 0.2),
          iconColor: AppColors.primary,
          word: "beaucoup",
          reason: 'Orthographe : "u" manquant',
          priority: 'Basse',
          priorityColor: AppColors.onSurfaceVariant.withValues(alpha: 0.6),
          level: 1,
        ),
      ],
    );
  }

  Widget _buildMistakeItem({required IconData icon, required Color iconBg, required Color iconColor, required String word, required String reason, required String priority, required Color priorityColor, required int level}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: iconColor),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(word, style: const TextStyle(fontFamily: 'Plus Jakarta Sans', fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.onSurface)),
                Text(reason, style: const TextStyle(fontFamily: 'Be Vietnam Pro', fontWeight: FontWeight.w500, fontSize: 12, color: AppColors.onSurfaceVariant)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(priority.toUpperCase(), style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontWeight: FontWeight.bold, fontSize: 10, letterSpacing: 1, color: priorityColor)),
              const SizedBox(height: 4),
              Row(
                children: [
                  _buildPriorityDot(level >= 1 ? priorityColor : AppColors.outlineVariant.withValues(alpha: 0.3)),
                  _buildPriorityDot(level >= 2 ? priorityColor : AppColors.outlineVariant.withValues(alpha: 0.3)),
                  _buildPriorityDot(level >= 3 ? priorityColor : AppColors.outlineVariant.withValues(alpha: 0.3)),
                ],
              )
            ],
          )
        ],
      ),
    );
  }

  Widget _buildPriorityDot(Color color) {
    return Container(
      width: 8, height: 4,
      margin: const EdgeInsets.only(left: 2),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  Widget _buildGridLinks() {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: AppColors.surfaceContainerHigh, borderRadius: BorderRadius.circular(16)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.history, color: AppColors.tertiary),
                const SizedBox(height: 12),
                const Text('Historique des Révisions', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontWeight: FontWeight.bold, fontSize: 14)),
                const Text('420 éléments maîtrisés', style: TextStyle(fontFamily: 'Be Vietnam Pro', fontSize: 12, color: AppColors.onSurfaceVariant)),
              ],
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: AppColors.surfaceContainerHigh, borderRadius: BorderRadius.circular(16)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.lightbulb, color: AppColors.secondary),
                const SizedBox(height: 12),
                const Text('Astuces de Grammaire', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontWeight: FontWeight.bold, fontSize: 14)),
                const Text('Lié aux erreurs', style: TextStyle(fontFamily: 'Be Vietnam Pro', fontSize: 12, color: AppColors.onSurfaceVariant)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMascotQuote() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 64, height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.primaryContainer, width: 2),
              image: const DecorationImage(
                image: NetworkImage('https://lh3.googleusercontent.com/aida-public/AB6AXuDyjWd9mzjDA3vzXuJh4K16_cko1f0FdnxxVG_6RDOA5-cvqT-e7_NoKcEfS-S7NGa2p5vD6jJxI--4JlGcAk292aEPRHHCg888LDGqJcczGKwqK_an9k64U7y2_Yw5htYR2q10kNj3iZWPmeRQszT0BTfPBnGvZiFv73BiwZA0sZGUXaZfbpc9NrUos1_fSRXF4TbDZPPyfTOMPu4QkDAIRwW0phEzl3Be4AeSocJ-MimPzdwIFWhZhGZ73VaNHFPtXehWPb_5tZ0Y'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('"S\'exercer sur ses erreurs est le moyen le plus rapide de parler couramment. Vous pouvez le faire !"', style: TextStyle(fontFamily: 'Be Vietnam Pro', fontSize: 12, fontStyle: FontStyle.italic, color: AppColors.onSurfaceVariant, height: 1.4)),
                const SizedBox(height: 8),
                const Text('— PROF. VIBE', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontWeight: FontWeight.bold, fontSize: 10, color: AppColors.primary)),
              ],
            ),
          )
        ],
      ),
    );
  }


}
