import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_badge.dart';
import '../../../core/widgets/app_card.dart';
import '../../../models/voter.dart';
import '../../../services/supabase_service.dart';

class AdminVotersPage extends StatefulWidget {
  const AdminVotersPage({super.key, required this.onNavigate});
  final void Function(String) onNavigate;

  @override
  State<AdminVotersPage> createState() => _AdminVotersPageState();
}

class _AdminVotersPageState extends State<AdminVotersPage> {
  String _search = '';
  String _filter = 'All';
  List<Voter> _voters = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadVoters();
  }

  Future<void> _loadVoters() async {
    setState(() => _loading = true);
    try {
      final voters = await SupabaseService.getVoters();
      setState(() { _voters = voters; _loading = false; });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  List<Voter> get _filtered => _voters.where((v) {
    final matchSearch = v.name.toLowerCase().contains(_search.toLowerCase()) ||
        v.id.toLowerCase().contains(_search.toLowerCase());
    final matchFilter = _filter == 'All' || v.status == _filter;
    return matchSearch && matchFilter;
  }).toList();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: AppCard(
        padding: EdgeInsets.zero,
        header: Row(
          children: [
            const Text('All Registered Voters',
              style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.navy, fontSize: 14)),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.surfaceBorder, width: 1.5),
                borderRadius: BorderRadius.circular(7),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _filter,
                  isDense: true,
                  style: AppTextStyles.tableCell,
                  items: ['All', 'Active', 'Inactive', 'Pending']
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (v) => setState(() => _filter = v!),
                ),
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 200,
              child: TextField(
                onChanged: (v) => setState(() => _search = v),
                style: AppTextStyles.tableCell,
                decoration: InputDecoration(
                  hintText: 'Search voters...',
                  prefixIcon: const Icon(Icons.search, size: 16, color: AppColors.textMuted),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(7),
                    borderSide: const BorderSide(color: AppColors.surfaceBorder, width: 1.5)),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(7),
                    borderSide: const BorderSide(color: AppColors.surfaceBorder, width: 1.5)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(7),
                    borderSide: const BorderSide(color: AppColors.orange, width: 1.5)),
                  filled: true, fillColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
        child: _loading
            ? const Padding(
                padding: EdgeInsets.all(40),
                child: Center(child: CircularProgressIndicator()),
              )
            : _filtered.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(40),
                    child: Center(
                      child: Text('No voters found.',
                        style: TextStyle(color: AppColors.textMuted)),
                    ),
                  )
                : Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: const BoxDecoration(
                          border: Border(bottom: BorderSide(color: AppColors.surfaceBorder, width: 2)),
                        ),
                        child: Row(
                          children: ['Voter ID', 'Full Name', 'Email', 'Barangay', 'Reg Date', 'Status', 'Actions']
                              .map((h) => Expanded(child: Text(h, style: AppTextStyles.tableHeader)))
                              .toList(),
                        ),
                      ),
                      ..._filtered.map((v) => _VoterRow(
                        voter: v,
                        onVerify: () async {
                          await SupabaseService.updateVoterStatus(v.id, 'Active');
                          _loadVoters();
                        },
                      )),
                    ],
                  ),
      ),
    );
  }
}

class _VoterRow extends StatelessWidget {
  const _VoterRow({required this.voter, required this.onVerify});
  final Voter voter;
  final VoidCallback onVerify;

  @override
  Widget build(BuildContext context) {
    final shortId = voter.id.length > 8 ? voter.id.substring(0, 8) : voter.id;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.surfaceBorder)),
      ),
      child: Row(
        children: [
          Expanded(child: Text(shortId, style: AppTextStyles.tableCellMuted)),
          Expanded(child: Text(voter.name, style: AppTextStyles.tableCellBold)),
          Expanded(child: Text(voter.email, style: AppTextStyles.tableCell)),
          Expanded(child: Text(voter.barangay, style: AppTextStyles.tableCell)),
          Expanded(child: Text(voter.regDate, style: AppTextStyles.tableCell)),
          Expanded(child: AppBadge(
            label: voter.status,
            variant: AppBadge.fromStatus(voter.status),
          )),
          Expanded(
            child: voter.status == 'Pending'
                ? GestureDetector(
                    onTap: onVerify,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.navy,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text('Verify',
                        style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
                    ),
                  )
                : const Text('—', style: TextStyle(color: AppColors.textMuted)),
          ),
        ],
      ),
    );
  }
}