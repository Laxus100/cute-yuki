import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/security/secure_storage_service.dart';
import '../../../../core/services/groq_service.dart';

class ApiKeyScreen extends StatefulWidget {
  const ApiKeyScreen({super.key});

  @override
  State<ApiKeyScreen> createState() => _ApiKeyScreenState();
}

class _ApiKeyScreenState extends State<ApiKeyScreen> {
  final TextEditingController _controller = TextEditingController();
  bool _isObscured = true;
  bool _isValidating = false;
  bool? _isValid;

  @override
  void initState() {
    super.initState();
    _loadExistingKey();
  }

  Future<void> _loadExistingKey() async {
    final key = await SecureStorageService.getApiKey();
    if (key != null) {
      _controller.text = key;
    }
  }

  Future<void> _validateAndSave() async {
    final key = _controller.text.trim();
    if (key.isEmpty) return;

    setState(() {
      _isValidating = true;
      _isValid = null;
    });

    try {
      final service = GroqService(apiKey: key);
      final valid = await service.validateApiKey();
      service.dispose();

      setState(() {
        _isValidating = false;
        _isValid = valid;
      });

      if (valid) {
        await SecureStorageService.setApiKey(key);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('API Key saved successfully! 💕'),
              backgroundColor: AppColors.success,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          );
        }
      }
    } catch (_) {
      setState(() {
        _isValidating = false;
        _isValid = false;
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: SafeArea(
          child: Column(
            children: [
              // App Bar
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => context.pop(),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(Icons.arrow_back_rounded, color: AppColors.primary),
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Text(
                      'API Key Settings 🔑',
                      style: TextStyle(
                        fontSize: 20, fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Info Card
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: GlassDecoration.cardPink,
                        child: Row(
                          children: [
                            const Text('🔒', style: TextStyle(fontSize: 28)),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Your API key is encrypted',
                                    style: TextStyle(
                                      fontSize: 14, fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Stored securely on your device using Android Encrypted Shared Preferences. Never sent anywhere except Groq.',
                                    style: TextStyle(
                                      fontSize: 12, color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ).animate().fadeIn(duration: 400.ms),

                      const SizedBox(height: 24),

                      // API Key Input
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: GlassDecoration.card,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Groq API Key',
                              style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Get your free key at console.groq.com',
                              style: TextStyle(
                                fontSize: 12, color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Container(
                              decoration: BoxDecoration(
                                color: AppColors.background,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: _isValid == true
                                      ? AppColors.success
                                      : _isValid == false
                                          ? AppColors.error
                                          : AppColors.secondary.withValues(alpha: 0.3),
                                  width: 1.5,
                                ),
                              ),
                              child: TextField(
                                controller: _controller,
                                obscureText: _isObscured,
                                style: const TextStyle(fontSize: 14),
                                decoration: InputDecoration(
                                  hintText: 'gsk_...',
                                  border: InputBorder.none,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 14,
                                  ),
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _isObscured
                                          ? Icons.visibility_off_rounded
                                          : Icons.visibility_rounded,
                                      color: AppColors.textLight,
                                      size: 20,
                                    ),
                                    onPressed: () =>
                                        setState(() => _isObscured = !_isObscured),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Status message
                            if (_isValid != null)
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: _isValid!
                                      ? AppColors.success.withValues(alpha: 0.1)
                                      : AppColors.error.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      _isValid!
                                          ? Icons.check_circle_rounded
                                          : Icons.error_rounded,
                                      color: _isValid!
                                          ? AppColors.success
                                          : AppColors.error,
                                      size: 18,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      _isValid!
                                          ? 'API key is valid and saved! ✨'
                                          : 'Invalid API key. Please check and try again.',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: _isValid!
                                            ? AppColors.success
                                            : AppColors.error,
                                      ),
                                    ),
                                  ],
                                ),
                              ).animate().fadeIn(duration: 300.ms),

                            const SizedBox(height: 16),

                            // Save Button
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _isValidating ? null : _validateAndSave,
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                child: _isValidating
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Text('Validate & Save',
                                        style: TextStyle(fontSize: 15)),
                              ),
                            ),
                          ],
                        ),
                      ).animate().fadeIn(duration: 400.ms, delay: 100.ms),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
