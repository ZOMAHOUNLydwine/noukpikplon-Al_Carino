import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../services/learning_service.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';
import 'dart:ui';
import 'placement_test_screen.dart';
import 'home_screen.dart';

class OnboardingWithFlagsScreen extends StatefulWidget {
  const OnboardingWithFlagsScreen({Key? key}) : super(key: key);

  @override
  State<OnboardingWithFlagsScreen> createState() => _OnboardingWithFlagsScreenState();
}

class _OnboardingWithFlagsScreenState extends State<OnboardingWithFlagsScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  
  int? selectedLanguageId;
  int? selectedLevelId;
  String selectedGoal = 'Régulier';
  List<dynamic> languages = [];
  List<dynamic> levels = [];
  bool isLoading = true;
  bool isBeginner = true;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    try {
      final results = await Future.wait([
        LearningService.getLanguages(),
        LearningService.getLevels(),
      ]);
      setState(() {
        languages = results[0];
        levels = results[1];
        if (languages.isNotEmpty) selectedLanguageId = languages[0]['id'];
        if (levels.isNotEmpty) selectedLevelId = levels[0]['id'];
        isLoading = false;
      });
    } catch (e) {
      print('Error loading initial data: $e');
      setState(() => isLoading = false);
    }
  }

  final List<Map<String, dynamic>> goals = [
    {'title': 'Détendu', 'desc': '5 minutes / jour', 'icon': Icons.coffee},
    {'title': 'Régulier', 'desc': '10 minutes / jour', 'icon': Icons.directions_run},
    {'title': 'Sérieux', 'desc': '15 minutes / jour', 'icon': Icons.fitness_center},
    {'title': 'Intense', 'desc': '20 minutes / jour', 'icon': Icons.local_fire_department},
  ];

  Future<void> _handleNext() async {
    if (_currentPage < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      // Final Submit
      setState(() => isLoading = true);
      try {
        if (selectedLanguageId == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Veuillez sélectionner une langue'))
          );
          return;
        }

        // Logic for level determination
        int? finalLevelId;
        if (isBeginner) {
          // If beginner, set to first level (e.g., A1)
          finalLevelId = (levels.isNotEmpty) ? levels[0]['id'] : null;
        } else {
          // If not beginner, we don't set level yet, it will be done via placement test
          finalLevelId = null;
        }

        if (AuthService.token != null) {
          await UserService.updateMe(AuthService.token!, {
            'learning_language_id': selectedLanguageId,
            'current_level_id': finalLevelId,
            'daily_goal': selectedGoal,
          });
        }
        
        if (mounted) {
          if (isBeginner) {
            // Beginners go to profile photo upload
            Navigator.pushReplacementNamed(context, '/onboarding_profile');
          } else {
            // "Already have notions" users go to Placement Test
            Navigator.push(
              context, 
              MaterialPageRoute(
                builder: (c) => PlacementTestScreen(languageId: selectedLanguageId!)
              )
            );
          }
        }
      } catch (e) {
        print('Error in onboarding finish: $e');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Erreur lors de la finalisation : ${e.toString()}'))
          );
        }
      } finally {
        if (mounted) setState(() => isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Background Orbs
          Positioned(
            top: -100,
            right: -50,
            child: _buildBackgroundOrb(AppColors.primary.withValues(alpha: 0.05), 300),
          ),

          SafeArea(
            child: Column(
              children: [
                _buildProgressBar(),
                
                Expanded(
                  child: PageView(
                    controller: _pageController,
                    onPageChanged: (index) => setState(() => _currentPage = index),
                    physics: const NeverScrollableScrollPhysics(), // Force using button
                    children: [
                      _buildLanguageStep(),
                      _buildLevelStep(),
                      _buildGoalStep(),
                    ],
                  ),
                ),
              ],
            ),
          ),

          _buildBottomAction(),
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    double progress = (_currentPage + 1) / 3;
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: _currentPage > 0 
                  ? () => _pageController.previousPage(duration: const Duration(milliseconds: 400), curve: Curves.easeInOut)
                  : () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back_ios_new, size: 20, color: AppColors.onSurfaceVariant),
              ),
              Text(
                'ÉTAPE ${_currentPage + 1} SUR 3',
                style: const TextStyle(
                  fontFamily: 'Plus Jakarta Sans',
                  fontWeight: FontWeight.w900,
                  fontSize: 12,
                  letterSpacing: 2,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 48), // Spacer to balance back button
            ],
          ),
          const SizedBox(height: 16),
          Container(
            height: 8,
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(4),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: progress,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, AppColors.primaryContainer],
                  ),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          const SizedBox(height: 24),
          const Text(
            'Quelle langue souhaitez-vous maîtriser ?',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: AppColors.onSurface,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Choisissez votre parcours linguistique.',
            style: TextStyle(fontFamily: 'Be Vietnam Pro', color: AppColors.onSurfaceVariant),
          ),
          const SizedBox(height: 48),
          _buildLanguageGrid(),
        ],
      ),
    );
  }

  Widget _buildLevelStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          const SizedBox(height: 24),
          const Text(
            'Connaissez-vous déjà cette langue ?',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: AppColors.onSurface,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Cela nous aidera à vous placer au bon endroit.',
            style: TextStyle(fontFamily: 'Be Vietnam Pro', color: AppColors.onSurfaceVariant),
          ),
          const SizedBox(height: 48),
          
          _buildBeginnerOption(
            title: "Je débute totalement",
            subtitle: "Je pars de zéro, apprenez-moi les bases !",
            icon: Icons.baby_changing_station,
            selected: isBeginner,
            onTap: () => setState(() => isBeginner = true),
          ),
          
          const SizedBox(height: 16),
          
          _buildBeginnerOption(
            title: "J'ai déjà des notions",
            subtitle: "Je connais les bases, je veux un test de placement.",
            icon: Icons.school,
            selected: !isBeginner,
            onTap: () => setState(() => isBeginner = false),
          ),
        ],
      ),
    );
  }

  Widget _buildBeginnerOption({required String title, required String subtitle, required IconData icon, required bool selected, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryContainer.withValues(alpha: 0.4) : Colors.white,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.outlineVariant.withValues(alpha: 0.3),
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 56, height: 56,
              decoration: BoxDecoration(
                color: selected ? AppColors.primary : AppColors.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: selected ? Colors.white : AppColors.primary, size: 28),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontFamily: 'Plus Jakarta Sans', fontWeight: FontWeight.bold, fontSize: 18)),
                  const SizedBox(height: 4),
                  Text(subtitle, style: const TextStyle(fontFamily: 'Be Vietnam Pro', color: AppColors.onSurfaceVariant, fontSize: 14)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGoalStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          const SizedBox(height: 24),
          const Text(
            'Quel est votre objectif quotidien ?',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: AppColors.onSurface,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Nous adapterons vos rappels en conséquence.',
            style: TextStyle(fontFamily: 'Be Vietnam Pro', color: AppColors.onSurfaceVariant),
          ),
          const SizedBox(height: 48),
          _buildGoalsList(),
        ],
      ),
    );
  }

  Widget _buildLanguageGrid() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (languages.isEmpty) {
      return const Center(child: Text("Aucune langue disponible"));
    }
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.1,
      ),
      itemCount: languages.length,
      itemBuilder: (context, index) {
        final lang = languages[index];
        final isSelected = selectedLanguageId == lang['id'];

        return GestureDetector(
          onTap: () => setState(() => selectedLanguageId = lang['id']),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primary : Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isSelected ? AppColors.primary : AppColors.outlineVariant.withValues(alpha: 0.3),
                width: 2,
              ),
              boxShadow: [
                if (isSelected)
                  BoxShadow(color: AppColors.primary.withValues(alpha: 0.3), blurRadius: 15, offset: const Offset(0, 8))
                else
                  BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 4)),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 50, height: 50,
                  decoration: const BoxDecoration(shape: BoxShape.circle),
                  child: ClipOval(child: Image.network(lang['flag_url']!, fit: BoxFit.cover)),
                ),
                const SizedBox(height: 12),
                Text(
                  lang['name']!,
                  style: TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isSelected ? Colors.white : AppColors.onSurface,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLevelsList() {
    if (isLoading) return const Center(child: CircularProgressIndicator());
    return Column(
      children: levels.map((lvl) {
        final isSelected = selectedLevelId == lvl['id'];
        return GestureDetector(
          onTap: () => setState(() => selectedLevelId = lvl['id']),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primaryContainer.withValues(alpha: 0.4) : Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isSelected ? AppColors.primary : AppColors.outlineVariant.withValues(alpha: 0.3),
                width: 2,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 48, height: 48,
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primary : AppColors.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      lvl['code'].toUpperCase(),
                      style: TextStyle(
                        color: isSelected ? Colors.white : AppColors.primary,
                        fontWeight: FontWeight.w900,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(lvl['name']!, style: const TextStyle(fontFamily: 'Plus Jakarta Sans', fontWeight: FontWeight.bold, fontSize: 18)),
                      const Text('Contenu adapté à votre maîtrise', style: TextStyle(fontFamily: 'Be Vietnam Pro', color: AppColors.onSurfaceVariant, fontSize: 14)),
                    ],
                  ),
                ),
                if (isSelected) const Icon(Icons.check_circle, color: AppColors.primary, size: 28),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildGoalsList() {
    return Column(
      children: goals.map((goal) {
        final isSelected = selectedGoal == goal['title'];
        return GestureDetector(
          onTap: () => setState(() => selectedGoal = goal['title']!),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primaryContainer.withValues(alpha: 0.4) : Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isSelected ? AppColors.primary : AppColors.outlineVariant.withValues(alpha: 0.3),
                width: 2,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: isSelected ? AppColors.primary : AppColors.surfaceContainerHighest, shape: BoxShape.circle),
                  child: Icon(goal['icon'], color: isSelected ? Colors.white : AppColors.primary),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(goal['title']!, style: const TextStyle(fontFamily: 'Plus Jakarta Sans', fontWeight: FontWeight.bold, fontSize: 18)),
                      Text(goal['desc']!, style: const TextStyle(fontFamily: 'Be Vietnam Pro', color: AppColors.onSurfaceVariant, fontSize: 14)),
                    ],
                  ),
                ),
                if (isSelected) const Icon(Icons.check_circle, color: AppColors.primary, size: 28),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildBottomAction() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter, end: Alignment.bottomCenter,
            colors: [Colors.white.withValues(alpha: 0), Colors.white],
          ),
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: GestureDetector(
              onTap: _handleNext,
              child: Container(
                height: 64,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, AppColors.primaryContainer],
                    begin: Alignment.centerLeft, end: Alignment.centerRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(color: AppColors.primary.withValues(alpha: 0.35), blurRadius: 25, offset: const Offset(0, 12))
                  ],
                ),
                child: Center(
                  child: Text(
                    _currentPage < 1 ? 'CONTINUER' : 'FINALISER',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBackgroundOrb(Color color, double size) {
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 80, sigmaY: 80), child: Container(color: Colors.transparent)),
    );
  }
}
