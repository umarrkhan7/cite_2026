import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/chat_controller.dart';
import '../../utils/helpers/context_ext.dart';
import '../../utils/strings/app_strings.dart';

/// Full-screen chat, WhatsApp style: messages on top, input pinned
/// at the bottom and pushed up by the keyboard.
class ChatSheet extends GetView<ChatController> {
  const ChatSheet({super.key});

  static void open() => Get.to(() => const ChatSheet());

  static const _suggestions = [
    'How am I doing today?',
    'How do I earn points?',
    'How do streaks work?',
    'Tips to stop scrolling',
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      backgroundColor: c.background,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: c.primary,
        foregroundColor: c.onPrimary,
        titleSpacing: 0,
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: c.onPrimary,
              child: Icon(Icons.menu_book_rounded, color: c.primary),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.assistantName,
                  style: context.text.titleMedium?.copyWith(
                    color: c.onPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Obx(
                  () => Text(
                    controller.isTyping.value ? 'typing...' : 'online',
                    style: context.text.bodySmall?.copyWith(
                      color: c.onPrimary.withValues(alpha: 0.85),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: Obx(
              () => ListView.builder(
                controller: controller.scrollCtrl,
                padding: const EdgeInsets.fromLTRB(12, 16, 12, 8),
                itemCount:
                    controller.messages.length +
                    (controller.isTyping.value ? 1 : 0),
                itemBuilder: (_, i) {
                  if (i >= controller.messages.length) {
                    return const _Bubble(text: '...', mine: false);
                  }
                  final m = controller.messages[i];
                  return _Bubble(text: m.content, mine: m.role == 'user');
                },
              ),
            ),
          ),
          Obx(
            () => controller.messages.length <= 1
                ? SizedBox(
                    height: 44,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      children: _suggestions
                          .map(
                            (s) => Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ActionChip(
                                label: Text(s),
                                onPressed: () => controller.send(s),
                                backgroundColor: c.card,
                                side: BorderSide(color: c.border),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          Container(
            color: c.surface,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: c.card,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: c.border),
                        ),
                        child: TextField(
                          controller: controller.inputCtrl,
                          minLines: 1,
                          maxLines: 4,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => controller.send(),
                          decoration: const InputDecoration(
                            hintText: AppStrings.askSomething,
                            filled: false,
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: c.primaryGradient,
                      ),
                      child: IconButton(
                        onPressed: controller.send,
                        icon: Icon(Icons.send_rounded, color: c.onPrimary),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.text, required this.mine});
  final String text;
  final bool mine;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          color: mine ? c.primary : c.card,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(mine ? 18 : 4),
            bottomRight: Radius.circular(mine ? 4 : 18),
          ),
          boxShadow: mine ? null : c.softShadow,
        ),
        child: Text(
          text,
          style: TextStyle(color: mine ? c.onPrimary : c.textPrimary),
        ),
      ),
    );
  }
}

/// Pulsing floating bubble that draws attention to the assistant.
class ChatBubbleButton extends StatefulWidget {
  const ChatBubbleButton({super.key});

  @override
  State<ChatBubbleButton> createState() => _ChatBubbleButtonState();
}

class _ChatBubbleButtonState extends State<ChatBubbleButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat(reverse: true);
  bool _showHint = true;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 6), () {
      if (mounted) setState(() => _showHint = false);
    });
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedOpacity(
          opacity: _showHint ? 1 : 0,
          duration: const Duration(milliseconds: 400),
          child: Container(
            margin: const EdgeInsets.only(right: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: c.card,
              borderRadius: BorderRadius.circular(14),
              boxShadow: c.softShadow,
            ),
            child: Text(
              AppStrings.needHelp,
              style: TextStyle(
                color: c.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        ScaleTransition(
          scale: Tween(
            begin: 0.92,
            end: 1.08,
          ).animate(CurvedAnimation(parent: _pulse, curve: Curves.easeInOut)),
          child: GestureDetector(
            onTap: ChatSheet.open,
            child: Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: c.primaryGradient,
                boxShadow: c.primaryGlow,
              ),
              child: Icon(
                Icons.menu_book_rounded,
                color: c.onPrimary,
                size: 30,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
