import 'package:flutter/material.dart';
import '../core/theme.dart';
import 'dart:ui';
import 'dart:math';
import 'package:audioplayers/audioplayers.dart';
import '../services/learning_service.dart';
import '../services/auth_service.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class VocabularyFlashcardsScreen extends StatefulWidget {
  const VocabularyFlashcardsScreen({Key? key}) : super(key: key);

  @override
  State<VocabularyFlashcardsScreen> createState() => _VocabularyFlashcardsScreenState();
}

class _LessonStats {
  final int hearts;
  final int streak;
  _LessonStats({required this.hearts, required this.streak});
}

class _VocabularyFlashcardsScreenState extends State<VocabularyFlashcardsScreen> {
  bool _isFlipped = false;
  List<dynamic> _flashcards = [];
  int _currentIndex = 0;
  bool _isLoading = true;
  int _hearts = 5;
  int _streak = 0;
  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final userResponse = await http.get(
        Uri.parse('https://delia-widowly-architecturally.ngrok-free.dev/api/v1/users/me'),
        headers: {
          'Authorization': 'Bearer ${AuthService.token}',
          'Content-Type': 'application/json',
        },
      );
      if (userResponse.statusCode == 200) {
        final userData = json.decode(utf8.decode(userResponse.bodyBytes));
        if (mounted) {
          setState(() {
            _hearts = userData['hearts'] ?? 5;
            _streak = userData['streak'] ?? 0;
          });
        }
      }

      final flashcards = await LearningService.getFlashcards();
      if (mounted) {
        setState(() {
          _flashcards = flashcards;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading flashcards: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _toggleFlip() {
    setState(() {
      _isFlipped = !_isFlipped;
    });
  }

  void _nextCard() {
    if (_currentIndex < _flashcards.length - 1) {
      setState(() {
        _currentIndex++;
        _isFlipped = false;
      });
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_flashcards.isEmpty) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.style_outlined, size: 64, color: AppColors.onSurfaceVariant),
              const SizedBox(height: 16),
              const Text('Aucune flashcard disponible', 
                style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: _loadData,
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
                    child: const Text('Actualiser'),
                  ),
                  const SizedBox(width: 16),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Retour'),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                _buildHeader(context),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                    child: Column(
                      children: [
                        _buildProgressSection(),
                        const SizedBox(height: 32),
                        Expanded(child: _buildFlashcardArena()),
                        const SizedBox(height: 32),
                        _buildActionButtons(),
                        const SizedBox(height: 60),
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
                icon: const Icon(Icons.arrow_back, color: AppColors.onSurface),
                onPressed: () => Navigator.pop(context),
              ),
              const SizedBox(width: 8),
              const Text('Pratique', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.onSurface)),
            ],
          ),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.favorite, color: AppColors.error, size: 20),
                    const SizedBox(width: 8),
                    Text('$_hearts', style: const TextStyle(fontFamily: 'Plus Jakarta Sans', fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.onSurface)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProgressSection() {
    double progress = (_currentIndex + 1) / _flashcards.length;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('PROGRESSION', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontWeight: FontWeight.bold, fontSize: 10, letterSpacing: 1.5, color: AppColors.onSurfaceVariant.withValues(alpha: 0.6))),
              const SizedBox(height: 8),
              Container(
                height: 8,
                decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: progress,
                  child: Container(decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(4))),
                ),
              )
            ],
          ),
        ),
        const SizedBox(width: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.tertiaryContainer.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.bolt, color: AppColors.tertiaryFixed, size: 18),
              const SizedBox(width: 4),
              Text('$_streak de Série', style: const TextStyle(fontFamily: 'Plus Jakarta Sans', fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.onTertiaryContainer)),
            ],
          ),
        )
      ],
    );
  }

  Widget _buildProgressBar(bool isFilled) {
    return Container(
      height: 8,
      margin: const EdgeInsets.only(right: 4),
      decoration: BoxDecoration(
        color: isFilled ? AppColors.primary : AppColors.primary.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }

  Widget _buildFlashcardArena() {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Shadow depth card
        Positioned(
          top: 16,
          bottom: -16,
          left: 16,
          right: 16,
          child: Transform.rotate(
            angle: -0.05,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.surfaceContainer,
                borderRadius: BorderRadius.circular(24),
              ),
            ),
          ),
        ),
        // Main card with flip animation
        GestureDetector(
          onTap: _toggleFlip,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (Widget child, Animation<double> animation) {
              final rotateAnim = Tween(begin: pi, end: 0.0).animate(animation);
              return AnimatedBuilder(
                animation: rotateAnim,
                child: child,
                builder: (context, widget) {
                  // If rotation is past 90 degrees, it flips the content
                  final isUnder = (ValueKey(_isFlipped) != widget!.key);
                  var tilt = ((animation.value - 0.5).abs() - 0.5) * 0.003;
                  tilt *= isUnder ? -1.0 : 1.0;
                  final value = isUnder ? min(rotateAnim.value, pi / 2) : rotateAnim.value;
                  return Transform(
                    transform: Matrix4.rotationY(value)..setEntry(3, 0, tilt),
                    alignment: Alignment.center,
                    child: widget,
                  );
                },
              );
            },
            child: _isFlipped ? _buildBack() : _buildFront(),
          ),
        ),
      ],
    );
  }

  Widget _buildFront() {
    final flashcard = _flashcards[_currentIndex];
    return Container(
      key: const ValueKey(false),
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.1)),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 64, offset: Offset(0, 32))],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.secondaryContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Text('VOCABULAIRE', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1, color: AppColors.onSecondaryContainer)),
                ),
              ],
            ),
          ),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(flashcard['word'], style: const TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 42, fontWeight: FontWeight.w800, color: AppColors.onSurface, letterSpacing: -1)),
                const SizedBox(height: 8),
                Text(flashcard['phonetic'] ?? '', style: TextStyle(fontFamily: 'Be Vietnam Pro', fontSize: 18, fontStyle: FontStyle.italic, color: AppColors.onSurfaceVariant.withValues(alpha: 0.6))),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(32),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('APPUYER POUR RÉVÉLER', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 2, color: AppColors.primary)),
                SizedBox(width: 8),
                Icon(Icons.touch_app, color: AppColors.primary, size: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBack() {
    final flashcard = _flashcards[_currentIndex];
    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.rotationY(pi),
      child: Container(
        key: const ValueKey(true),
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.1)),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 64, offset: Offset(0, 32))],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Column(
            children: [
              if (flashcard['image_url'] != null && flashcard['image_url'].toString().isNotEmpty)
                SizedBox(
                  height: 200,
                  width: double.infinity,
                  child: Image.network(flashcard['image_url'], fit: BoxFit.cover),
                )
              else
                const SizedBox(height: 100),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(flashcard['translation'], textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 32, fontWeight: FontWeight.w900, color: AppColors.primary, letterSpacing: -1)),
                    const SizedBox(height: 8),
                    const Text('Traduction', style: TextStyle(fontFamily: 'Be Vietnam Pro', fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.onSurfaceVariant)),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.all(32),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('APPUYER POUR CACHER', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 2, color: AppColors.primary)),
                    const SizedBox(width: 8),
                    const Icon(Icons.touch_app, color: AppColors.primary, size: 16),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: _nextCard,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  Container(
                    width: 48, height: 48,
                    decoration: BoxDecoration(color: AppColors.tertiaryContainer.withValues(alpha: 0.2), shape: BoxShape.circle),
                    child: const Icon(Icons.refresh, color: AppColors.tertiary),
                  ),
                  const SizedBox(height: 8),
                  const Text('À revoir', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.onSurface)),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: GestureDetector(
            onTap: _nextCard,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [AppColors.primary, AppColors.primaryContainer], begin: Alignment.topLeft, end: Alignment.bottomRight),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.2), blurRadius: 32, offset: const Offset(0, 16))],
              ),
              child: Column(
                children: [
                  Container(
                    width: 48, height: 48,
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), shape: BoxShape.circle),
                    child: const Icon(Icons.check_circle, color: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  const Text('Compris !', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontWeight: FontWeight.bold, fontSize: 14, color: Colors.white)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
