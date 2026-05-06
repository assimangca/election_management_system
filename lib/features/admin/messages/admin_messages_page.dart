import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_avatar.dart';

class AdminMessagesPage extends StatefulWidget {
  const AdminMessagesPage({super.key});

  @override
  State<AdminMessagesPage> createState() => _AdminMessagesPageState();
}

class _AdminMessagesPageState extends State<AdminMessagesPage> {
  final _db = Supabase.instance.client;
  final _ctrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  List<Map<String, dynamic>> _conversations = [];
  List<Map<String, dynamic>> _messages = [];
  Map<String, dynamic>? _selectedConvo;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadConversations();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadConversations() async {
    try {
      // Get all messages sent to admin, grouped by sender
      final response = await _db
          .from('messages')
          .select('sender_id, text, created_at, profiles!messages_sender_id_fkey(name)')
          .eq('receiver_id', 'admin')
          .order('created_at', ascending: false);

      // Group by sender_id, keep only latest message per sender
      final Map<String, Map<String, dynamic>> grouped = {};
      for (final msg in (response as List)) {
        final sid = msg['sender_id'] as String;
        if (!grouped.containsKey(sid)) {
          grouped[sid] = {
            'sender_id': sid,
            'name': msg['profiles']?['name'] ?? 'Unknown',
            'preview': msg['text'] ?? '',
            'created_at': msg['created_at'],
          };
        }
      }

      setState(() {
        _conversations = grouped.values.toList();
        _loading = false;
        if (_conversations.isNotEmpty) {
          _selectConvo(_conversations.first);
        }
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  Future<void> _selectConvo(Map<String, dynamic> convo) async {
    setState(() {
      _selectedConvo = convo;
      _messages = [];
    });

    try {
      final senderId = convo['sender_id'];
      final response = await _db
          .from('messages')
          .select()
          .or('sender_id.eq.$senderId,receiver_id.eq.$senderId')
          .order('created_at', ascending: true);

      setState(() => _messages = List<Map<String, dynamic>>.from(response));
      _scrollToBottom();
    } catch (_) {}
  }

  Future<void> _sendReply() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty || _selectedConvo == null) return;

    final receiverId = _selectedConvo!['sender_id'];
    _ctrl.clear();

    setState(() {
      _messages.add({
        'sender_id': 'admin',
        'receiver_id': receiverId,
        'text': text,
        'created_at': DateTime.now().toIso8601String(),
      });
    });
    _scrollToBottom();

    try {
      await _db.from('messages').insert({
        'sender_id': 'admin',
        'receiver_id': receiverId,
        'text': text,
      });
      await _loadConversations();
    } catch (_) {}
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

  String _timeAgo(String? raw) {
    if (raw == null) return '';
    final dt = DateTime.tryParse(raw);
    if (dt == null) return '';
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Row(
        children: [
          // ── INBOX ──
          SizedBox(
            width: 280,
            child: AppCard(
              padding: EdgeInsets.zero,
              header: const Text('Inbox',
                  style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                      fontSize: 14)),
              child: _loading
                  ? const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: CircularProgressIndicator()))
                  : _conversations.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.all(24),
                          child: Text('No messages yet.',
                              style: TextStyle(
                                  color: AppColors.textMuted, fontSize: 13)))
                      : Column(
                          children: _conversations.map((c) {
                            final isSelected =
                                _selectedConvo?['sender_id'] == c['sender_id'];
                            return GestureDetector(
                              onTap: () => _selectConvo(c),
                              child: Container(
                                padding: const EdgeInsets.all(14),
                                color: isSelected
                                    ? AppColors.bgLight
                                    : Colors.transparent,
                                child: Row(
                                  children: [
                                    AppAvatar(
                                        initials: AppAvatar.initialsFrom(
                                            c['name'])),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(c['name'],
                                              style: const TextStyle(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w600,
                                                  color: AppColors.navy)),
                                          Text(c['preview'],
                                              style:
                                                  AppTextStyles.tableCellMuted,
                                              overflow: TextOverflow.ellipsis),
                                        ],
                                      ),
                                    ),
                                    Text(_timeAgo(c['created_at']),
                                        style: AppTextStyles.tableCellMuted),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
            ),
          ),
          const SizedBox(width: 20),

          // ── CHAT AREA ──
          Expanded(
            child: _selectedConvo == null
                ? AppCard(
                    child: const Center(
                      child: Text('Select a conversation',
                          style: TextStyle(
                              color: AppColors.textMuted, fontSize: 14)),
                    ),
                  )
                : AppCard(
                    padding: EdgeInsets.zero,
                    header: Row(
                      children: [
                        AppAvatar(
                            initials: AppAvatar.initialsFrom(
                                _selectedConvo!['name'])),
                        const SizedBox(width: 10),
                        Text(_selectedConvo!['name'],
                            style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.navy,
                                fontSize: 14)),
                      ],
                    ),
                    child: Column(
                      children: [
                        SizedBox(
                          height: 318,
                          child: _messages.isEmpty
                              ? const Center(
                                  child: Text('No messages',
                                      style: TextStyle(
                                          color: AppColors.textMuted)))
                              : ListView.builder(
                                  controller: _scrollCtrl,
                                  padding: const EdgeInsets.all(16),
                                  itemCount: _messages.length,
                                  itemBuilder: (_, i) {
                                    final m = _messages[i];
                                    final isAdmin =
                                        m['sender_id'] == 'admin';
                                    return Align(
                                      alignment: isAdmin
                                          ? Alignment.centerRight
                                          : Alignment.centerLeft,
                                      child: Container(
                                        margin:
                                            const EdgeInsets.only(bottom: 10),
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 14, vertical: 10),
                                        constraints: const BoxConstraints(
                                            maxWidth: 400),
                                        decoration: BoxDecoration(
                                          color: isAdmin
                                              ? AppColors.navy
                                              : AppColors.bgLight,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: Text(m['text'] ?? '',
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: isAdmin
                                                  ? Colors.white
                                                  : AppColors.textPrimary,
                                            )),
                                      ),
                                    );
                                  },
                                ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: const BoxDecoration(
                            border: Border(
                                top: BorderSide(
                                    color: AppColors.surfaceBorder)),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _ctrl,
                                  style: AppTextStyles.tableCell,
                                  onSubmitted: (_) => _sendReply(),
                                  decoration: InputDecoration(
                                    hintText: 'Type a reply...',
                                    contentPadding:
                                        const EdgeInsets.symmetric(
                                            horizontal: 14, vertical: 10),
                                    border: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(8),
                                        borderSide: const BorderSide(
                                            color: AppColors.surfaceBorder,
                                            width: 1.5)),
                                    enabledBorder: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(8),
                                        borderSide: const BorderSide(
                                            color: AppColors.surfaceBorder,
                                            width: 1.5)),
                                    focusedBorder: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(8),
                                        borderSide: const BorderSide(
                                            color: AppColors.orange,
                                            width: 1.5)),
                                    filled: true,
                                    fillColor: Colors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton(
                                onPressed: _sendReply,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.orange,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 20, vertical: 14),
                                  shape: RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadius.circular(8)),
                                  elevation: 0,
                                ),
                                child: const Text('Send',
                                    style: TextStyle(
                                        fontWeight: FontWeight.w700)),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}