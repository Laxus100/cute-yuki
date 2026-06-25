import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../widgets/message_bubble.dart';
import '../../widgets/typing_indicator.dart';
import '../../widgets/floating_hearts.dart';
import '../../widgets/quick_reply_chips.dart';
import '../../widgets/chat_input_bar.dart';
import '../../widgets/yuki_avatar.dart';
import '../providers/chat_provider.dart';
import '../../../voice/presentation/voice_provider.dart';
import '../widgets/floating_emojis.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  final ScrollController _scrollController = ScrollController();
  bool _showHearts = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Load messages on init
    Future.microtask(() {
      ref.read(chatProvider.notifier).loadMessages();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(chatProvider.notifier).loadMessages();
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _handleSend(String text) {
    // Check for love-related messages to trigger hearts
    final lower = text.toLowerCase();
    if (lower.contains('love') ||
        lower.contains('❤') ||
        lower.contains('💕') ||
        lower.contains('miss')) {
      setState(() => _showHearts = true);
      Future.delayed(const Duration(seconds: 5), () {
        if (mounted) setState(() => _showHearts = false);
      });
    }

    ref.read(chatProvider.notifier).sendMessage(text);
    _scrollToBottom();

    // Auto-read Yuki's response
    Future.delayed(const Duration(milliseconds: 500), () {
      final chatState = ref.read(chatProvider);
      if (!chatState.isTyping && chatState.messages.isNotEmpty) {
        _scrollToBottom();
      }
    });
  }

  void _handleMicTap() {
    final voiceNotifier = ref.read(voiceProvider.notifier);
    final voiceState = ref.read(voiceProvider);

    if (voiceState.isListening) {
      voiceNotifier.stopListening();
    } else {
      voiceNotifier.startListening(
        onResult: (text) {
          if (text.isNotEmpty) {
            _handleSend(text);
          }
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final chatState = ref.watch(chatProvider);
    final voiceState = ref.watch(voiceProvider);
    final mood = ref.watch(personalityEngineProvider);

    // Auto-scroll when new messages arrive
    ref.listen<ChatState>(chatProvider, (previous, next) {
      if (previous?.messages.length != next.messages.length) {
        _scrollToBottom();

        // Auto-read Yuki's last response
        if (next.messages.isNotEmpty &&
            !next.messages.last.isUser &&
            voiceState.autoRead) {
          ref.read(voiceProvider.notifier).speak(next.messages.last.content);
        }
      }
    });

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: Stack(
          children: [
            // Floating Emojis Background
            const FloatingEmojis(),

            // Floating hearts overlay
            FloatingHearts(isActive: _showHearts),

            // Main content
            Column(
              children: [
                // App Bar
                _buildAppBar(context, mood),

                // Messages
                Expanded(
                  child: chatState.messages.isEmpty
                      ? _buildEmptyState()
                      : _buildMessageList(chatState),
                ),

                // Error message
                if (chatState.error != null)
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.error.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: AppColors.error.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.error_outline,
                            color: AppColors.error, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            chatState.error!,
                            style: TextStyle(
                              color: AppColors.error,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                // Quick replies (show when not typing)
                if (!chatState.isTyping && chatState.messages.length < 3)
                  Padding(
                    padding: const EdgeInsets.only(top: 8, bottom: 4),
                    child: QuickReplyChips(
                      suggestions: AppConstants.quickReplies.take(4).toList(),
                      onTap: _handleSend,
                    ),
                  ),

                // Input bar
                ChatInputBar(
                  onSend: _handleSend,
                  onMicTap: _handleMicTap,
                  isListening: voiceState.isListening,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context, dynamic mood) {
    return Container(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 8,
        left: 16,
        right: 16,
        bottom: 12,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          const YukiAvatar(size: 44),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Yuki 💕',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  'Always here for you',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textLight,
                  ),
                ),
              ],
            ),
          ),
          // Settings button
          GestureDetector(
            onTap: () => context.push('/settings'),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.secondary.withValues(alpha: 0.3),
                ),
              ),
              child: Icon(
                Icons.settings_rounded,
                color: AppColors.primary,
                size: 22,
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.2);
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  AppColors.secondary.withValues(alpha: 0.3),
                  AppColors.primary.withValues(alpha: 0.2),
                ],
              ),
            ),
            child: const Center(
              child: Text('🌸', style: TextStyle(fontSize: 50)),
            ),
          )
              .animate(
                onPlay: (c) => c.repeat(reverse: true),
              )
              .scaleXY(
                begin: 0.95,
                end: 1.05,
                duration: 2000.ms,
                curve: Curves.easeInOut,
              ),
          const SizedBox(height: 24),
          Text(
            'Hey there! 💕',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "I'm Yuki, your companion.\nSend me a message to start chatting!",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 32),
          QuickReplyChips(
            suggestions: const [
              'Hey Yuki! 👋',
              'Tell me about yourself 💕',
              "How's your day? ☀️",
            ],
            onTap: _handleSend,
          ),
        ],
      ),
    ).animate().fadeIn(duration: 600.ms);
  }

  Widget _buildMessageList(ChatState chatState) {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(vertical: 12),
      itemCount: chatState.messages.length + (chatState.isTyping ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == chatState.messages.length && chatState.isTyping) {
          return const TypingIndicator();
        }
        final message = chatState.messages[index];
        return MessageBubble(
          message: message,
          showTimestamp: true,
        );
      },
    );
  }
}
