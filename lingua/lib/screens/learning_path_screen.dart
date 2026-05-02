import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../widgets/top_nav_bar.dart';
import '../services/learning_service.dart';
import 'dart:ui';
import 'dart:math' as math;

class LearningPathScreen extends StatefulWidget {
  const LearningPathScreen({Key? key}) : super(key: key);

  @override
  State<LearningPathScreen> createState() => _LearningPathScreenState();
}

class _LearningPathScreenState extends State<LearningPathScreen> {
  List<dynamic> _sections = [];
  List<dynamic> _lessons = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final sections = await LearningService.getSections();
      List<dynamic> allLessons = [];
      
      if (sections.isNotEmpty) {
        // Charger les leçons de toutes les sections en parallèle pour plus de rapidité
        final lessonsResults = await Future.wait(
          sections.map((s) => LearningService.getLessonsWithProgress(s['id']))
        );
        
        for (var i = 0; i < sections.length; i++) {
          final sectionLessons = lessonsResults[i];
          final levelName = sections[i]['level']?['name'] ?? '';
          
          for (var lesson in sectionLessons) {
            lesson['section_title'] = sections[i]['title'];
            lesson['level_name'] = levelName;
            allLessons.add(lesson);
          }
        }
      }

      if (mounted) {
        setState(() {
          _sections = sections;
          _lessons = allLessons;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading path: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Stack(
        children: [
          _sections.isEmpty 
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.map_outlined, size: 64, color: AppColors.onSurfaceVariant),
                  const SizedBox(height: 16),
                  const Text('Aucun contenu disponible pour le moment', 
                    style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _loadData,
                    child: const Text('Actualiser'),
                  ),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.only(top: 100, bottom: 120),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: Column(
                    children: [
                      if (_sections.isNotEmpty) _buildSectionHeader(_sections[0]),
                      const SizedBox(height: 48),
                      _buildPathCanvas(context),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(dynamic section) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        children: [
          Text(
            section['title'],
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontSize: 28,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            section['subtitle'],
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Be Vietnam Pro',
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPathCanvas(BuildContext context) {
    String? lastSectionTitle;
    String? lastLevelName;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: List.generate(_lessons.length, (index) {
          final lesson = _lessons[index];
          final isLast = index == _lessons.length - 1;
          
          bool showLevelHeader = false;
          if (lesson['level_name'] != lastLevelName) {
            showLevelHeader = true;
            lastLevelName = lesson['level_name'];
          }

          bool showSectionHeader = false;
          if (lesson['section_title'] != lastSectionTitle) {
            showSectionHeader = true;
            lastSectionTitle = lesson['section_title'];
          }

          // Alternating horizontal offset
          double offset = (index % 2 == 0) ? -40.0 : 40.0;
          if (index == 0 || showSectionHeader) offset = 0; 

          return Column(
            children: [
              if (showLevelHeader) ...[
                const SizedBox(height: 64),
                _buildLevelHeader(lesson['level_name']),
                const SizedBox(height: 24),
              ],
              if (showSectionHeader) ...[
                const SizedBox(height: 48),
                _buildSectionLabel(lesson['section_title']),
                const SizedBox(height: 32),
              ],
              Padding(
                padding: EdgeInsets.only(left: offset > 0 ? offset : 0, right: offset < 0 ? -offset : 0),
                child: _buildLessonNode(lesson),
              ),
              if (!isLast && (_lessons[index+1]['section_title'] == lesson['section_title'])) 
                _buildPathSegment(index),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildLevelHeader(String name) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, Color(0xFF2E7300)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          )
        ],
      ),
      child: Column(
        children: [
          const Icon(Icons.emoji_events, color: Colors.white, size: 48),
          const SizedBox(height: 12),
          Text(
            name.toUpperCase(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w900,
              fontFamily: 'Plus Jakarta Sans',
              letterSpacing: 2.0,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            "HISTORIQUE DU PARCOURS",
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String title) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
      ),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontFamily: 'Plus Jakarta Sans',
          fontWeight: FontWeight.w900,
          fontSize: 14,
          letterSpacing: 1.5,
          color: AppColors.primary,
        ),
      ),
    );
  }

  Widget _buildLessonNode(dynamic lesson) {
    bool isCompleted = lesson['is_completed'] ?? false;
    bool isLocked = lesson['is_locked'] ?? true;
    IconData icon = _getIconData(lesson['icon_name']);

    if (isCompleted) {
      return _buildCompletedNode(lesson, icon);
    } else if (!isLocked) {
      return _buildActiveNode(lesson['title'], icon, lesson['id']);
    } else {
      return _buildLockedNode(lesson['title'], icon);
    }
  }

  Widget _buildCompletedNode(dynamic lesson, IconData icon) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/lesson', arguments: lesson['id']),
      child: Column(
        children: [
          Container(
            width: 96, height: 96,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFD700), Color(0xFFFFA500)], // Gold gradient
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.orange.withValues(alpha: 0.3),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                )
              ],
              border: Border.all(color: Colors.white, width: 4),
            ),
            child: Icon(icon, color: Colors.white, size: 40),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.stars, color: Colors.orange, size: 14),
              const SizedBox(width: 4),
              _buildNodeTitle(lesson['title'], AppColors.onSurfaceVariant),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActiveNode(String title, IconData icon, int lessonId) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/lesson', arguments: lessonId),
      child: Column(
        children: [
          Container(
            width: 112, height: 112,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: Color(0xFF245c00), offset: Offset(0, 8))],
            ),
            child: Icon(icon, color: Colors.white, size: 48),
          ),
          const SizedBox(height: 12),
          _buildNodeTitle(title, AppColors.primary, isActive: true),
        ],
      ),
    );
  }

  Widget _buildLockedNode(String title, IconData icon) {
    return Column(
      children: [
        Container(
          width: 96, height: 96,
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerHighest.withValues(alpha: 0.6),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: Colors.grey, size: 40),
        ),
        const SizedBox(height: 12),
        _buildNodeTitle(title, Colors.grey),
      ],
    );
  }

  Widget _buildNodeTitle(String title, Color color, {bool isActive = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isActive ? AppColors.primary : AppColors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        title,
        style: TextStyle(
          fontFamily: 'Plus Jakarta Sans',
          fontWeight: FontWeight.bold,
          color: isActive ? Colors.white : color,
        ),
      ),
    );
  }

  Widget _buildPathSegment(int index) {
    double angle = (index % 2 == 0) ? 0.3 : -0.3;
    return Transform.rotate(
      angle: angle,
      child: Container(
        height: 60, width: 12,
        margin: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerHighest.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(6),
        ),
      ),
    );
  }

  IconData _getIconData(String? name) {
    switch (name) {
      case 'pets':
      case 'PawPrint': return Icons.pets;
      case 'restaurant':
      case 'Utensils': return Icons.restaurant;
      case 'star':
      case 'Star': return Icons.star;
      case 'flight':
      case 'Plane': return Icons.flight;
      case 'school':
      case 'GraduationCap': return Icons.school;
      case 'home':
      case 'Home': return Icons.home;
      case 'coffee':
      case 'Coffee': return Icons.coffee;
      case 'music':
      case 'Music': return Icons.music_note;
      case 'shopping_cart':
      case 'ShoppingCart': return Icons.shopping_cart;
      case 'fitness_center':
      case 'Dumbbell': return Icons.fitness_center;
      case 'directions_car':
      case 'Car': return Icons.directions_car;
      default: return Icons.book;
    }
  }
}
