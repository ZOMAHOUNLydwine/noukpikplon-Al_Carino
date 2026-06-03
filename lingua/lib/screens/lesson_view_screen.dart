import 'dart:io';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import '../core/theme.dart';
import '../services/learning_service.dart';
import '../services/auth_service.dart';
import 'dart:ui';
import '../widgets/exercise_content.dart';

class LessonViewScreen extends StatefulWidget {
  const LessonViewScreen({Key? key}) : super(key: key);

  @override
  State<LessonViewScreen> createState() => _LessonViewScreenState();
}

class _LessonViewScreenState extends State<LessonViewScreen> {
  int? lessonId;
  List<dynamic> _exercises = [];
  int _currentIndex = 0;
  int? _selectedIndex;
  bool _isChecked = false;
  bool _isCorrect = false;
  int _hearts = 5;
  DateTime? _lastHeartUpdate;
  String _timeUntilNextHeart = '';
  Timer? _timer;
  bool _isLoading = true;
  bool _isRecording = false;
  final TextEditingController _translationController = TextEditingController();
  
  final AudioPlayer _audioPlayer = AudioPlayer();
  final AudioRecorder _audioRecorder = AudioRecorder();
  
  // ASR Speaking extensions
  bool _isAnalyzing = false;
  Map<String, dynamic>? _analysisResults;
  String? _recordedPath;
  bool _isPlaying = false;
  
  // To handle wrong answers repetition at the end
  final List<dynamic> _retryQueue = [];

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_hearts < 5 && _lastHeartUpdate != null) {
        _calculateTimeRemaining();
      }
    });
  }

  void _calculateTimeRemaining() {
    final now = DateTime.now().toUtc();
    final nextHeartAt = _lastHeartUpdate!.add(const Duration(hours: 2));
    final difference = nextHeartAt.difference(now);

    if (difference.isNegative) {
       _syncUserStats();
    } else {
      final minutes = difference.inMinutes;
      final seconds = difference.inSeconds % 60;
      if (mounted) {
        setState(() {
          _timeUntilNextHeart = "${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}";
        });
      }
    }
  }

  Future<void> _syncUserStats() async {
    try {
      final userData = await LearningService.updateStats();
      if (mounted) {
        setState(() {
          _hearts = userData['hearts'] ?? 5;
          if (userData['last_heart_update_at'] != null) {
            _lastHeartUpdate = DateTime.parse(userData['last_heart_update_at']).toUtc();
          }
        });
      }
    } catch (e) {
      print('Error syncing stats: $e');
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _audioPlayer.dispose();
    _audioRecorder.dispose();
    _translationController.dispose();
    super.dispose();
  }

  Future<void> _startRecording() async {
    try {
      if (await _audioRecorder.hasPermission()) {
        final tempDir = await getTemporaryDirectory();
        final path = '${tempDir.path}/speak_lesson_temp.wav';
        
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
        final result = await LearningService.verifySpeakingLesson(exerciseId, path);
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
        const SnackBar(content: Text('Aucun audio disponible.')),
      );
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (lessonId == null) {
      lessonId = ModalRoute.of(context)!.settings.arguments as int?;
      _loadExercises();
    }
  }

  Future<void> _loadExercises() async {
    if (lessonId == null) return;
    try {
      // Fetch user to get real hearts
      final response = await http.get(
        Uri.parse('https://delia-widowly-architecturally.ngrok-free.dev/api/v1/users/me'),
        headers: {
          'Authorization': 'Bearer ${AuthService.token}',
          'Content-Type': 'application/json',
        },
      );
      
      if (response.statusCode == 200) {
        final userData = json.decode(utf8.decode(response.bodyBytes));
        _hearts = userData['hearts'] ?? 5;
        if (userData['last_heart_update_at'] != null) {
          _lastHeartUpdate = DateTime.parse(userData['last_heart_update_at']).toUtc();
        }
      }

      final exercises = await LearningService.getExercises(lessonId!);
      setState(() {
        _exercises = exercises;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading exercises: $e');
      setState(() => _isLoading = false);
    }
  }

  void _handleVerify() async {
    final currentEx = _exercises[_currentIndex];
    final type = currentEx['type'] ?? 'IMAGE_SELECT';
    
    bool correct = false;
    
    if (type == 'IMAGE_SELECT') {
      if (_selectedIndex == null) return;
      final selectedChoice = currentEx['options'][_selectedIndex!]['text'].toString().trim().toLowerCase();
      final correctChoice = currentEx['correct_answer'].toString().trim().toLowerCase();
      correct = selectedChoice == correctChoice;
    } else if (type == 'TRANSLATE') {
      final input = _translationController.text.trim().toLowerCase();
      final target = currentEx['correct_answer'].toString().trim().toLowerCase();
      correct = input == target;
    } else if (type == 'SPEAK') {
      correct = _analysisResults?['is_correct'] ?? false;
    }
    
    setState(() {
      _isChecked = true;
      _isCorrect = correct;
      
      if (!_isCorrect) {
        _hearts--;
        _retryQueue.add(currentEx);
      }
    });

    if (!_isCorrect) {
      try {
        final userData = await LearningService.updateStats(heartsDelta: -1);
        if (mounted) {
          setState(() {
            _hearts = userData['hearts'] ?? _hearts;
            if (userData['last_heart_update_at'] != null) {
              _lastHeartUpdate = DateTime.parse(userData['last_heart_update_at']).toUtc();
            }
          });
        }
      } catch (e) {
        print('Error updating hearts: $e');
      }
    }
  }

  Future<void> _handleContinue() async {
    if (_currentIndex < _exercises.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedIndex = null;
        _isChecked = false;
        _translationController.clear();
        _analysisResults = null;
        _isAnalyzing = false;
        _recordedPath = null;
        _isPlaying = false;
      });
    } else if (_retryQueue.isNotEmpty) {
      // Start retrying wrong ones
      setState(() {
        _exercises = List.from(_retryQueue);
        _retryQueue.clear();
        _currentIndex = 0;
        _selectedIndex = null;
        _isChecked = false;
        _translationController.clear();
        _analysisResults = null;
        _isAnalyzing = false;
        _recordedPath = null;
        _isPlaying = false;
      });
    } else {
      // Finished!
      try {
        final result = await LearningService.completeLesson(lessonId!, 100.0);
        if (mounted) {
          await _showCompletionSummary(result);
          Navigator.pop(context, true); // Return true to refresh path
        }
      } catch (e) {
        print('Error completing lesson: $e');
        if (mounted) Navigator.pop(context);
      }
    }
  }

  Future<void> _showCompletionSummary(Map<String, dynamic> result) async {
    bool isCold = result['xp_gained'] == 0 && result['leveled_up'] == false && result['rank_up'] == false;
    
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(40),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20)],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isCold ? Icons.history : Icons.celebration, 
                  size: 80, 
                  color: isCold ? AppColors.onSurfaceVariant : AppColors.primary
                ),
                const SizedBox(height: 24),
                Text(
                  isCold ? "RÉVISION TERMINÉE" : 
                  (result['rank_up'] == true ? "NOUVEAU RANG !" : "NIVEAU SUPÉRIEUR !"),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24, 
                    fontWeight: FontWeight.w900, 
                    color: isCold ? AppColors.onSurfaceVariant : AppColors.primary
                  ),
                ),
                const SizedBox(height: 16),
                if (!isCold && result['leveled_up'] == true) ...[
                  Text(
                    "Vous avez atteint le niveau",
                    style: TextStyle(fontSize: 16, color: AppColors.onSurface.withOpacity(0.6)),
                  ),
                  Text(
                    "${result['new_game_level']}",
                    style: const TextStyle(fontSize: 64, fontWeight: FontWeight.w900, color: AppColors.primary),
                  ),
                ] else if (isCold) ...[
                   const Text(
                    "Vous avez révisé cette leçon. Aucun XP supplémentaire n'a été attribué.",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: AppColors.onSurfaceVariant),
                  ),
                ],
                if (!isCold) ...[
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildRewardChip(Icons.flash_on, "+${result['xp_gained']} XP", Colors.orange),
                      const SizedBox(width: 12),
                      _buildRewardChip(Icons.diamond, "+${result['gems_gained']}", Colors.blue),
                    ],
                  ),
                ],
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isCold ? AppColors.onSurfaceVariant : AppColors.primary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    ),
                    child: const Text("CONTINUER", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRewardChip(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 8),
          Text(text, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_exercises.isEmpty) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Aucun exercice trouvé pour cette leçon.'),
              ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('RETOUR'))
            ],
          ),
        ),
      );
    }

    final currentEx = _exercises[_currentIndex];

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
                child: Column(
                  children: [
                    Text(
                      currentEx['question'].toUpperCase(),
                      style: const TextStyle(
                        fontFamily: 'Plus Jakarta Sans',
                        color: AppColors.onSurfaceVariant,
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2.0,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ExerciseContent(
                      exercise: currentEx,
                      selectedIndex: _selectedIndex,
                      isChecked: _isChecked,
                      onOptionSelected: (index) => setState(() => _selectedIndex = index == -1 ? null : index),
                      translationController: _translationController,
                      isRecording: _isRecording,
                      audioPlayer: _audioPlayer,
                      isAnalyzing: _isAnalyzing,
                      analysisResults: _analysisResults,
                      onRecordStart: _startRecording,
                      onRecordEnd: () => _stopRecording(currentEx['id']),
                      onPlayAudio: _playRecording,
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
    double progress = (_currentIndex + 1) / _exercises.length;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.close, color: AppColors.onSurfaceVariant, size: 28),
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              height: 16,
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(8),
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: progress,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.secondary, AppColors.secondaryFixedDim],
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          _buildHeartsDisplay(),
        ],
      ),
    );
  }

  Widget _buildHeartsDisplay() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.errorContainer.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.favorite, color: AppColors.error, size: 20),
          const SizedBox(width: 4),
          Text('$_hearts', style: const TextStyle(color: AppColors.error, fontWeight: FontWeight.w900, fontSize: 16)),
          if (_hearts < 5 && _timeUntilNextHeart.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 6),
              child: Text(
                _timeUntilNextHeart,
                style: const TextStyle(
                  color: AppColors.error,
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    final currentEx = _exercises.isNotEmpty ? _exercises[_currentIndex] : null;
    final type = currentEx?['type'] ?? 'IMAGE_SELECT';
    final canVerify = type == 'SPEAK' ? (_analysisResults != null) : (_selectedIndex != null);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _isChecked ? (_isCorrect ? Colors.green.shade50 : Colors.red.shade50) : AppColors.surfaceContainerLow,
        border: Border(top: BorderSide(color: AppColors.outlineVariant.withValues(alpha: 0.2))),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_isChecked) ...[
            Row(
              children: [
                Icon(_isCorrect ? Icons.check_circle : Icons.error, color: _isCorrect ? Colors.green : Colors.red, size: 40),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_isCorrect ? 'Excellent !' : 'Oups...', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: _isCorrect ? Colors.green : Colors.red)),
                      Text(_isCorrect ? 'C\'est la bonne réponse.' : 'La réponse était : ${currentEx?['correct_answer']}'),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _isChecked 
                ? _handleContinue 
                : (canVerify ? _handleVerify : null),
              style: ElevatedButton.styleFrom(
                backgroundColor: _isChecked 
                  ? (_isCorrect ? Colors.green : Colors.red) 
                  : AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: Text(_isChecked ? 'CONTINUER' : 'VÉRIFIER'),
            ),
          ),
        ],
      ),
    );
  }
}
