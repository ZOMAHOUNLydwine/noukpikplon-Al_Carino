import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../core/theme.dart';
import '../services/user_service.dart';
import '../services/auth_service.dart';
import 'dart:ui';

class OnboardingProfileScreen extends StatefulWidget {
  const OnboardingProfileScreen({Key? key}) : super(key: key);

  @override
  State<OnboardingProfileScreen> createState() => _OnboardingProfileScreenState();
}

class _OnboardingProfileScreenState extends State<OnboardingProfileScreen> {
  File? _image;
  final ImagePicker _picker = ImagePicker();
  bool _isUploading = false;

  Future<void> _pickImage() async {
    final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
    }
  }

  Future<void> _handleUpload() async {
    if (_image == null) {
      Navigator.pushReplacementNamed(context, '/home');
      return;
    }

    setState(() => _isUploading = true);

    try {
      String? token = AuthService.token;
      if (token == null) {
        Navigator.pushReplacementNamed(context, '/login');
        return;
      }

      final sigResult = await UserService.getCloudinarySignature(token);
      
      if (sigResult['success']) {
        final sigData = sigResult['data'];
        
        final uploadResult = await UserService.uploadToCloudinary(
          imageFile: _image!,
          signature: sigData['signature'],
          timestamp: sigData['timestamp'],
          apiKey: sigData['api_key'],
          cloudName: sigData['cloud_name'],
          publicId: sigData['public_id'],
        );

        if (uploadResult['success']) {
          final imageUrl = uploadResult['url'];
          await UserService.updateProfileImage(token, imageUrl);
          if (mounted) {
            Navigator.pushReplacementNamed(context, '/home');
          }
        } else {
          _showError(uploadResult['message']);
        }
      } else {
        _showError(sigResult['message']);
      }
    } catch (e) {
      _showError('Erreur : $e');
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Background Orbs
          Positioned(
            bottom: -100,
            left: -50,
            child: _buildBackgroundOrb(AppColors.secondaryContainer.withValues(alpha: 0.1), 300),
          ),
          
          SafeArea(
            child: Column(
              children: [
                _buildProgressBar(),
                
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      children: [
                        const SizedBox(height: 24),
                        const Text(
                          'Presque fini !',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Plus Jakarta Sans',
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            color: AppColors.onSurface,
                            letterSpacing: -1,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Ajoutez une photo de profil pour personnaliser votre expérience.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Be Vietnam Pro',
                            color: AppColors.onSurfaceVariant,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 64),
                        
                        GestureDetector(
                          onTap: _pickImage,
                          child: Stack(
                            children: [
                              Container(
                                width: 220,
                                height: 220,
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceContainerHigh,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: AppColors.primary, width: 4),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.primary.withValues(alpha: 0.1),
                                      blurRadius: 40,
                                      spreadRadius: 5,
                                    )
                                  ],
                                  image: _image != null
                                      ? DecorationImage(image: FileImage(_image!), fit: BoxFit.cover)
                                      : null,
                                ),
                                child: _image == null
                                    ? const Icon(Icons.person, size: 100, color: AppColors.outlineVariant)
                                    : null,
                              ),
                              Positioned(
                                bottom: 10,
                                right: 10,
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: const BoxDecoration(
                                    color: AppColors.primary,
                                    shape: BoxShape.circle,
                                    boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10)],
                                  ),
                                  child: const Icon(Icons.add_a_photo, color: Colors.white, size: 24),
                                ),
                              ),
                            ],
                          ),
                        ),
                        
                        const SizedBox(height: 80),
                      ],
                    ),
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
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back_ios_new, size: 20, color: AppColors.onSurfaceVariant),
              ),
              const Text(
                'ÉTAPE 3 SUR 3',
                style: TextStyle(
                  fontFamily: 'Plus Jakarta Sans',
                  fontWeight: FontWeight.w900,
                  fontSize: 12,
                  letterSpacing: 2,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 48),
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
              widthFactor: 1.0,
              child: Container(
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
              onTap: _isUploading ? null : _handleUpload,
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
                  child: _isUploading 
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(
                        _image == null ? 'IGNORER' : 'FINALISER LE PROFIL',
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
