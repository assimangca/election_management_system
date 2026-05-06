import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_badge.dart';
import '../../../providers/auth_provider.dart';
import '../../../services/supabase_service.dart';

class VoterDashboardPage extends StatefulWidget {
  const VoterDashboardPage({super.key, required this.onNavigate});
  final void Function(String) onNavigate;

  @override
  State<VoterDashboardPage> createState() => _VoterDashboardPageState();
}

class _VoterDashboardPageState extends State<VoterDashboardPage> {
  Map<String, dynamic>? _voterData;
  List<Map<String, dynamic>> _notifications = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final userId = context.read<AuthProvider>().currentUser?.id;
    if (userId == null) return;
    try {
      final voter = await SupabaseService.getVoterByUserId(userId);
      final notifs = await SupabaseService.getNotifications();
      setState(() {
        _voterData = voter;
        _notifications = notifs.take(3).toList();
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
    }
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
    final user = context.watch<AuthProvider>().currentUser;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Welcome Banner ──────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.navy, AppColors.navyMid],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Welcome back,',
                        style: TextStyle(
                          color: AppColors.white60,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user?.name ?? 'Voter',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (_loading)
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      else
                        AppBadge(
                          label: _voterData == null
                              ? 'NOT REGISTERED'
                              : (_voterData!['status'] ?? 'Pending')
                                  .toString()
                                  .toUpperCase(),
                          variant: _voterData == null
                              ? BadgeVariant.gray
                              : AppBadge.fromStatus(
                                  _voterData!['status'] ?? 'Pending'),
                        ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.white10,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.how_to_vote_outlined,
                    color: AppColors.orangeLight,
                    size: 44,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // ── Info Cards ──────────────────────────────────────────
          Row(
            children: [
              Expanded(
                child: _InfoCard(
                  icon: Icons.badge_outlined,
                  label: 'Voter ID',
                  value: _voterData != null
                      ? (_voterData!['id'] as String)
                          .substring(0, 8)
                          .toUpperCase()
                      : 'Not registered',
                  color: AppColors.orange,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _InfoCard(
                  icon: Icons.location_on_outlined,
                  label: 'Barangay',
                  value: _voterData?['barangay'] ?? '—',
                  color: AppColors.info,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _InfoCard(
                  icon: Icons.calendar_today_outlined,
                  label: 'Registered',
                  value: _voterData != null
                      ? ((_voterData!['reg_date'] ?? '') as String).length >= 10
                          ? (_voterData!['reg_date'] as String).substring(0, 10)
                          : '—'
                      : '—',
                  color: AppColors.success,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _InfoCard(
                  icon: Icons.verified_outlined,
                  label: 'Status',
                  value: _voterData?['status'] ?? 'Unregistered',
                  color: AppColors.navy,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // ── Middle Row ──────────────────────────────────────────
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Upcoming Elections
              Expanded(
                flex: 2,
                child: AppCard(
                  header: const Text(
                    'Upcoming Elections',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                      fontSize: 14,
                    ),
                  ),
                  child: Column(
                    children: [
                      _ElectionItem(
                        title: 'Barangay Elections 2025',
                        date: 'February 28, 2025',
                        type: 'Barangay',
                        daysLeft: 12,
                      ),
                      const SizedBox(height: 12),
                      _ElectionItem(
                        title: 'SK Elections 2025',
                        date: 'March 15, 2025',
                        type: 'Sangguniang Kabataan',
                        daysLeft: 27,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 20),

              // Quick Actions
              Expanded(
                child: AppCard(
                  header: const Text(
                    'Quick Actions',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                      fontSize: 14,
                    ),
                  ),
                  child: Column(
                    children: [
                      _QuickAction(
                        icon: Icons.qr_code,
                        label: 'View QR Code',
                        onTap: () => widget.onNavigate('qr'),
                      ),
                      const SizedBox(height: 10),
                      _QuickAction(
                        icon: Icons.how_to_reg_outlined,
                        label: _voterData == null
                            ? 'Register Now'
                            : 'My Registration',
                        onTap: () => widget.onNavigate('registration'),
                      ),
                      const SizedBox(height: 10),
                      _QuickAction(
                        icon: Icons.chat_bubble_outline,
                        label: 'Contact Office',
                        onTap: () => widget.onNavigate('messages'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // ── Announcements ───────────────────────────────────────
          AppCard(
            header: const Text(
              'Recent Announcements',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.navy,
                fontSize: 14,
              ),
            ),
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _notifications.isEmpty
                    ? const Text(
                        'No announcements yet.',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 13,
                        ),
                      )
                    : Column(
                        children: _notifications
                            .map((n) => _NotifItem(
                                  title: n['title'] ?? '',
                                  body: n['message'] ?? '',
                                  time: _timeAgo(n['created_at']),
                                ))
                            .toList(),
                      ),
          ),
        ],
      ),
    );
  }
}

// ── SUB WIDGETS ───────────────────────────────────────────────────────────────

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });
  final IconData icon;
  final String label, value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.surfaceBorder, width: 1.5),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTextStyles.statLabel),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: AppTextStyles.tableCellBold,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ElectionItem extends StatelessWidget {
  const _ElectionItem({
    required this.title,
    required this.date,
    required this.type,
    required this.daysLeft,
  });
  final String title, date, type;
  final int daysLeft;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgLight,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.surfaceBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.orange,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                '$daysLeft\ndays',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.tableCellBold),
                const SizedBox(height: 2),
                Text(type, style: AppTextStyles.tableCellMuted),
                Text(date, style: AppTextStyles.tableCellMuted),
              ],
            ),
          ),
          const AppBadge(label: 'Upcoming', variant: BadgeVariant.blue),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.bgLight,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.surfaceBorder),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: AppColors.orange),
            const SizedBox(width: 10),
            Text(label, style: AppTextStyles.tableCellBold),
            const Spacer(),
            const Icon(
              Icons.arrow_forward_ios,
              size: 12,
              color: AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}

class _NotifItem extends StatelessWidget {
  const _NotifItem({
    required this.title,
    required this.body,
    required this.time,
  });
  final String title, body, time;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.orangeGlow,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.campaign_outlined,
              color: AppColors.orange,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.tableCellBold),
                const SizedBox(height: 2),
                Text(body, style: AppTextStyles.bodySm),
                const SizedBox(height: 2),
                Text(time, style: AppTextStyles.tableCellMuted),
              ],
            ),
          ),
        ],
      ),
    );
  }
}