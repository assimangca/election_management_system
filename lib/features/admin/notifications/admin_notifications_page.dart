import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_card.dart';
import '../../../services/supabase_service.dart';

class AdminNotificationsPage extends StatefulWidget {
  const AdminNotificationsPage({super.key});

  @override
  State<AdminNotificationsPage> createState() => _AdminNotificationsPageState();
}

class _AdminNotificationsPageState extends State<AdminNotificationsPage> {
  final _titleCtrl = TextEditingController();
  final _msgCtrl = TextEditingController();
  final Set<String> _selected = {'All Voters'};
  bool _sending = false;
  bool _sent = false;
  List<Map<String, dynamic>> _notifications = [];
  bool _loading = true;

  final List<String> _chips = ['All Voters', 'Active', 'Pending', 'Lahug', 'Talamban', 'Mabolo'];

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    try {
      final data = await SupabaseService.getNotifications();
      setState(() { _notifications = data; _loading = false; });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  Future<void> _send() async {
    if (_titleCtrl.text.trim().isEmpty || _msgCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in both Title and Message.'),
          backgroundColor: Colors.redAccent,
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }
    setState(() => _sending = true);
    try {
      await SupabaseService.sendNotification(
        title: _titleCtrl.text.trim(),
        message: _msgCtrl.text.trim(),
        recipients: _selected.join(', '),
      );
      _titleCtrl.clear();
      _msgCtrl.clear();
      setState(() { _sent = true; _sending = false; });
      await _loadNotifications();
      await Future.delayed(const Duration(seconds: 3));
      if (mounted) setState(() => _sent = false);
    } catch (e) {
      setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: AppCard(
              header: const Text('Compose Notification',
                style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.navy, fontSize: 14)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Recipients', style: AppTextStyles.formLabel),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8, runSpacing: 8,
                    children: _chips.map((c) {
                      final sel = _selected.contains(c);
                      return GestureDetector(
                        onTap: () => setState(() => sel ? _selected.remove(c) : _selected.add(c)),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: sel ? AppColors.orange : AppColors.navy,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(c,
                            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  Text('Notification Title', style: AppTextStyles.formLabel),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _titleCtrl,
                    decoration: InputDecoration(
                      hintText: 'e.g. Upcoming Barangay Elections',
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: AppColors.surfaceBorder, width: 1.5)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: AppColors.surfaceBorder, width: 1.5)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: AppColors.orange, width: 1.5)),
                      filled: true, fillColor: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('Message', style: AppTextStyles.formLabel),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _msgCtrl,
                    maxLines: 5,
                    decoration: InputDecoration(
                      hintText: 'Type your message here...',
                      alignLabelWithHint: true,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: AppColors.surfaceBorder, width: 1.5)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: AppColors.surfaceBorder, width: 1.5)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: AppColors.orange, width: 1.5)),
                      filled: true, fillColor: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (_sent)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.badgeGreenBg,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.check_circle, color: AppColors.success, size: 16),
                          SizedBox(width: 8),
                          Text('Notification sent successfully!',
                            style: TextStyle(color: AppColors.badgeGreenFg, fontSize: 13, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    )
                  else
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _sending ? null : _send,
                        icon: _sending
                          ? const SizedBox(width: 16, height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : const Icon(Icons.send, size: 16),
                        label: Text(_sending ? 'Sending...' : 'Send Notification'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.orange,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          elevation: 0,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 20),

          Expanded(
            child: AppCard(
              header: const Text('Recent Notifications',
                style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.navy, fontSize: 14)),
              child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _notifications.isEmpty
                  ? const Text('No notifications yet.',
                      style: TextStyle(color: AppColors.textMuted, fontSize: 13))
                  : Column(
                      children: _notifications.take(10).map((n) => _NotifItem(
                        title: n['title'] ?? '',
                        time: _timeAgo(n['created_at']),
                        recipients: n['recipients'] ?? 'All Voters',
                      )).toList(),
                    ),
            ),
          ),
        ],
      ),
    );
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
}

class _NotifItem extends StatelessWidget {
  const _NotifItem({required this.title, required this.time, required this.recipients});
  final String title, time, recipients;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.surfaceBorder)),
      ),
      child: Row(
        children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              color: AppColors.orangeGlow,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.notifications_outlined, size: 18, color: AppColors.orange),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.tableCellBold),
                Text('$recipients • $time', style: AppTextStyles.tableCellMuted),
              ],
            ),
          ),
        ],
      ),
    );
  }
}