import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/theme/motion.dart';
import '../../core/theme/spacing.dart';
import '../../widgets/app_banner.dart';
import '../auth/auth_controller.dart';
import '../history/history_screen.dart';
import '../profile/profile_screen.dart';
import 'chat_controller.dart';
import 'widgets/chat_input_bar.dart';
import 'widgets/chat_intro_hero.dart';
import 'widgets/chat_message_bubble.dart';
import 'widgets/chat_suggestion_chips.dart';
import 'widgets/chat_typing_indicator.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _inputController = TextEditingController();
  final _scrollController = ScrollController();
  bool _showScrollToBottom = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    final distanceFromBottom = pos.maxScrollExtent - pos.pixels;
    final shouldShow = distanceFromBottom > 200;
    if (shouldShow != _showScrollToBottom) {
      setState(() => _showScrollToBottom = shouldShow);
    }
  }

  void _scrollToBottom({bool animated = true}) {
    if (!_scrollController.hasClients) return;
    final target = _scrollController.position.maxScrollExtent;
    if (animated) {
      _scrollController.animateTo(
        target,
        duration: AppMotion.base,
        curve: AppMotion.emphasized,
      );
    } else {
      _scrollController.jumpTo(target);
    }
  }

  void _submitText(String text) {
    final chat = context.read<ChatController>();
    chat.submitMessage(text).then((_) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
    });
  }

  void _submitWithImage(String text, XFile image) {
    final chat = context.read<ChatController>();
    chat.submitMessageWithImage(text, image).then((_) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
    });
  }

  Future<void> _confirmReset() async {
    final chat = context.read<ChatController>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Start a new session?'),
        content: const Text(
          'This will save the current conversation to history and clear it.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('New session')),
        ],
      ),
    );
    if (ok == true) {
      await chat.reset();
    }
  }

  @override
  Widget build(BuildContext context) {
    final chat = context.watch<ChatController>();
    final auth = context.watch<AuthController>();
    final messages = chat.messages;
    final showTypingIndicator = chat.isBusy &&
        messages.isNotEmpty &&
        messages.last.role == MessageRole.assistant &&
        messages.last.text.isEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Baby Minder'),
        actions: [
          IconButton(
            tooltip: 'New session',
            onPressed: messages.isEmpty ? null : _confirmReset,
            icon: const Icon(Icons.refresh_rounded),
          ),
          IconButton(
            tooltip: 'History',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const HistoryScreen()),
              );
            },
            icon: const Icon(Icons.history_rounded),
          ),
          IconButton(
            tooltip: 'Profile',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              );
            },
            icon: const Icon(Icons.account_circle_outlined),
          ),
        ],
      ),
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: messages.isEmpty
                    ? _EmptyChat(
                        onPromptTap: (prompt) {
                          _inputController.text = prompt;
                          _submitText(prompt);
                        },
                        isGuest: !auth.isAuthenticated,
                      )
                    : ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg, vertical: AppSpacing.md,
                        ),
                        itemCount: messages.length + (showTypingIndicator ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (showTypingIndicator && index == messages.length) {
                            return const ChatTypingIndicator();
                          }
                          final message = messages[index];
                          final isLast = index == messages.length - 1;
                          return ChatMessageBubble(
                            message: message,
                            showTimestamp: isLast,
                            onRetry: message.status == MessageStatus.error
                                ? () => chat.retryMessage(message.id)
                                : null,
                          );
                        },
                      ),
              ),
              if (chat.error != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.sm,
                  ),
                  child: AppBanner(
                    message: chat.error!,
                    kind: AppBannerKind.danger,
                  ),
                ),
              ChatInputBar(
                controller: _inputController,
                onSend: _submitText,
                onSendWithImage: _submitWithImage,
                isBusy: chat.isBusy,
              ),
            ],
          ),
          if (_showScrollToBottom)
            Positioned(
              bottom: 96,
              right: AppSpacing.lg,
              child: FloatingActionButton.small(
                onPressed: () => _scrollToBottom(),
                child: const Icon(Icons.keyboard_arrow_down_rounded),
              ),
            ),
        ],
      ),
    );
  }
}

class _EmptyChat extends StatelessWidget {
  const _EmptyChat({required this.onPromptTap, required this.isGuest});
  final ValueChanged<String> onPromptTap;
  final bool isGuest;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ChatIntroHero(),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.sm,
            ),
            child: Text(
              'Try one of these:',
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ),
          ChatSuggestionChips(onTap: onPromptTap),
          const SizedBox(height: AppSpacing.lg),
          if (isGuest)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: AppBanner(
                message: 'You\'re chatting as a guest. Create an account to save your sessions across devices.',
                kind: AppBannerKind.info,
              ),
            ),
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }
}
