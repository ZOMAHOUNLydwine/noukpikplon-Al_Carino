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

  const ExerciseContent({
    Key? key,
    required this.exercise,
    this.selectedIndex,
    this.isChecked = false,
    required this.onOptionSelected,
    required this.translationController,
    this.isRecording = false,
    this.audioPlayer,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final type = exercise['type'] ?? 'IMAGE_SELECT';
    final String? audioUrl = exercise['audio_url'];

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
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SizedBox(height: 40),
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(40),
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
            isRecording ? Icons.mic : Icons.mic_none,
            color: isRecording ? Colors.red : AppColors.primary,
            size: 64,
          ),
        ),
        const SizedBox(height: 32),
        Text(
          isRecording ? 'ENREGISTREMENT EN COURS...' : 'Maintenez le bouton pour parler',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.5,
            color: isRecording ? Colors.red : AppColors.primary,
          ),
        ),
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
