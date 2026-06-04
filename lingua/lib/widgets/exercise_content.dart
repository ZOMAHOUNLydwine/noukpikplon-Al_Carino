import 'package:flutter/material.dart';
import '../core/theme.dart';
import 'package:audioplayers/audioplayers.dart';

class ExerciseContent extends StatelessWidget {
  final dynamic exercise;
  final int? selectedIndex;
  final bool isChecked;
  final Function(int) onOptionSelected;
  final TextEditingController translationController;
  final bool isRecording;
  final AudioPlayer? audioPlayer;
  
  // ASR Speaking Practice extensions
  final bool isAnalyzing;
  final Map<String, dynamic>? analysisResults;
  final VoidCallback? onRecordStart;
  final VoidCallback? onRecordEnd;
  final VoidCallback? onPlayAudio;

  const ExerciseContent({
    Key? key,
    required this.exercise,
    this.selectedIndex,
    this.isChecked = false,
    required this.onOptionSelected,
    required this.translationController,
    this.isRecording = false,
    this.audioPlayer,
    this.isAnalyzing = false,
    this.analysisResults,
    this.onRecordStart,
    this.onRecordEnd,
    this.onPlayAudio,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final type = exercise['type'] ?? 'IMAGE_SELECT';
    final String? audioUrl = exercise['audio_url'];
    final String? imageUrl = exercise['image_url'];

    return Column(
      children: [
        if (audioUrl != null && audioUrl.isNotEmpty && audioPlayer != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 24.0),
            child: GestureDetector(
              onTap: () async {
                await audioPlayer!.play(UrlSource(audioUrl));
              },
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 5))
                  ],
                ),
                child: const Icon(Icons.volume_up, color: Colors.white, size: 32),
              ),
            ),
          ),
        if (imageUrl != null && imageUrl.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 24.0),
            child: Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08), 
                    blurRadius: 16, 
                    offset: const Offset(0, 8)
                  )
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Image.network(
                  imageUrl, 
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: AppColors.surfaceContainerHigh,
                      child: const Center(
                        child: Icon(Icons.broken_image_outlined, color: AppColors.onSurfaceVariant),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        _buildContent(type),
      ],
    );
  }

  Widget _buildContent(String type) {
    if (type == 'IMAGE_SELECT') {
      return Column(
        children: [
          Text(
            exercise['correct_answer'],
            style: const TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              color: AppColors.primary,
              fontSize: 32,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 32),
          _buildDynamicOptionsLayout(exercise['options'] as List, exercise['correct_answer']),
        ],
      );
    }
    
    if (type == 'TRANSLATE' || type == 'LISTEN') {
      return Column(
        children: [
          if (type == 'TRANSLATE')
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.outlineVariant.withOpacity(0.1)),
              ),
              child: Text(
                exercise['question'],
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: -0.5),
              ),
            ),
          const SizedBox(height: 32),
          _buildTranslateInput(),
        ],
      );
    }
    
    if (type == 'SPEAK') {
      return _buildSpeakInput();
    }

    final options = (exercise['options'] ?? []) as List;
    return _buildDynamicOptionsLayout(options, exercise['correct_answer']);
  }

  Widget _buildTranslateInput() {
    return Column(
      children: [
        TextField(
          controller: translationController,
          maxLines: 3,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
          decoration: InputDecoration(
            hintText: 'Écrivez la traduction ici...',
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.all(20),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(24),
              borderSide: BorderSide(color: AppColors.outlineVariant.withOpacity(0.2)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(24),
              borderSide: BorderSide(color: AppColors.outlineVariant.withOpacity(0.2)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(24),
              borderSide: const BorderSide(color: AppColors.primary, width: 2),
            ),
          ),
          onChanged: (val) => onOptionSelected(val.isNotEmpty ? 1 : -1),
        ),
      ],
    );
  }

  Widget _buildSpeakInput() {
    final phrase = exercise['correct_answer'] ?? exercise['question'] ?? '';

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.outlineVariant.withOpacity(0.1)),
            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 16)],
          ),
          child: Column(
            children: [
              const Text(
                'PHRASE À PRONONCER :',
                style: TextStyle(
                  fontFamily: 'Plus Jakarta Sans',
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  letterSpacing: 2,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              if (analysisResults == null)
                Text(
                  phrase,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontWeight: FontWeight.w900,
                    fontSize: 28,
                    height: 1.2,
                    color: AppColors.onSurface,
                  ),
                )
              else ...[
                Wrap(
                  spacing: 6,
                  runSpacing: 10,
                  alignment: WrapAlignment.center,
                  children: (analysisResults!['words'] as List<dynamic>? ?? []).map<Widget>((w) {
                    final String word = w['word'] ?? '';
                    final String status = w['status'] ?? 'incorrect';
                    final isCorrect = status == 'correct';
                    return Text(
                      word,
                      style: TextStyle(
                        fontFamily: 'Plus Jakarta Sans',
                        fontWeight: FontWeight.bold,
                        fontSize: 28,
                        color: isCorrect ? AppColors.primary : AppColors.error,
                        decoration: !isCorrect ? TextDecoration.underline : TextDecoration.none,
                        decorationColor: AppColors.error,
                        decorationThickness: 3,
                      ),
                    );
                  }).toList(),
                ),
                if (analysisResults!['transcription'] != null && (analysisResults!['transcription'] as String).isNotEmpty) ...[
                  const SizedBox(height: 20),
                  const Divider(color: AppColors.outlineVariant, thickness: 0.5),
                  const SizedBox(height: 12),
                  const Text(
                    'TRANSCRIPTION :',
                    style: TextStyle(
                      fontFamily: 'Plus Jakarta Sans',
                      fontWeight: FontWeight.bold,
                      fontSize: 10,
                      letterSpacing: 1.5,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '"${analysisResults!['transcription']}"',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'Be Vietnam Pro',
                      fontStyle: FontStyle.italic,
                      fontSize: 16,
                      color: AppColors.onSurface,
                    ),
                  ),
                ]
              ],
            ],
          ),
        ),
        const SizedBox(height: 48),
        if (isAnalyzing)
          const Column(
            children: [
              CircularProgressIndicator(color: AppColors.primary),
              SizedBox(height: 16),
              Text(
                'Analyse de prononciation par Lingua AI...',
                style: TextStyle(
                  fontFamily: 'Be Vietnam Pro',
                  fontSize: 14,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          )
        else ...[
          GestureDetector(
            onLongPressStart: isChecked ? null : (_) => onRecordStart?.call(),
            onLongPressEnd: isChecked ? null : (_) => onRecordEnd?.call(),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: isRecording ? Colors.red.withOpacity(0.1) : AppColors.primary.withOpacity(0.1),
                shape: BoxShape.circle,
                border: Border.all(
                  color: isRecording ? Colors.red : AppColors.primary,
                  width: 4,
                ),
                boxShadow: [
                  if (isRecording)
                    BoxShadow(color: Colors.red.withOpacity(0.3), blurRadius: 30, spreadRadius: 10)
                ],
              ),
              child: Icon(
                isRecording ? Icons.stop : Icons.mic,
                color: isRecording ? Colors.red : AppColors.primary,
                size: 48,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            isRecording 
              ? 'ENREGISTREMENT EN COURS...' 
              : (analysisResults != null ? 'Maintenez pour ré-enregistrer' : 'Maintenez le bouton pour parler'),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
              color: isRecording ? Colors.red : AppColors.primary,
            ),
          ),
          if (analysisResults != null && onPlayAudio != null) ...[
            const SizedBox(height: 16),
            TextButton.icon(
              onPressed: onPlayAudio,
              icon: const Icon(Icons.volume_up, color: AppColors.secondary),
              label: const Text(
                'Écouter mon enregistrement',
                style: TextStyle(
                  fontFamily: 'Be Vietnam Pro',
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: AppColors.secondary,
                ),
              ),
            ),
          ]
        ],
      ],
    );
  }

  Widget _buildDynamicOptionsLayout(List options, String correctAnswer) {
    if (options.length == 1) {
      return Center(
        child: SizedBox(
          width: 280,
          child: _buildChoiceCard(0, options[0], correctAnswer, isLarge: true),
        ),
      );
    }

    if (options.length == 2) {
      return Row(
        children: [
          Expanded(child: _buildChoiceCard(0, options[0], correctAnswer)),
          const SizedBox(width: 16),
          Expanded(child: _buildChoiceCard(1, options[1], correctAnswer)),
        ],
      );
    }

    if (options.length == 3) {
      return Column(
        children: [
          SizedBox(
            height: 180,
            width: double.infinity,
            child: _buildChoiceCard(0, options[0], correctAnswer, isLarge: true)
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: SizedBox(height: 180, child: _buildChoiceCard(1, options[1], correctAnswer))),
              const SizedBox(width: 16),
              Expanded(child: SizedBox(height: 180, child: _buildChoiceCard(2, options[2], correctAnswer))),
            ],
          ),
        ],
      );
    }

    // Default grid for 3+ options
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.85,
      ),
      itemCount: options.length,
      itemBuilder: (context, index) {
        return _buildChoiceCard(index, options[index], correctAnswer);
      },
    );
  }

  Widget _buildChoiceCard(int index, dynamic option, String correctAnswer, {bool isLarge = false}) {
    bool isSelected = selectedIndex == index;
    bool isCorrectChoice = option['text'].toString().trim().toLowerCase() == correctAnswer.toString().trim().toLowerCase();
    
    Color borderColor = AppColors.outlineVariant.withOpacity(0.2);
    Color bgColor = Colors.white;
    
    if (isChecked) {
      if (isCorrectChoice) {
        borderColor = Colors.green;
        bgColor = Colors.green.withOpacity(0.05);
      } else if (isSelected) {
        borderColor = Colors.red;
        bgColor = Colors.red.withOpacity(0.05);
      }
    } else if (isSelected) {
      borderColor = AppColors.primary;
      bgColor = AppColors.primary.withOpacity(0.05);
    }

    return GestureDetector(
      onTap: isChecked ? null : () => onOptionSelected(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: borderColor, width: isSelected || isChecked ? 3 : 1.5),
          boxShadow: [
            if (isSelected && !isChecked)
              BoxShadow(color: AppColors.primary.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 10))
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (option['image_url'] != null && option['image_url'].toString().isNotEmpty)
              Expanded(
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    image: DecorationImage(
                      image: NetworkImage(option['image_url']),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
            Text(
              option['text'],
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontWeight: FontWeight.w800,
                fontSize: isLarge ? 22 : 18,
                color: isSelected ? AppColors.primary : AppColors.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
