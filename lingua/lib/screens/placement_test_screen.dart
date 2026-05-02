import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../services/learning_service.dart';
import '../core/theme.dart';
import 'home_screen.dart';
import '../widgets/exercise_content.dart';

class PlacementTestScreen extends StatefulWidget {
  final int languageId;
  const PlacementTestScreen({super.key, required this.languageId});

  @override
  State<PlacementTestScreen> createState() => _PlacementTestScreenState();
}

class _PlacementTestScreenState extends State<PlacementTestScreen> {
  bool isLoading = true;
  dynamic test;
  List<dynamic> exercises = [];
  int currentExerciseIndex = 0;
  int correctAnswers = 0;
  bool isFinished = false;
  dynamic resultLevel;
  
  int? _selectedIndex;
  final TextEditingController _translationController = TextEditingController();
  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _loadTest();
  }
  
  @override
  void dispose() {
    _translationController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _loadTest() async {
    try {
      final data = await LearningService.getPlacementTest(widget.languageId);
      setState(() {
        test = data;
        exercises = data['exercises'] ?? [];
        isLoading = false;
      });
    } catch (e) {
      print('Error loading placement test: $e');
      setState(() {
        isLoading = false;
        exercises = []; // Force show the empty/error state
      });
    }
  }

  void _handleContinue() {
    final exercise = exercises[currentExerciseIndex];
    bool isCorrect = false;
    
    if (exercise['type'] == 'IMAGE_SELECT') {
      if (_selectedIndex == null) return;
      final selectedText = exercise['options'][_selectedIndex!]['text'].toString().toLowerCase().trim();
      final correctText = exercise['correct_answer'].toString().toLowerCase().trim();
      isCorrect = selectedText == correctText;
    } else if (exercise['type'] == 'TRANSLATE' || exercise['type'] == 'LISTEN') {
      final input = _translationController.text.toLowerCase().trim();
      final target = exercise['correct_answer'].toString().toLowerCase().trim();
      isCorrect = input == target;
    } else {
      // For other types, assume correct for now or handle specifically
      isCorrect = true;
    }

    if (isCorrect) correctAnswers++;
    
    if (currentExerciseIndex < exercises.length - 1) {
      setState(() {
        currentExerciseIndex++;
        _selectedIndex = null;
        _translationController.clear();
      });
    } else {
      _finishTest();
    }
  }

  Future<void> _finishTest() async {
    setState(() => isLoading = true);
    try {
      double scorePercent = (correctAnswers / exercises.length) * 100;
      final result = await LearningService.submitPlacementTest(test['id'], scorePercent);
      
      final levels = await LearningService.getLevels();
      final level = levels.firstWhere((l) => l['id'] == result['new_level_id'], orElse: () => null);

      setState(() {
        isFinished = true;
        resultLevel = level;
        isLoading = false;
      });
    } catch (e) {
      print('Error submitting test: $e');
      if (mounted) Navigator.pushNamedAndRemoveUntil(context, '/onboarding_profile', (r) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (isFinished) return _buildResultScreen();
    if (exercises.isEmpty) {
      return Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.info_outline, size: 64, color: Colors.orange),
                const SizedBox(height: 24),
                const Text(
                  'Test non disponible', 
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Nous n\'avons pas pu charger le test de placement. Vous pouvez commencer en tant que débutant ou réessayer plus tard.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.onSurfaceVariant),
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: () => Navigator.pushNamedAndRemoveUntil(context, '/onboarding_profile', (r) => false),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 56),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Text('COMMENCER COMME DÉBUTANT'),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('RETOUR'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final exercise = exercises[currentExerciseIndex];
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    Text(
                      "QUESTION ${currentExerciseIndex + 1} SUR ${exercises.length}".toUpperCase(),
                      style: const TextStyle(
                        color: AppColors.onSurfaceVariant,
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      exercise['question'] ?? 'Traduisez cette phrase',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 32),
                    ExerciseContent(
                      exercise: exercise,
                      selectedIndex: _selectedIndex,
                      onOptionSelected: (index) => setState(() => _selectedIndex = index == -1 ? null : index),
                      translationController: _translationController,
                      audioPlayer: _audioPlayer,
                    ),
                  ],
                ),
              ),
            ),
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: LinearProgressIndicator(
        value: (currentExerciseIndex + 1) / exercises.length,
        backgroundColor: AppColors.surfaceVariant,
        valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
        minHeight: 12,
        borderRadius: BorderRadius.circular(6),
      ),
    );
  }

  Widget _buildFooter() {
    bool canContinue = _selectedIndex != null || _translationController.text.isNotEmpty;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.outlineVariant.withOpacity(0.1))),
      ),
      child: SizedBox(
        width: double.infinity,
        height: 56,
        child: ElevatedButton(
          onPressed: canContinue ? _handleContinue : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 0,
          ),
          child: const Text('CONTINUER', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        ),
      ),
    );
  }

  Widget _buildResultScreen() {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.celebration, size: 80, color: AppColors.primary),
              const SizedBox(height: 24),
              const Text('Test terminé !', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Text(
                'Votre niveau est : ${resultLevel?['name'] ?? 'Inconnu'} (${resultLevel?['code'] ?? '??'})',
                style: const TextStyle(fontSize: 20, color: AppColors.primary, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 48),
              ElevatedButton(
                onPressed: () => Navigator.pushNamedAndRemoveUntil(context, '/onboarding_profile', (r) => false),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 60),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('COMMENCER L\'APPRENTISSAGE'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
