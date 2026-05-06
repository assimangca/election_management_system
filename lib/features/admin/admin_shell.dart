import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../core/widgets/app_avatar.dart';
import 'dashboard/admin_dashboard_page.dart';
import 'voters/admin_voters_page.dart';
import 'notifications/admin_notifications_page.dart';
import 'messages/admin_messages_page.dart';
import 'analytics/admin_analytics_page.dart';

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  String _currentPage = 'dashboard';

  final List<_NavItemData> _navItems = [
    _NavItemData(id: 'dashboard',      icon: Icons.dashboard_outlined,       label: 'Dashboard'),
    _NavItemData(id: 'voters',   icon: Icons.people_outline,      label: 'Voters'),
_NavItemData(id: 'notifications', icon: Icons.notifications_outlined, label: 'Notifications'),
_NavItemData(id: 'messages', icon: Icons.chat_bubble_outline,  label: 'Messages'),
    _NavItemData(id: 'analytics',      icon: Icons.bar_chart_outlined,        label: 'Analytics'),
  ];

  Widget _buildPage() {
    switch (_currentPage) {
      case 'voters':        return AdminVotersPage(onNavigate: _navigate);
      case 'notifications': return const AdminNotificationsPage();
      case 'messages':      return const AdminMessagesPage();
      case 'analytics':     return const AdminAnalyticsPage();
      default:              return AdminDashboardPage(onNavigate: _navigate);
    }
  }

  void _navigate(String page) => setState(() => _currentPage = page);

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;

    return Scaffold(
      backgroundColor: AppColors.bgLight,
      body: Row(
        children: [
          // ── SIDEBAR ──
          Container(
            width: 250,
            color: AppColors.navy,
            child: Column(
              children: [
                // Logo
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                  decoration: const BoxDecoration(
                    border: Border(bottom: BorderSide(color: AppColors.white10)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 32, height: 32,
                        decoration: BoxDecoration(
                          color: AppColors.orange,
                          borderRadius: BorderRadius.circular(7),
                        ),
                        alignment: Alignment.center,
                        child: const Text('E',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('ElectVote',
                            style: GoogleFonts.spaceGrotesk(
                              fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white)),
                          const Text('Admin Portal',
                            style: TextStyle(fontSize: 10, color: AppColors.white60)),
                        ],
                      ),
                    ],
                  ),
                ),

                // Nav items
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(left: 8, bottom: 8),
                          child: Text('MAIN MENU',
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700,
                              color: AppColors.white30, letterSpacing: 0.1)),
                        ),
                        ..._navItems.map((item) => _NavItem(
                          data: item,
                          isActive: _currentPage == item.id,
                          onTap: () => setState(() => _currentPage = item.id),
                        )),
                      ],
                    ),
                  ),
                ),

                // Footer user
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    border: Border(top: BorderSide(color: AppColors.white10)),
                  ),
                  child: Row(
                    children: [
                      AppAvatar(initials: user?.initials ?? 'A'),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(user?.name ?? 'Admin',
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
                                color: Colors.white),
                              overflow: TextOverflow.ellipsis),
                            const Text('Administrator',
                              style: TextStyle(fontSize: 10, color: AppColors.white60)),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          auth.logout();
                          context.go('/');
                        },
                        child: const Icon(Icons.logout, size: 16, color: AppColors.white60),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ── MAIN CONTENT ──
          Expanded(
            child: Column(
              children: [
                _TopBar(page: _currentPage),
                Expanded(
                  child: _buildPage(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── NAV ITEM ─────────────────────────────────────────────
class _NavItemData {
  final String id, label;
  final IconData icon;
  final String? badge;
  const _NavItemData({required this.id, required this.icon, required this.label, this.badge});
}

class _NavItem extends StatelessWidget {
  const _NavItem({required this.data, required this.isActive, required this.onTap});
  final _NavItemData data;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 2),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: isActive ? AppColors.orangeGlow : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: isActive ? Border.all(color: AppColors.orange.withOpacity(0.3)) : null,
        ),
        child: Row(
          children: [
            Icon(data.icon, size: 18,
              color: isActive ? AppColors.orangeLight : AppColors.white60),
            const SizedBox(width: 10),
            Expanded(
              child: Text(data.label,
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500,
                  color: isActive ? AppColors.orangeLight : AppColors.white60)),
            ),
            if (data.badge != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.orange,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(data.badge!,
                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.white)),
              ),
          ],
        ),
      ),
    );
  }
}

// ── TOP BAR ──────────────────────────────────────────────
class _TopBar extends StatelessWidget {
  const _TopBar({required this.page});
  final String page;

  String get _title {
    switch (page) {
      case 'voters':        return 'Voter Management';
      case 'notifications': return 'Notifications';
      case 'messages':      return 'Messages';
      case 'analytics':     return 'Analytics';
      default:              return 'Dashboard';
    }
  }

  String get _subtitle {
    switch (page) {
      case 'voters':        return 'Manage and verify registered voters';
      case 'notifications': return 'Send announcements to voters';
      case 'messages':      return 'Inbox and voter conversations';
      case 'analytics':     return 'Voter statistics and reports';
      default:              return 'Overview of the election system';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 32),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppColors.surfaceBorder)),
      ),
      child: Row(
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_title,
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.navy)),
              Text(_subtitle,
                style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
            ],
          ),
          const Spacer(),
          Container(
            width: 38, height: 38,
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.surfaceBorder, width: 1.5),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.notifications_outlined, size: 18, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}