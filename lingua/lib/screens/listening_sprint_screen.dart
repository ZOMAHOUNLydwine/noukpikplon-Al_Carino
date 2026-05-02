import 'package:flutter/material.dart';
import '../core/theme.dart';
import 'dart:ui';
import '../services/learning_service.dart';
import '../services/auth_service.dart';
import 'package:audioplayers/audioplayers.dart';

class ListeningSprintScreen extends StatefulWidget {
  const ListeningSprintScreen({Key? key}) : super(key: key);

  @override
  State<ListeningSprintScreen> createState() => _ListeningSprintScreenState();
}

class _ListeningSprintScreenState extends State<ListeningSprintScreen> {
  int? selectedIndex;
  List<dynamic> exercises = [];
  int currentIndex = 0;
  bool isLoading = true;
  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _loadExercises();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _loadExercises() async {
    try {
      // 1. Récupérer le profil pour connaître le niveau
      final user = await AuthService.getUserProfile();
      final difficulty = user['current_level']?['code'] ?? 'a1';

      // 2. Charger les exercices filtrés
      final data = await LearningService.getListeningExercises(difficulty: difficulty);
      
      setState(() {
        exercises = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur : $e')),
        );
      }
    }
  }

  void _nextExercise() {
    if (currentIndex < exercises.length - 1) {
      setState(() {
        currentIndex++;
        selectedIndex = null;
      });
    } else {
      Navigator.pop(context);
    }
  }

  Future<void> _playAudio() async {
    final current = exercises[currentIndex];
    if (current['audio_url'] != null) {
      await _audioPlayer.play(UrlSource(current['audio_url']));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (exercises.isEmpty) {
      return Scaffold(
        backgroundColor: AppColors.surface,
        appBar: AppBar(title: const Text('Sprint d\'Écoute')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.info_outline, size: 64, color: AppColors.onSurfaceVariant),
              const SizedBox(height: 16),
              const Text('Aucun exercice disponible pour votre niveau.', style: TextStyle(fontFamily: 'Be Vietnam Pro', fontSize: 16)),
              const SizedBox(height: 24),
              ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('RETOUR')),
            ],
          ),
        ),
      );
    }

    final current = exercises[currentIndex];
    final List<String> currentOptions = List<String>.from(current['options'] ?? []);

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Stack(
        children: [
          // Decorative asset
          Positioned(
            bottom: -64,
            left: -64,
            child: Opacity(
              opacity: 0.1,
              child: Transform.rotate(
                angle: 0.2,
                child: SizedBox(
                   width: 256,
                   height: 256,
                   child: Image.network('https://lh3.googleusercontent.com/aida-public/AB6AXuAnz40_KUUcuGardccFuEaHm-WxBTAlJHbRFegfJEiEZCXNWY6ssygfgpaNbx4sR7P18-jM2fIL-Dz-CS8pe3t562mrb8rw_PFQV1ItY1b-8KD9fjoCnvh7HvDeXGsZ3sWyw3r2G7J2oappF90xeNYMaTbJP-czzPub-ASZQL2k76jaHVC4_agyqFMF1g9v3kysGZ4hRQGEZIuNYfKt1IITdAlRgPkGtb46tcmE59l7I2eclUJTmqlp7gxPfR7whk44nSwtkIdtpW00', fit: BoxFit.cover),
                ),
              ),
            ),
          ),
          
          // Main content
          SafeArea(
            child: Column(
              children: [
                _buildHeader(context),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                    child: Column(
                      children: [
                        const Text(
                          'Sprint d\'Écoute',
                          style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 36, fontWeight: FontWeight.w800, color: AppColors.onSurface, letterSpacing: -0.5),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                           '"Qu\'ont-ils dit exactement ?"',
                           style: TextStyle(fontFamily: 'Be Vietnam Pro', fontSize: 18, fontWeight: FontWeight.w500, fontStyle: FontStyle.italic, color: AppColors.onSurfaceVariant),
                        ),
                        const SizedBox(height: 40),
                        _buildAudioCenterpiece(),
                        const SizedBox(height: 48),
                        _buildOptionsList(currentOptions),
                        const SizedBox(height: 120),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Bottom Bar
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: Container(
                  padding: EdgeInsets.only(left: 24, right: 24, top: 24, bottom: 24 + MediaQuery.of(context).padding.bottom),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceBright.withValues(alpha: 0.9),
                    border: Border(top: BorderSide(color: AppColors.outlineVariant.withValues(alpha: 0.1))),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 64,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(colors: [AppColors.primary, AppColors.primaryContainer]),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.2), blurRadius: 32, offset: const Offset(0, 12))],
                          ),
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            ),
                            onPressed: selectedIndex != null ? _checkAnswer : null,
                            child: const Text('VÉRIFIER LA RÉPONSE', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.onPrimaryContainer, letterSpacing: 1.5)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: IconButton(
                           icon: const Icon(Icons.flag_outlined, color: AppColors.onSurface),
                           onPressed: () {},
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: AppColors.surfaceContainerLow,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: AppColors.onSurface),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Container(
              height: 12,
              decoration: BoxDecoration(color: AppColors.surfaceContainer, borderRadius: BorderRadius.circular(6)),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: 0.65,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [AppColors.secondary, AppColors.secondaryFixedDim]),
                    borderRadius: BorderRadius.circular(6),
                    boxShadow: [BoxShadow(color: AppColors.secondary.withValues(alpha: 0.3), blurRadius: 12)],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 24),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(color: AppColors.tertiaryContainer, borderRadius: BorderRadius.circular(20)),
            child: const Row(
              children: [
                Icon(Icons.bolt, color: AppColors.onTertiaryContainer, size: 16),
                SizedBox(width: 4),
                Text('12 XP', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.onTertiaryContainer)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAudioCenterpiece() {
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        Positioned(
          top: -48,
          left: -48,
          child: Container(
            width: 256,
            height: 256,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: AppColors.primaryContainer.withValues(alpha: 0.2), blurRadius: 80)],
            ),
          ),
        ),
        Positioned(
          bottom: -32,
          right: -32,
          child: Container(
            width: 192,
            height: 192,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: AppColors.secondaryContainer.withValues(alpha: 0.3), blurRadius: 60)],
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withValues(alpha: 0.5)),
            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 64, offset: Offset(0, 32))],
          ),
          child: Column(
            children: [
              SizedBox(
                height: 96,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _buildWaveBar(0.4),
                    _buildWaveBar(0.6),
                    _buildWaveBar(0.85),
                    _buildWaveBar(0.55),
                    _buildWaveBar(0.95),
                    _buildWaveBar(0.45),
                    _buildWaveBar(0.75),
                    _buildWaveBar(0.65),
                    _buildWaveBar(0.35),
                  ],
                ),
              ),
              const SizedBox(height: 40),
               GestureDetector(
                 onTap: _playAudio,
                 child: Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [AppColors.primary, AppColors.primaryDim]),
                      shape: BoxShape.circle,
                      boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.3), blurRadius: 24, offset: const Offset(0, 12))],
                    ),
                    child: const Icon(Icons.play_arrow, color: Colors.white, size: 48),
                 ),
               ),
              const SizedBox(height: 24),
              const Text('APPUYER POUR RÉÉCOUTER', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.secondary, letterSpacing: 1.5)),
            ],
          ),
        )
      ],
    );
  }

  Widget _buildWaveBar(double factor) {
    return Container(
      width: 8,
      height: 96 * factor,
      margin: const EdgeInsets.symmetric(horizontal: 3),
      decoration: BoxDecoration(
        color: AppColors.secondary.withValues(alpha: factor * 0.5 + 0.5),
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }

  Widget _buildOptionsList(List<String> options) {
    return Column(
      children: List.generate(options.length, (index) {
        bool isSelected = selectedIndex == index;
        String letter = String.fromCharCode(65 + index);
        return GestureDetector(
          onTap: () {
            setState(() {
              selectedIndex = index;
            });
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.secondaryContainer : AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(16),
              border: isSelected ? Border.all(color: AppColors.secondary.withValues(alpha: 0.2), width: 4) : null,
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.secondary : AppColors.surfaceContainerHighest,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    letter,
                    style: TextStyle(
                       fontFamily: 'Plus Jakarta Sans',
                       fontWeight: FontWeight.bold,
                       color: isSelected ? Colors.white : AppColors.onSurface,
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Text(
                    options[index],
                    style: TextStyle(
                      fontFamily: 'Be Vietnam Pro',
                      fontSize: 18,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                      color: isSelected ? AppColors.onSecondaryContainer : AppColors.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  void _checkAnswer() {
    final current = exercises[currentIndex];
    final List<String> currentOptions = List<String>.from(current['options'] ?? []);
    final selectedAnswer = currentOptions[selectedIndex!];
    final isCorrect = selectedAnswer == current['transcript'];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isDismissible: false,
      enableDrag: false,
      builder: (context) => Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: isCorrect ? const Color(0xFFD7FFB8) : const Color(0xFFFFDFE0),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(
                  isCorrect ? Icons.check_circle : Icons.error,
                  color: isCorrect ? const Color(0xFF58CC02) : const Color(0xFFFF4B4B),
                  size: 40,
                ),
                const SizedBox(width: 16),
                Text(
                  isCorrect ? 'Excellent !' : 'Oups...',
                  style: TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: isCorrect ? const Color(0xFF2E7300) : const Color(0xFFEA2B2B),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (!isCorrect)
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'La bonne réponse était :\n${current['transcript']}',
                  style: const TextStyle(fontFamily: 'Be Vietnam Pro', fontSize: 16, color: Color(0xFFEA2B2B)),
                ),
              ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  _nextExercise();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: isCorrect ? const Color(0xFF58CC02) : const Color(0xFFFF4B4B),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('CONTINUER', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
