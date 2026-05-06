import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_badge.dart';
import '../../../providers/auth_provider.dart';
import '../../../services/supabase_service.dart';

class VoterProfilePage extends StatefulWidget {
  const VoterProfilePage({super.key, required this.onNavigate});
  final void Function(String) onNavigate;

  @override
  State<VoterProfilePage> createState() => _VoterProfilePageState();
}

class _VoterProfilePageState extends State<VoterProfilePage> {
  Map<String, dynamic>? _voterData;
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
      setState(() {
        _voterData = voter;
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final initials = _initials(user?.name ?? 'V');

    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Left: Profile Card ────────────────────────────────
          SizedBox(
            width: 280,
            child: AppCard(
              child: Column(
                children: [
                  // Avatar
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.navy, AppColors.navyMid],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.orange,
                        width: 3,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      initials,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    user?.name ?? 'Voter',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user?.email ?? '',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textMuted,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 14),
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
                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 16),

                  // Quick stats
                  _ProfileStat(
                    icon: Icons.badge_outlined,
                    label: 'Voter ID',
                    value: _voterData != null
                        ? 'VTR-${(_voterData!['id'] as String).substring(0, 8).toUpperCase()}'
                        : 'Not assigned',
                  ),
                  const SizedBox(height: 12),
                  _ProfileStat(
                    icon: Icons.location_on_outlined,
                    label: 'Barangay',
                    value: _voterData?['barangay'] ?? '—',
                  ),
                  const SizedBox(height: 12),
                  _ProfileStat(
                    icon: Icons.calendar_today_outlined,
                    label: 'Registered',
                    value: _voterData != null
                        ? ((_voterData!['reg_date'] ?? '') as String)
                                    .length >=
                                10
                            ? (_voterData!['reg_date'] as String)
                                .substring(0, 10)
                            : '—'
                        : '—',
                  ),
                  const SizedBox(height: 24),

                  // Logout button
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        context.read<AuthProvider>().logout();
                      },
                      icon: const Icon(Icons.logout, size: 16),
                      label: const Text('Sign Out'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.danger,
                        side: const BorderSide(color: AppColors.danger),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 24),

          // ── Right: Details ────────────────────────────────────
          Expanded(
            child: Column(
              children: [
                // Personal Info
                AppCard(
                  header: Row(
                    children: const [
                      Icon(Icons.person_outline,
                          color: AppColors.navy, size: 18),
                      SizedBox(width: 8),
                      Text(
                        'Personal Information',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.navy,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  child: _voterData == null
                      ? _NotRegisteredPrompt(
                          onNavigate: widget.onNavigate)
                      : Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: _InfoField(
                                    label: 'Full Name',
                                    value: user?.name ?? '—',
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: _InfoField(
                                    label: 'Email',
                                    value: user?.email ?? '—',
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: _InfoField(
                                    label: 'Date of Birth',
                                    value: _voterData?['dob'] ?? '—',
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: _InfoField(
                                    label: 'Gender',
                                    value:
                                        _voterData?['gender'] ?? '—',
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: _InfoField(
                                    label: 'Phone',
                                    value:
                                        _voterData?['phone'] ?? '—',
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: _InfoField(
                                    label: 'Status',
                                    value:
                                        _voterData?['status'] ?? '—',
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                ),
                const SizedBox(height: 20),

                // Address Info
                AppCard(
                  header: Row(
                    children: const [
                      Icon(Icons.location_on_outlined,
                          color: AppColors.navy, size: 18),
                      SizedBox(width: 8),
                      Text(
                        'Address Information',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.navy,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  child: _voterData == null
                      ? _NotRegisteredPrompt(
                          onNavigate: widget.onNavigate)
                      : Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: _InfoField(
                                    label: 'Barangay',
                                    value:
                                        _voterData?['barangay'] ?? '—',
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: _InfoField(
                                    label: 'Address',
                                    value:
                                        _voterData?['address'] ?? '—',
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                ),
                const SizedBox(height: 20),

                // Account Security
                AppCard(
                  header: Row(
                    children: const [
                      Icon(Icons.security_outlined,
                          color: AppColors.navy, size: 18),
                      SizedBox(width: 8),
                      Text(
                        'Account Security',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.navy,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _InfoField(
                          label: 'Account Role',
                          value: 'Voter',
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _InfoField(
                          label: 'Password',
                          value: '••••••••',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : 'V';
  }
}

// ── HELPERS ───────────────────────────────────────────────────────────────────

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label, value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.orange),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTextStyles.statLabel),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InfoField extends StatelessWidget {
  const _InfoField({required this.label, required this.value});
  final String label, value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.statLabel),
        const SizedBox(height: 4),
        Container(
          width: double.infinity,
          padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            color: AppColors.bgLight,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.surfaceBorder),
          ),
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

class _NotRegisteredPrompt extends StatelessWidget {
  const _NotRegisteredPrompt({required this.onNavigate});
  final void Function(String) onNavigate;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.info_outline,
            color: AppColors.textMuted, size: 16),
        const SizedBox(width: 8),
        const Expanded(
          child: Text(
            'No registration data yet.',
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 13,
            ),
          ),
        ),
        TextButton(
          onPressed: () => onNavigate('registration'),
          child: const Text(
            'Register Now →',
            style: TextStyle(
              color: AppColors.orange,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }
}