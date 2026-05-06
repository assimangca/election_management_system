import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_card.dart';
import '../../../providers/auth_provider.dart';
import '../../../services/supabase_service.dart';

class VoterQrPage extends StatefulWidget {
  const VoterQrPage({super.key, required this.onNavigate});
  final void Function(String) onNavigate;

  @override
  State<VoterQrPage> createState() => _VoterQrPageState();
}

class _VoterQrPageState extends State<VoterQrPage> {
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

    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_loading)
            const Center(child: CircularProgressIndicator())
          else if (_voterData == null)
            _NotRegisteredView(onNavigate: widget.onNavigate)
          else
            _QrView(
              voterData: _voterData!,
              userName: user?.name ?? 'Voter',
            ),
        ],
      ),
    );
  }
}

// ── QR VIEW ───────────────────────────────────────────────────────────────────

class _QrView extends StatelessWidget {
  const _QrView({required this.voterData, required this.userName});
  final Map<String, dynamic> voterData;
  final String userName;

  String get _qrData {
    final id = (voterData['id'] as String).substring(0, 8).toUpperCase();
    return 'VOTER:$id|NAME:$userName|BARANGAY:${voterData['barangay'] ?? ''}|STATUS:${voterData['status'] ?? ''}';
  }

  String get _voterId =>
      (voterData['id'] as String).substring(0, 8).toUpperCase();

  @override
  Widget build(BuildContext context) {
    final status = voterData['status'] ?? 'Pending';
    final isActive = status == 'Active';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // QR Card
        Expanded(
          child: AppCard(
            child: Column(
              children: [
                // Header
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.navy, AppColors.navyMid],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'REPUBLIC OF THE PHILIPPINES',
                        style: TextStyle(
                          color: AppColors.white60,
                          fontSize: 10,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'OFFICIAL VOTER ID',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        voterData['barangay'] ?? '',
                        style: const TextStyle(
                          color: AppColors.orangeLight,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                // QR Code
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.surfaceBorder,
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.06),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: QrImageView(
                    data: _qrData,
                    version: QrVersions.auto,
                    size: 200,
                    backgroundColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 20),

                // Voter ID
                Text(
                  'VTR-$_voterId',
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.navy,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  userName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  voterData['barangay'] ?? '',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 16),

                // Status badge
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: isActive
                        ? const Color(0xFFDCFCE7)
                        : const Color(0xFFFEF9C3),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: isActive
                          ? AppColors.success
                          : AppColors.warning,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isActive
                            ? Icons.verified
                            : Icons.hourglass_empty,
                        size: 16,
                        color: isActive
                            ? AppColors.success
                            : AppColors.warning,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        isActive
                            ? 'Verified Voter'
                            : 'Pending Verification',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: isActive
                              ? AppColors.success
                              : AppColors.warning,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                const Text(
                  'Present this QR code at the polling station\nfor identity verification.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 24),

        // Info panel
        SizedBox(
          width: 280,
          child: Column(
            children: [
              AppCard(
                header: const Text(
                  'Voter Details',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy,
                    fontSize: 14,
                  ),
                ),
                child: Column(
                  children: [
                    _DetailRow(
                      label: 'Voter ID',
                      value: 'VTR-$_voterId',
                    ),
                    _DetailRow(
                      label: 'Full Name',
                      value: userName,
                    ),
                    _DetailRow(
                      label: 'Barangay',
                      value: voterData['barangay'] ?? '—',
                    ),
                    _DetailRow(
                      label: 'Status',
                      value: status,
                    ),
                    _DetailRow(
                      label: 'Registered',
                      value: ((voterData['reg_date'] ?? '') as String)
                                  .length >=
                              10
                          ? (voterData['reg_date'] as String)
                              .substring(0, 10)
                          : '—',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              AppCard(
                header: const Text(
                  'How to use',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy,
                    fontSize: 14,
                  ),
                ),
                child: Column(
                  children: const [
                    _HowToItem(
                      step: '1',
                      text: 'Go to your assigned polling station on election day.',
                    ),
                    SizedBox(height: 12),
                    _HowToItem(
                      step: '2',
                      text: 'Present this QR code to the election officer.',
                    ),
                    SizedBox(height: 12),
                    _HowToItem(
                      step: '3',
                      text: 'Wait for verification and receive your ballot.',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ── NOT REGISTERED ────────────────────────────────────────────────────────────

class _NotRegisteredView extends StatelessWidget {
  const _NotRegisteredView({required this.onNavigate});
  final void Function(String) onNavigate;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AppCard(
        child: Column(
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.orangeGlow,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.qr_code_outlined,
                color: AppColors.orange,
                size: 36,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'No QR Code Yet',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'You need to complete your voter registration\nbefore a QR code is generated.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => onNavigate('registration'),
              icon: const Icon(Icons.how_to_reg_outlined, size: 16),
              label: const Text('Register Now'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.orange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                    horizontal: 24, vertical: 12),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── HELPERS ───────────────────────────────────────────────────────────────────

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});
  final String label, value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textMuted,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HowToItem extends StatelessWidget {
  const _HowToItem({required this.step, required this.text});
  final String step, text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: AppColors.navy,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Text(
            step,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textPrimary,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }
}