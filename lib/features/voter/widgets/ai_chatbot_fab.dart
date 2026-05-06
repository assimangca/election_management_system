import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';

class AiChatbotFab extends StatefulWidget {
  const AiChatbotFab({super.key});

  @override
  State<AiChatbotFab> createState() => _AiChatbotFabState();
}

class _AiChatbotFabState extends State<AiChatbotFab> {
  bool _isOpen = false;

  void _toggle() {
    setState(() => _isOpen = !_isOpen);
    if (_isOpen) {
      showDialog(
        context: context,
        barrierColor: Colors.transparent,
        barrierDismissible: true,
        builder: (ctx) => _ChatDialog(
          onClose: () {
            Navigator.of(ctx).pop();
            setState(() => _isOpen = false);
          },
        ),
      ).then((_) => setState(() => _isOpen = false));
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _toggle,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: _isOpen ? AppColors.navy : AppColors.orange,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: (_isOpen ? AppColors.navy : AppColors.orange)
                  .withValues(alpha: 0.4),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Icon(
          _isOpen ? Icons.close : Icons.smart_toy_outlined,
          color: Colors.white,
          size: 24,
        ),
      ),
    );
  }
}

// ── CHAT DIALOG ───────────────────────────────────────────────────────────────

class _ChatDialog extends StatefulWidget {
  const _ChatDialog({required this.onClose});
  final VoidCallback onClose;

  @override
  State<_ChatDialog> createState() => _ChatDialogState();
}

class _ChatDialogState extends State<_ChatDialog> {
  final List<_ChatMessage> _messages = [
    _ChatMessage(
      text:
          'Hi! I\'m your ElectVote AI assistant. Ask me anything about voter registration, elections, or your account!',
      isMe: false,
    ),
  ];
  final _ctrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  bool _isTyping = false;

  @override
  void dispose() {
    _ctrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _send([String? preset]) async {
    final text = preset ?? _ctrl.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add(_ChatMessage(text: text, isMe: true));
      _isTyping = true;
    });
    _ctrl.clear();
    _scrollToBottom();

    await Future.delayed(const Duration(milliseconds: 1200));

    final reply = _getAutoReply(text);
    setState(() {
      _messages.add(_ChatMessage(text: reply, isMe: false));
      _isTyping = false;
    });
    _scrollToBottom();
  }

  String _getAutoReply(String input) {
    final q = input.toLowerCase();
    if (q.contains('register') || q.contains('registration')) {
      return 'To register as a voter, go to the Registration page from the sidebar. Fill in your personal, address, and contact info, then submit. Your application will be reviewed by the admin.';
    } else if (q.contains('qr') || q.contains('qr code')) {
      return 'Your QR code is generated automatically after you complete voter registration. Go to "My QR Code" in the sidebar to view and download it.';
    } else if (q.contains('election') || q.contains('vote') || q.contains('when')) {
      return 'The next Barangay Elections are scheduled for February 28, 2025. SK Elections will follow on March 15, 2025. Make sure your registration is verified before election day!';
    } else if (q.contains('status') || q.contains('pending') || q.contains('verified')) {
      return 'Your registration status can be seen on your Dashboard. "Pending" means it\'s under review. "Active" means you\'re fully verified and ready to vote!';
    } else if (q.contains('password') || q.contains('account')) {
      return 'For account issues, please contact the Election Office directly through the Messages page. An admin will assist you as soon as possible.';
    } else if (q.contains('polling') || q.contains('station') || q.contains('where')) {
      return 'Your assigned polling station is based on your registered barangay. Check your voter profile or contact the Election Office via Messages for your specific location.';
    } else if (q.contains('hello') || q.contains('hi') || q.contains('hey')) {
      return 'Hello! How can I help you today? You can ask me about voter registration, election dates, your QR code, or account status.';
    } else {
      return 'That\'s a great question! For detailed assistance, I recommend contacting the Election Office directly through the Messages page. They\'re available Mon-Fri, 8AM-5PM.';
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomRight,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 80, right: 16),
        child: Material(
          elevation: 12,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            width: 340,
            height: 480,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.surfaceBorder),
            ),
            child: Column(
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 14),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.navy, AppColors.navyMid],
                    ),
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(16),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: AppColors.orange,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.smart_toy_outlined,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ElectVote AI',
                            style: GoogleFonts.spaceGrotesk(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                          const Text(
                            'Ask me anything',
                            style: TextStyle(
                              color: AppColors.white60,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: widget.onClose,
                        child: const Icon(
                          Icons.close,
                          color: AppColors.white60,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                ),

                // Messages
                Expanded(
                  child: ListView.builder(
                    controller: _scrollCtrl,
                    padding: const EdgeInsets.all(14),
                    itemCount: _messages.length + (_isTyping ? 1 : 0),
                    itemBuilder: (context, i) {
                      if (_isTyping && i == _messages.length) {
                        return _TypingIndicator();
                      }
                      final msg = _messages[i];
                      return _AiBubble(text: msg.text, isMe: msg.isMe);
                    },
                  ),
                ),

                // Suggested chips (only on first load)
                if (_messages.length == 1) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        'How to register?',
                        'Election dates?',
                        'My QR code?',
                        'Check my status',
                      ]
                          .map((q) => GestureDetector(
                                onTap: () => _send(q),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: AppColors.bgLight,
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                        color: AppColors.surfaceBorder),
                                  ),
                                  child: Text(
                                    q,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.navy,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ))
                          .toList(),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],

                // Input
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border(
                        top: BorderSide(color: AppColors.surfaceBorder)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _ctrl,
                          onSubmitted: (_) => _send(),
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textPrimary,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Ask something...',
                            hintStyle: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textMuted,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                  color: AppColors.surfaceBorder),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                  color: AppColors.surfaceBorder),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide:
                                  const BorderSide(color: AppColors.orange),
                            ),
                            filled: true,
                            fillColor: AppColors.bgLight,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () => _send(),
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: AppColors.orange,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.send_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── SUB WIDGETS ───────────────────────────────────────────────────────────────

class _ChatMessage {
  const _ChatMessage({required this.text, required this.isMe});
  final String text;
  final bool isMe;
}

class _AiBubble extends StatelessWidget {
  const _AiBubble({required this.text, required this.isMe});
  final String text;
  final bool isMe;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment:
            isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMe) ...[
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: AppColors.orange,
                borderRadius: BorderRadius.circular(6),
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.smart_toy_outlined,
                color: Colors.white,
                size: 14,
              ),
            ),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: isMe ? AppColors.navy : AppColors.bgLight,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(10),
                  topRight: const Radius.circular(10),
                  bottomLeft: Radius.circular(isMe ? 10 : 2),
                  bottomRight: Radius.circular(isMe ? 2 : 10),
                ),
                border: isMe
                    ? null
                    : Border.all(color: AppColors.surfaceBorder),
              ),
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 12,
                  color: isMe ? Colors.white : AppColors.textPrimary,
                  height: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TypingIndicator extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: AppColors.orange,
              borderRadius: BorderRadius.circular(6),
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.smart_toy_outlined,
              color: Colors.white,
              size: 14,
            ),
          ),
          const SizedBox(width: 6),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.bgLight,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.surfaceBorder),
            ),
            child: Row(
              children: [
                _Dot(delay: 0),
                const SizedBox(width: 4),
                _Dot(delay: 150),
                const SizedBox(width: 4),
                _Dot(delay: 300),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Dot extends StatefulWidget {
  const _Dot({required this.delay});
  final int delay;

  @override
  State<_Dot> createState() => _DotState();
}

class _DotState extends State<_Dot> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    Future.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) _ctrl.repeat(reverse: true);
    });
    _anim = Tween(begin: 0.4, end: 1.0).animate(_ctrl);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _anim,
      child: Container(
        width: 6,
        height: 6,
        decoration: const BoxDecoration(
          color: AppColors.textMuted,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}