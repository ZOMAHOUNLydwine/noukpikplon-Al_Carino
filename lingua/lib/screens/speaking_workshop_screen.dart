import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:record/record.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';
import '../core/theme.dart';
import '../services/learning_service.dart';
import '../services/auth_service.dart';

class SpeakingWorkshopScreen extends StatefulWidget {
  const SpeakingWorkshopScreen({Key? key}) : super(key: key);

  @override
  State<SpeakingWorkshopScreen> createState() => _SpeakingWorkshopScreenState();
}

class _SpeakingWorkshopScreenState extends State<SpeakingWorkshopScreen> {
  bool _isRecording = false;
  List<dynamic> exercises = [];
  int currentIndex = 0;
  bool isLoading = true;

  final _audioRecorder = AudioRecorder();
  final _audioPlayer = AudioPlayer();
  String? _recordedPath;
  bool _isPlaying = false;
  bool _isAnalyzing = false;
  Map<String, dynamic>? _analysisResults;

  @override
  void initState() {
    super.initState();
    _loadExercises();
  }

  @override
  void dispose() {
    _audioRecorder.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _loadExercises() async {
    try {
      final user = await AuthService.getUserProfile();
      final difficulty = user['current_level']?['code'] ?? 'a1';
      final data = await LearningService.getSpeakingExercises(difficulty: difficulty);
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

  Future<void> _startRecording() async {
    try {
      if (await _audioRecorder.hasPermission()) {
        final tempDir = await getTemporaryDirectory();
        final path = '${tempDir.path}/speak_temp.wav';
        
        final file = File(path);
        if (await file.exists()) {
          await file.delete();
        }
        
        await _audioRecorder.start(
          const RecordConfig(encoder: AudioEncoder.wav, sampleRate: 16000),
          path: path,
        );
        setState(() {
          _isRecording = true;
          _recordedPath = path;
          _analysisResults = null;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur permission micro : $e')),
      );
    }
  }

  Future<void> _stopRecording(int exerciseId) async {
    try {
      final path = await _audioRecorder.stop();
      setState(() {
        _isRecording = false;
        _isAnalyzing = true;
      });
      
      if (path != null) {
        final result = await LearningService.verifySpeakingPractice(exerciseId, path);
        setState(() {
          _analysisResults = result;
          _isAnalyzing = false;
        });
      }
    } catch (e) {
      setState(() => _isAnalyzing = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur d\'analyse : $e')),
        );
      }
    }
  }

  Future<void> _playRecording() async {
    if (_isPlaying) {
      await _audioPlayer.stop();
      setState(() => _isPlaying = false);
      return;
    }

    final playPath = _recordedPath ?? _analysisResults?['audio_url'];
    if (playPath != null) {
      setState(() => _isPlaying = true);
      
      _audioPlayer.onPlayerComplete.listen((event) {
        if (mounted) {
          setState(() => _isPlaying = false);
        }
      });

      if (playPath.startsWith('http')) {
        await _audioPlayer.play(UrlSource(playPath));
      } else {
        await _audioPlayer.play(DeviceFileSource(playPath));
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Aucun audio disponible à réécouter. Enregistrez-vous d\'abord.')),
      );
    }
  }

  void _nextExercise() {
    if (currentIndex < exercises.length - 1) {
      setState(() {
        currentIndex++;
        _isRecording = false;
        _recordedPath = null;
        _analysisResults = null;
      });
    } else {
      Navigator.pop(context);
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
        appBar: AppBar(title: const Text('Atelier d\'Expression')),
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

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Stack(
        children: [
          // Main content
          SafeArea(
            child: Column(
              children: [
                _buildHeader(context),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildProgressBar(),
                        const SizedBox(height: 48),
                        _buildTaskCard(current),
                        const SizedBox(height: 48),
                        _buildFeedbackGrid(),
                        const SizedBox(height: 48),
                        _buildRealtimeFeedback(current),
                        const SizedBox(height: 120), // Bottom padding for fixed bar
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Fixed Bottom Footer Action Shell
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                child: Container(
                  padding: EdgeInsets.only(left: 24, right: 24, top: 16, bottom: 16 + MediaQuery.of(context).padding.bottom),
                  decoration: BoxDecoration(
                    color: AppColors.background.withValues(alpha: 0.9),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: const BoxDecoration(
                          color: AppColors.surfaceContainerHigh,
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          icon: Icon(
                            _isPlaying ? Icons.stop : Icons.replay,
                            color: _isPlaying ? AppColors.error : AppColors.onSurfaceVariant,
                            size: 32,
                          ),
                          onPressed: _playRecording,
                        ),
                      ),
                      const SizedBox(width: 24),
                      Expanded(
                        child: GestureDetector(
                          onLongPressStart: (_) {
                            _startRecording();
                          },
                          onLongPressEnd: (_) {
                            _stopRecording(current['id']);
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            height: 80,
                            decoration: BoxDecoration(
                              gradient: _isRecording 
                                ? const LinearGradient(colors: [AppColors.error, AppColors.errorContainer])
                                : const LinearGradient(colors: [AppColors.primary, AppColors.primaryContainer]),
                              borderRadius: BorderRadius.circular(40),
                              boxShadow: [
                                BoxShadow(
                                  color: (_isRecording ? AppColors.error : AppColors.primary).withValues(alpha: 0.3), 
                                  blurRadius: _isRecording ? 48 : 32, 
                                  offset: const Offset(0, 8)
                                )
                              ],
                            ),
                            child: Center(
                              child: Icon(
                                _isRecording ? Icons.stop : Icons.mic, 
                                color: Colors.white, 
                                size: 36
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 24),
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: AppColors.secondary,
                          shape: BoxShape.circle,
                          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 12, offset: const Offset(0, 4))],
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.arrow_forward, color: Colors.white, size: 32),
                          onPressed: _nextExercise,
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
                  color: AppColors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.favorite, color: AppColors.errorContainer, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      '${currentIndex + 1}/${exercises.length}',
                      style: const TextStyle(fontFamily: 'Plus Jakarta Sans', fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.onSurface),
                    ),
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

  Widget _buildProgressBar() {
    double progress = exercises.isNotEmpty ? (currentIndex + 1) / exercises.length : 0.0;
    return Container(
      height: 16,
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: progress,
        child: Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [AppColors.primary, AppColors.primaryContainer]),
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }

  Widget _buildTaskCard(dynamic exercise) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.only(left: 32, right: 32, top: 48, bottom: 32),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.1)),
            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 32, offset: Offset(0, 8))],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('PRONONCEZ CETTE PHRASE :', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 2, color: AppColors.onSurfaceVariant)),
              const SizedBox(height: 8),
              Text(exercise['text_to_speak'] ?? '', style: const TextStyle(fontFamily: 'Plus Jakarta Sans', fontWeight: FontWeight.w900, fontSize: 32, height: 1.2, color: AppColors.onSurface)),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.secondaryContainer.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.volume_up, color: AppColors.secondary, size: 20),
                    SizedBox(width: 8),
                    Text('Écouter l\'IA', style: TextStyle(fontFamily: 'Be Vietnam Pro', fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.secondary)),
                  ],
                ),
              ),
            ],
          ),
        ),
        Positioned(
          top: -24,
          left: -8,
          child: Transform.rotate(
            angle: -0.2,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.secondaryContainer,
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 16)],
              ),
              child: const Icon(Icons.record_voice_over, color: AppColors.onSecondaryContainer, size: 32),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFeedbackGrid() {
    if (_isAnalyzing) {
      return Container(
        height: 150,
        alignment: Alignment.center,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.2)),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: AppColors.primary),
            SizedBox(height: 16),
            Text(
              'Analyse de votre prononciation par Lingua AI...',
              style: TextStyle(fontFamily: 'Be Vietnam Pro', fontSize: 14, color: AppColors.onSurfaceVariant),
            ),
          ],
        ),
      );
    }

    if (_analysisResults == null) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.2)),
        ),
        child: const Column(
          children: [
            Icon(Icons.mic_none, size: 48, color: AppColors.primary),
            SizedBox(height: 12),
            Text(
              'Prêt à vous écouter !',
              style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.onSurface),
            ),
            SizedBox(height: 8),
            Text(
              'Maintenez le bouton micro enfoncé, prononcez la phrase puis relâchez pour voir votre score.',
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: 'Be Vietnam Pro', fontSize: 13, color: AppColors.onSurfaceVariant),
            ),
          ],
        ),
      );
    }

    final score = _analysisResults!['score'] ?? 0;
    final tip = _analysisResults!['tip'] ?? '';
    final words = _analysisResults!['words'] as List<dynamic>? ?? [];
    final incorrectWords = words.where((w) => w['status'] == 'incorrect').map((w) => w['word']).toList();

    return Column(
      children: [
        _buildWaveformCard(),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(16),
                  border: const Border(bottom: BorderSide(color: AppColors.surfaceContainerHigh, width: 4)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.check_circle, color: AppColors.primary, size: 24),
                        SizedBox(width: 12),
                        Text('Précision', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontWeight: FontWeight.bold, fontSize: 16)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text('$score%', style: const TextStyle(fontFamily: 'Plus Jakarta Sans', fontWeight: FontWeight.w900, fontSize: 36, color: AppColors.primary)),
                    const SizedBox(height: 8),
                    Text(tip, style: const TextStyle(fontFamily: 'Be Vietnam Pro', fontSize: 12, color: AppColors.onSurfaceVariant)),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.tertiaryContainer.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(16),
                  border: Border(bottom: BorderSide(color: AppColors.tertiaryContainer.withValues(alpha: 0.3), width: 4)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.error, color: AppColors.tertiary, size: 24),
                        SizedBox(width: 12),
                        Text('À travailler', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontWeight: FontWeight.bold, fontSize: 16)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (incorrectWords.isEmpty)
                      const Text('Aucun mot incorrect ! Excellent !', style: TextStyle(fontFamily: 'Be Vietnam Pro', fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.primary))
                    else ...[
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: incorrectWords.take(3).map<Widget>((word) => _buildChip('"$word"')).toList(),
                      ),
                      const SizedBox(height: 12),
                      const Text("Essayez d'insister sur ces mots pour augmenter votre score.", style: TextStyle(fontFamily: 'Be Vietnam Pro', fontSize: 11, color: AppColors.onSurfaceVariant)),
                    ]
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildWaveformCard() {
    return Container(
      height: 120,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: const Border(bottom: BorderSide(color: AppColors.surfaceContainerHighest, width: 4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Row(
                children: [
                  Container(width: 8, height: 8, decoration: const BoxDecoration(color: AppColors.errorContainer, shape: BoxShape.circle)),
                  const SizedBox(width: 4),
                  const Text('ENREGISTREMENT ANALYSÉ', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontWeight: FontWeight.bold, fontSize: 10, color: AppColors.onSurface)),
                ],
              ),
            ],
          ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _buildWaveformBar(0.6), _buildWaveformBar(0.5), _buildWaveformBar(0.8), _buildWaveformBar(1.0),
                _buildWaveformBar(0.6), _buildWaveformBar(0.75), _buildWaveformBar(0.3), _buildWaveformBar(0.5),
                _buildWaveformBar(0.8), _buildWaveformBar(1.0), _buildWaveformBar(0.6), _buildWaveformBar(0.75),
                _buildWaveformBar(0.3), _buildWaveformBar(0.8), _buildWaveformBar(0.5), _buildWaveformBar(0.75),
                _buildWaveformBar(0.6), _buildWaveformBar(0.5), _buildWaveformBar(0.8), _buildWaveformBar(1.0),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWaveformBar(double factor) {
    return Container(
      width: 4,
      margin: const EdgeInsets.symmetric(horizontal: 1.5),
      child: FractionallySizedBox(
        heightFactor: factor,
        alignment: Alignment.bottomCenter,
        child: Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [AppColors.primary, AppColors.primaryContainer], begin: Alignment.topCenter, end: Alignment.bottomCenter),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ),
    );
  }

  Widget _buildChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.tertiary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(text, style: const TextStyle(fontFamily: 'Be Vietnam Pro', fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.tertiary)),
    );
  }

  Widget _buildRealtimeFeedback(dynamic exercise) {
    if (_analysisResults == null) {
      final words = (exercise['text_to_speak'] ?? '').split(' ');
      return Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.1)),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 16)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('VOTRE PHRASE', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 2, color: AppColors.onSurfaceVariant)),
            const SizedBox(height: 24),
            Wrap(
              spacing: 8,
              runSpacing: 12,
              children: words.map((word) => _buildFeedbackWord(word, AppColors.onSurfaceVariant)).toList(),
            ),
          ],
        ),
      );
    }

    final words = _analysisResults!['words'] as List<dynamic>? ?? [];
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.1)),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 16)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('ANALYSE DE PRONONCIATION', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 2, color: AppColors.onSurfaceVariant)),
          const SizedBox(height: 24),
          Wrap(
            spacing: 8,
            runSpacing: 12,
            children: words.map<Widget>((w) {
              final String word = w['word'] ?? '';
              final String status = w['status'] ?? 'incorrect';
              final isCorrect = status == 'correct';
              return _buildFeedbackWord(
                word,
                isCorrect ? AppColors.primary : AppColors.error,
                !isCorrect
              );
            }).toList(),
          ),
          if (_analysisResults!['transcription'] != null && (_analysisResults!['transcription'] as String).isNotEmpty) ...[
            const SizedBox(height: 24),
            const Divider(color: AppColors.outlineVariant, thickness: 0.5),
            const SizedBox(height: 12),
            const Text('VOUS AVEZ DIT :', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontWeight: FontWeight.bold, fontSize: 10, letterSpacing: 1.5, color: AppColors.onSurfaceVariant)),
            const SizedBox(height: 8),
            Text(
              '"${_analysisResults!['transcription']}"',
              style: const TextStyle(fontFamily: 'Be Vietnam Pro', fontStyle: FontStyle.italic, fontSize: 15, color: AppColors.onSurface),
            ),
          ]
        ],
      ),
    );
  }

  Widget _buildFeedbackWord(String word, Color color, [bool underline = false]) {
    return Text(
      word,
      style: TextStyle(
        fontFamily: 'Plus Jakarta Sans',
        fontWeight: FontWeight.bold,
        fontSize: 24,
        color: color,
        decoration: underline ? TextDecoration.underline : TextDecoration.none,
        decorationColor: color,
        decorationThickness: 4,
      ),
    );
  }
}
