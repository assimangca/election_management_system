import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/stat_card.dart';
import '../../../core/widgets/app_badge.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../services/supabase_service.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key, required this.onNavigate});
  final void Function(String) onNavigate;

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  Map<String, int> _stats = {'total': 0, 'active': 0, 'inactive': 0, 'pending': 0};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    try {
      final stats = await SupabaseService.getDashboardStats();
      setState(() { _stats = stats; _loading = false; });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _loading
            ? const SizedBox(height: 100, child: Center(child: CircularProgressIndicator()))
            : Row(
                children: [
                  Expanded(child: StatCard(label: 'Total Voters',         value: '${_stats['total']}',    icon: '👥', delta: 'All registered',   deltaUp: true)),
                  const SizedBox(width: 16),
                  Expanded(child: StatCard(label: 'Active Voters',        value: '${_stats['active']}',   icon: '✅', delta: 'Verified voters',   deltaUp: true)),
                  const SizedBox(width: 16),
                  Expanded(child: StatCard(label: 'Inactive Voters',      value: '${_stats['inactive']}', icon: '⏸️', delta: 'Inactive accounts', deltaUp: false)),
                  const SizedBox(width: 16),
                  Expanded(child: StatCard(label: 'Pending Verification', value: '${_stats['pending']}',  icon: '⏳', delta: 'Needs review',      deltaUp: true)),
                ],
              ),
          const SizedBox(height: 28),

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Recent Registrations', style: AppTextStyles.sectionTitle),
                    const SizedBox(height: 12),
                    AppCard(padding: EdgeInsets.zero, child: _RecentTable()),
                  ],
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Voter Distribution', style: AppTextStyles.sectionTitle),
                    const SizedBox(height: 12),
                    AppCard(child: _BarChart(stats: _stats)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),

          Text('Quick Actions', style: AppTextStyles.sectionTitle),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _QuickAction(icon: '📣', title: 'Send Notification',     desc: 'Broadcast election announcements',              onTap: () => widget.onNavigate('notifications'))),
              const SizedBox(width: 16),
              Expanded(child: _QuickAction(icon: '✅', title: 'Verify Registrations',  desc: '${_stats['pending']} registrations pending',    onTap: () => widget.onNavigate('voters'))),
              const SizedBox(width: 16),
              Expanded(child: _QuickAction(icon: '💬', title: 'Read Messages',         desc: 'View voter messages',                           onTap: () => widget.onNavigate('messages'))),
            ],
          ),
        ],
      ),
    );
  }
}

// ── RECENT TABLE ─────────────────────────────────────────
class _RecentTable extends StatefulWidget {
  @override
  State<_RecentTable> createState() => _RecentTableState();
}

class _RecentTableState extends State<_RecentTable> {
  List<dynamic> _voters = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final voters = await SupabaseService.getVoters();
      setState(() { _voters = voters.take(5).toList(); _loading = false; });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()));
    if (_voters.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Text('No registrations yet.', style: TextStyle(color: AppColors.textMuted)),
      );
    }
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.surfaceBorder, width: 2))),
          child: Row(
            children: ['Voter', 'Barangay', 'Status', 'Action']
              .map((h) => Expanded(child: Text(h, style: AppTextStyles.tableHeader)))
              .toList(),
          ),
        ),
        ..._voters.map((v) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.surfaceBorder))),
          child: Row(
            children: [
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(v.name, style: AppTextStyles.tableCellBold),
                  Text(v.id.length > 8 ? v.id.substring(0, 8) : v.id, style: AppTextStyles.tableCellMuted),
                ],
              )),
              Expanded(child: Text(v.barangay, style: AppTextStyles.tableCell)),
              Expanded(child: AppBadge(label: v.status, variant: AppBadge.fromStatus(v.status))),
              Expanded(child: v.status == 'Pending'
                ? _VerifyBtn(voterId: v.id, onDone: _load)
                : const Text('-', style: TextStyle(color: AppColors.textMuted))),
            ],
          ),
        )),
      ],
    );
  }
}

class _VerifyBtn extends StatefulWidget {
  const _VerifyBtn({required this.voterId, required this.onDone});
  final String voterId;
  final VoidCallback onDone;

  @override
  State<_VerifyBtn> createState() => _VerifyBtnState();
}

class _VerifyBtnState extends State<_VerifyBtn> {
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    if (_loading) return const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2));
    return GestureDetector(
      onTap: () async {
        setState(() => _loading = true);
        await SupabaseService.updateVoterStatus(widget.voterId, 'Active');
        widget.onDone();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: AppColors.navy, borderRadius: BorderRadius.circular(6)),
        child: const Text('Verify', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
      ),
    );
  }
}

// ── BAR CHART ────────────────────────────────────────────
class _BarChart extends StatelessWidget {
  const _BarChart({required this.stats});
  final Map<String, int> stats;

  @override
  Widget build(BuildContext context) {
    final total = stats['total'] == 0 ? 1 : stats['total']!;
    final data = [
      {'label': 'Active',   'value': (stats['active']!   / total), 'count': '${stats['active']}',   'color': AppColors.orange},
      {'label': 'Pending',  'value': (stats['pending']!  / total), 'count': '${stats['pending']}',  'color': AppColors.warning},
      {'label': 'Inactive', 'value': (stats['inactive']! / total), 'count': '${stats['inactive']}', 'color': AppColors.danger},
    ];

    return Column(
      children: [
        ...data.map((d) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            children: [
              SizedBox(width: 72, child: Text(d['label'] as String, style: AppTextStyles.bodySm, textAlign: TextAlign.right)),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  height: 10,
                  decoration: BoxDecoration(color: AppColors.bgLight, borderRadius: BorderRadius.circular(999)),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: (d['value'] as double).clamp(0.0, 1.0),
                    child: Container(
                      decoration: BoxDecoration(color: d['color'] as Color, borderRadius: BorderRadius.circular(999)),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(width: 40, child: Text(d['count'] as String, style: AppTextStyles.tableCellBold)),
            ],
          ),
        )),
        const Divider(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Verification Completion', style: AppTextStyles.bodySm),
            Text(total <= 1 ? '0%' : '${((stats['active']! / total) * 100).toStringAsFixed(1)}%',
              style: AppTextStyles.tableCellBold),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          height: 12,
          decoration: BoxDecoration(color: AppColors.bgLight, borderRadius: BorderRadius.circular(999)),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: (stats['active']! / total).clamp(0.0, 1.0),
            child: Container(
              decoration: BoxDecoration(color: AppColors.orange, borderRadius: BorderRadius.circular(999)),
            ),
          ),
        ),
      ],
    );
  }
}

// ── QUICK ACTION ─────────────────────────────────────────
class _QuickAction extends StatefulWidget {
  const _QuickAction({required this.icon, required this.title, required this.desc, required this.onTap});
  final String icon, title, desc;
  final VoidCallback onTap;

  @override
  State<_QuickAction> createState() => _QuickActionState();
}

class _QuickActionState extends State<_QuickAction> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _hovered ? AppColors.orange : AppColors.surfaceBorder,
              width: 1.5,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.icon, style: const TextStyle(fontSize: 28)),
              const SizedBox(height: 8),
              Text(widget.title, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.navy, fontSize: 14)),
              const SizedBox(height: 4),
              Text(widget.desc, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
            ],
          ),
        ),
      ),
    );
  }
}