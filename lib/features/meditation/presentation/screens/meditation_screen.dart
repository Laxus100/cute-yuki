import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_theme.dart';
import '../providers/meditation_provider.dart';

class MeditationScreen extends ConsumerStatefulWidget {
  const MeditationScreen({super.key});

  @override
  ConsumerState<MeditationScreen> createState() => _MeditationScreenState();
}

class _MeditationScreenState extends ConsumerState<MeditationScreen> {
  final List<String> _focusAreas = [
    'Stress Relief',
    'Deep Sleep',
    'Anxiety',
    'Self-Love',
    'Focus & Clarity',
    'Morning Energy'
  ];

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(meditationProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // Background Gradient
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.primary.withValues(alpha: 0.1),
                  Colors.white.withValues(alpha: 0.3),
                  AppColors.primary.withValues(alpha: 0.05),
                ],
              ),
            ),
          ),
          
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.self_improvement_rounded, color: AppColors.primary, size: 28),
                      ).animate().scale(delay: 200.ms),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Wellness & Peace',
                              style: TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                                letterSpacing: -0.5,
                              ),
                            ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.2),
                            const Text(
                              'Take a deep breath. I am here for you.',
                              style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
                            ).animate().fadeIn(duration: 400.ms, delay: 100.ms).slideY(begin: 0.2),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  // Mode Toggle
                  if (state.script == null && !state.isLoading && !state.isTimerRunning)
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () => ref.read(meditationProvider.notifier).setMode(false),
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                decoration: BoxDecoration(
                                  color: !state.isTimerMode ? AppColors.primary : Colors.transparent,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Center(
                                  child: Text(
                                    'Guided by Yuki',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: !state.isTimerMode ? Colors.white : AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: () => ref.read(meditationProvider.notifier).setMode(true),
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                decoration: BoxDecoration(
                                  color: state.isTimerMode ? AppColors.primary : Colors.transparent,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Center(
                                  child: Text(
                                    'Self Timer',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: state.isTimerMode ? Colors.white : AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ).animate().fadeIn(delay: 200.ms),
                    
                  const SizedBox(height: 24),

                  if (!state.isTimerMode) 
                    _buildGuidedMode(state)
                  else
                    _buildTimerMode(state),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGuidedMode(MeditationState state) {
    if (state.script == null && !state.isLoading) {
      return Expanded(
        child: GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.1,
          ),
          itemCount: _focusAreas.length,
          itemBuilder: (context, index) {
            return GestureDetector(
              onTap: () {
                ref.read(meditationProvider.notifier).generateGuidedMeditation(_focusAreas[index]);
              },
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.primary.withValues(alpha: 0.1)),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.05),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    )
                  ]
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _getIconForFocus(_focusAreas[index]),
                        size: 28,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _focusAreas[index],
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ).animate().fadeIn(delay: Duration(milliseconds: 200 + (index * 100))).slideY(begin: 0.2);
          },
        ),
      );
    } else if (state.isLoading) {
      return Expanded(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
              ).animate(onPlay: (controller) => controller.repeat(reverse: true))
               .scaleXY(begin: 1.0, end: 1.4, duration: 2.seconds)
               .fade(begin: 0.5, end: 1.0),
              const SizedBox(height: 48),
              const Text(
                'Preparing your peaceful journey...',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                  letterSpacing: 0.5,
                ),
              ).animate(onPlay: (controller) => controller.repeat(reverse: true)).fade(duration: 1.seconds),
            ],
          ),
        ),
      );
    } else {
      return Expanded(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Breathing Animation Circle
              Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.primary.withValues(alpha: 0.3),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: Center(
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primary,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.5),
                          blurRadius: 25,
                          spreadRadius: 5,
                        )
                      ],
                    ),
                    child: const Center(
                      child: Icon(Icons.self_improvement_rounded, color: Colors.white, size: 40),
                    ),
                  ),
                ),
              ).animate(onPlay: (controller) => controller.repeat(reverse: true))
               .scaleXY(begin: 0.85, end: 1.15, duration: 4.seconds, curve: Curves.easeInOutSine),
              
              const SizedBox(height: 48),
              
              // Script text
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: SingleChildScrollView(
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: Colors.white),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.05),
                            blurRadius: 20,
                          )
                        ]
                      ),
                      child: Text(
                        state.script!,
                        style: const TextStyle(
                          fontSize: 16,
                          height: 1.6,
                          color: AppColors.textPrimary,
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
              ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.1),
              
              // Controls
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.8),
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      onPressed: () => ref.read(meditationProvider.notifier).stop(),
                      icon: const Icon(Icons.stop_rounded, size: 32, color: AppColors.textSecondary),
                      padding: const EdgeInsets.all(12),
                    ),
                  ),
                  const SizedBox(width: 32),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.3),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        )
                      ]
                    ),
                    child: IconButton(
                      onPressed: () => ref.read(meditationProvider.notifier).toggleAudio(),
                      icon: Icon(
                        state.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                        size: 40,
                        color: Colors.white,
                      ),
                      padding: const EdgeInsets.all(16),
                    ),
                  ),
                ],
              ).animate().fadeIn(delay: 500.ms),
              const SizedBox(height: 32),
            ],
          ),
        ),
      );
    }
  }

  Widget _buildTimerMode(MeditationState state) {
    if (!state.isTimerRunning && state.timeRemaining == Duration(minutes: state.selectedTimerMinutes)) {
      // Setup phase
      return Expanded(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.timer_outlined, size: 64, color: AppColors.primary)
                .animate().fadeIn().scale(delay: 200.ms),
            const SizedBox(height: 32),
            const Text(
              'Select Duration',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [1, 3, 5, 10].map((mins) {
                final isSelected = state.selectedTimerMinutes == mins;
                return GestureDetector(
                  onTap: () => ref.read(meditationProvider.notifier).setTimerMinutes(mins),
                  child: Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primary : Colors.white.withValues(alpha: 0.7),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected ? AppColors.primary : AppColors.primary.withValues(alpha: 0.2),
                        width: 2,
                      ),
                      boxShadow: isSelected ? [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.3),
                          blurRadius: 15,
                          spreadRadius: 2,
                        )
                      ] : null,
                    ),
                    child: Center(
                      child: Text(
                        '$mins',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: isSelected ? Colors.white : AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.1),
            const SizedBox(height: 12),
            const Text('minutes', style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
            
            const SizedBox(height: 32),
            
            // Sound Selector
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: state.selectedAmbientSound,
                  isExpanded: true,
                  icon: const Icon(Icons.music_note_rounded, color: AppColors.primary),
                  items: ['Rain', 'Night', 'Wind', 'Campfire', 'Flute'].map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                    );
                  }).toList(),
                  onChanged: (newValue) {
                    if (newValue != null) {
                      ref.read(meditationProvider.notifier).setAmbientSound(newValue);
                    }
                  },
                ),
              ),
            ).animate().fadeIn(delay: 350.ms).slideY(begin: 0.1),
            
            const Spacer(),
            
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => ref.read(meditationProvider.notifier).startTimerMeditation(),
                icon: const Icon(Icons.play_arrow_rounded, size: 24),
                label: const Text('Start Meditation', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  elevation: 8,
                  shadowColor: AppColors.primary.withValues(alpha: 0.5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
              ),
            ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.1),
            const SizedBox(height: 24),
          ],
        ),
      );
    } else {
      // Active timer phase
      final minutesStr = (state.timeRemaining.inSeconds / 60).floor().toString().padLeft(2, '0');
      final secondsStr = (state.timeRemaining.inSeconds % 60).toString().padLeft(2, '0');
      final isFinished = state.timeRemaining.inSeconds <= 0;

      return Expanded(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Pulse Ring
              Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.2),
                    width: 4,
                  ),
                ),
                child: Center(
                  child: Container(
                    width: 240,
                    height: 240,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.8),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          blurRadius: 30,
                          spreadRadius: 10,
                        )
                      ],
                    ),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (isFinished)
                            const Icon(Icons.done_all_rounded, size: 64, color: AppColors.primary).animate().scale()
                          else
                            Text(
                              '$minutesStr:$secondsStr',
                              style: const TextStyle(
                                fontSize: 48,
                                fontWeight: FontWeight.w900,
                                color: AppColors.textPrimary,
                                letterSpacing: 2,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                          const SizedBox(height: 8),
                          Text(
                            isFinished ? 'Complete' : (state.isTimerRunning ? 'Breathe...' : 'Paused'),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ).animate(
                            target: state.isTimerRunning && !isFinished ? 1 : 0,
                            onPlay: (c) => c.repeat(reverse: true)
                          ).fade(begin: 0.5, end: 1),
                        ],
                      ),
                    ),
                  ),
                ),
              ).animate(
                target: state.isTimerRunning && !isFinished ? 1 : 0,
                onPlay: (controller) => controller.repeat(reverse: true)
              ).scaleXY(begin: 1.0, end: 1.05, duration: 2.seconds),
              
              const SizedBox(height: 64),
              
              // Controls
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.8),
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      onPressed: () => ref.read(meditationProvider.notifier).stop(),
                      icon: const Icon(Icons.stop_rounded, size: 32, color: AppColors.textSecondary),
                      padding: const EdgeInsets.all(12),
                    ),
                  ),
                  const SizedBox(width: 32),
                  if (!isFinished)
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.3),
                            blurRadius: 15,
                            offset: const Offset(0, 5),
                          )
                        ]
                      ),
                      child: IconButton(
                        onPressed: () {
                          if (state.isTimerRunning) {
                            ref.read(meditationProvider.notifier).pauseTimer();
                          } else {
                            ref.read(meditationProvider.notifier).resumeTimer();
                          }
                        },
                        icon: Icon(
                          state.isTimerRunning ? Icons.pause_rounded : Icons.play_arrow_rounded,
                          size: 40,
                          color: Colors.white,
                        ),
                        padding: const EdgeInsets.all(16),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      );
    }
  }

  IconData _getIconForFocus(String focus) {
    switch (focus) {
      case 'Stress Relief': return Icons.spa_rounded;
      case 'Deep Sleep': return Icons.nights_stay_rounded;
      case 'Anxiety': return Icons.favorite_rounded;
      case 'Self-Love': return Icons.volunteer_activism_rounded;
      case 'Focus & Clarity': return Icons.flare_rounded;
      case 'Morning Energy': return Icons.wb_sunny_rounded;
      default: return Icons.self_improvement_rounded;
    }
  }
}
