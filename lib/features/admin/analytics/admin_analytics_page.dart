import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/stat_card.dart';
import '../../../services/supabase_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AdminAnalyticsPage extends StatefulWidget {
  const AdminAnalyticsPage({super.key});

  @override
  State<AdminAnalyticsPage> createState() => _AdminAnalyticsPageState();
}

class _AdminAnalyticsPageState extends State<AdminAnalyticsPage> {
  final _db = Supabase.instance.client;

  bool _loading = true;
  int _total = 0, _active = 0, _pending = 0, _inactive = 0;
  Map<String, int> _byBarangay = {};

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    try {
      final stats = await SupabaseService.getDashboardStats();
      final voters = await _db.from('voters').select('barangay, status');

      final Map<String, int> barangayMap = {};
      for (final v in (voters as List)) {
        final b = v['barangay'] as String? ?? 'Unknown';
        barangayMap[b] = (barangayMap[b] ?? 0) + 1;
      }

      // Sort by count descending
      final sorted = Map.fromEntries(
        barangayMap.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value)),
      );

      setState(() {
        _total    = stats['total']    ?? 0;
        _active   = stats['active']   ?? 0;
        _pending  = stats['pending']  ?? 0;
        _inactive = stats['inactive'] ?? 0;
        _byBarangay = sorted;
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    final verifiedPct = _total > 0
        ? '${(_active / _total * 100).toStringAsFixed(1)}% verified'
        : '0% verified';

    final maxBarangay = _byBarangay.values.isEmpty
        ? 1
        : _byBarangay.values.reduce((a, b) => a > b ? a : b);

    final barangayColors = [
      AppColors.orange,
      AppColors.navy,
      AppColors.info,
      AppColors.warning,
      AppColors.success,
      AppColors.danger,
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: StatCard(
                label: 'Total Registered',
                value: _total.toString(),
                icon: '👥',
                delta: '$_total voters',
                deltaUp: true,
              )),
              const SizedBox(width: 16),
              Expanded(child: StatCard(
                label: 'Active Voters',
                value: _active.toString(),
                icon: '✅',
                delta: verifiedPct,
                deltaUp: true,
              )),
              const SizedBox(width: 16),
              Expanded(child: StatCard(
                label: 'Pending',
                value: _pending.toString(),
                icon: '⏳',
                delta: 'Awaiting review',
                deltaUp: false,
              )),
              const SizedBox(width: 16),
              Expanded(child: StatCard(
                label: 'Barangays',
                value: _byBarangay.keys.length.toString(),
                icon: '📍',
                delta: 'All active',
                deltaUp: true,
              )),
            ],
          ),
          const SizedBox(height: 28),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: AppCard(
                  header: const Text('Voters by Barangay',
                      style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.navy,
                          fontSize: 14)),
                  child: _byBarangay.isEmpty
                      ? const Text('No voter data yet.',
                          style: TextStyle(
                              color: AppColors.textMuted, fontSize: 13))
                      : Column(
                          children: _byBarangay.entries
                              .toList()
                              .asMap()
                              .entries
                              .map((entry) {
                            final idx = entry.key;
                            final b = entry.value;
                            return _BarRow(
                              label: b.key,
                              pct: b.value / maxBarangay,
                              count: b.value.toString(),
                              color: barangayColors[idx % barangayColors.length],
                            );
                          }).toList(),
                        ),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: AppCard(
                  header: const Text('Status Breakdown',
                      style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.navy,
                          fontSize: 14)),
                  child: _total == 0
                      ? const Text('No voter data yet.',
                          style: TextStyle(
                              color: AppColors.textMuted, fontSize: 13))
                      : Column(
                          children: [
                            _BarRow(
                              label: 'Active',
                              pct: _total > 0 ? _active / _total : 0,
                              count: _active.toString(),
                              color: AppColors.success,
                            ),
                            _BarRow(
                              label: 'Pending',
                              pct: _total > 0 ? _pending / _total : 0,
                              count: _pending.toString(),
                              color: AppColors.warning,
                            ),
                            _BarRow(
                              label: 'Inactive',
                              pct: _total > 0 ? _inactive / _total : 0,
                              count: _inactive.toString(),
                              color: AppColors.danger,
                            ),
                          ],
                        ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BarRow extends StatelessWidget {
  const _BarRow(
      {required this.label,
      required this.pct,
      required this.count,
      required this.color});
  final String label, count;
  final double pct;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          SizedBox(
              width: 80,
              child: Text(label,
                  style: AppTextStyles.bodySm, textAlign: TextAlign.right)),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              height: 10,
              decoration: BoxDecoration(
                  color: AppColors.bgLight,
                  borderRadius: BorderRadius.circular(999)),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: pct.clamp(0.0, 1.0),
                child: Container(
                    decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(999))),
              ),
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
              width: 48,
              child: Text(count, style: AppTextStyles.tableCellBold)),
        ],
      ),
    );
  }
}