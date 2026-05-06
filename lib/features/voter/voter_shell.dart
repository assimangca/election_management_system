import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../services/supabase_service.dart';
import 'dashboard/voter_dashboard_page.dart';
import 'registration/voter_registration_page.dart';
import 'qr_code/voter_qr_page.dart';
import 'profile/voter_profile_page.dart';
import 'messages/voter_messages_page.dart';
import 'widgets/ai_chatbot_fab.dart';

class VoterShell extends StatefulWidget {
  const VoterShell({super.key});

  @override
  State<VoterShell> createState() => _VoterShellState();
}

class _VoterShellState extends State<VoterShell> {
  String _currentPage = 'dashboard';
  int _unreadNotifs = 0;

  @override
  void initState() {
    super.initState();
    _loadNotifCount();
  }

  Future<void> _loadNotifCount() async {
    try {
      final notifs = await SupabaseService.getNotifications();
      if (mounted) setState(() => _unreadNotifs = notifs.length);
    } catch (_) {}
  }

  void _navigate(String page) {
    setState(() => _currentPage = page);
    // Clear badge when user opens dashboard (where notifs are shown)
    if (page == 'dashboard') setState(() => _unreadNotifs = 0);
    if (Scaffold.maybeOf(context)?.isDrawerOpen == true) {
      Navigator.of(context).pop();
    }
  }

  Widget _buildPage() {
    switch (_currentPage) {
      case 'dashboard':
        return VoterDashboardPage(onNavigate: _navigate);
      case 'registration':
        return VoterRegistrationPage(onNavigate: _navigate);
      case 'qr':
        return VoterQrPage(onNavigate: _navigate);
      case 'profile':
        return VoterProfilePage(onNavigate: _navigate);
      case 'messages':
        return VoterMessagesPage(onNavigate: _navigate);
      default:
        return VoterDashboardPage(onNavigate: _navigate);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 800;

    if (isWide) {
      return Scaffold(
        backgroundColor: AppColors.bgLight,
        floatingActionButton: const AiChatbotFab(),
        body: Row(
          children: [
            _VoterSidebar(
              currentPage: _currentPage,
              onNavigate: (page) => setState(() => _currentPage = page),
            ),
            Expanded(
              child: Column(
                children: [
                  _VoterTopBar(
                    currentPage: _currentPage,
                    showMenuButton: false,
                    unreadCount: _unreadNotifs,
                    onBellTap: () => _navigate('dashboard'),
                  ),
                  Expanded(child: _buildPage()),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.bgLight,
      floatingActionButton: const AiChatbotFab(),
      drawer: Drawer(
        backgroundColor: AppColors.navy,
        child: _VoterSidebarContent(
          currentPage: _currentPage,
          onNavigate: (page) {
            setState(() => _currentPage = page);
            Navigator.of(context).pop();
          },
        ),
      ),
      body: Column(
        children: [
          _VoterTopBar(
            currentPage: _currentPage,
            showMenuButton: true,
            unreadCount: _unreadNotifs,
            onBellTap: () => _navigate('dashboard'),
          ),
          Expanded(child: _buildPage()),
        ],
      ),
    );
  }
}

// ── SIDEBAR ───────────────────────────────────────────────────────────────────

class _VoterSidebar extends StatelessWidget {
  const _VoterSidebar({required this.currentPage, required this.onNavigate});
  final String currentPage;
  final void Function(String) onNavigate;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 250,
      color: AppColors.navy,
      child: _VoterSidebarContent(currentPage: currentPage, onNavigate: onNavigate),
    );
  }
}

class _VoterSidebarContent extends StatelessWidget {
  const _VoterSidebarContent({required this.currentPage, required this.onNavigate});
  final String currentPage;
  final void Function(String) onNavigate;

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final initials = _initials(user?.name ?? 'V');

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          decoration: BoxDecoration(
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
                child: const Text('E', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800)),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('ElectVote', style: GoogleFonts.spaceGrotesk(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white)),
                  const Text('Voter Portal', style: TextStyle(fontSize: 11, color: AppColors.white60)),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _SidebarLabel('MAIN'),
                _NavItem(icon: Icons.dashboard_outlined,  label: 'Dashboard',   page: 'dashboard',   currentPage: currentPage, onTap: () => onNavigate('dashboard')),
                _NavItem(icon: Icons.how_to_reg_outlined, label: 'Registration', page: 'registration', currentPage: currentPage, onTap: () => onNavigate('registration')),
                _NavItem(icon: Icons.qr_code_outlined,    label: 'My QR Code',  page: 'qr',          currentPage: currentPage, onTap: () => onNavigate('qr')),
                const SizedBox(height: 8),
                const _SidebarLabel('ACCOUNT'),
                _NavItem(icon: Icons.person_outline,      label: 'Profile',     page: 'profile',     currentPage: currentPage, onTap: () => onNavigate('profile')),
                _NavItem(icon: Icons.chat_bubble_outline, label: 'Messages',    page: 'messages',    currentPage: currentPage, onTap: () => onNavigate('messages')),
              ],
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(border: Border(top: BorderSide(color: AppColors.white10))),
          child: Row(
            children: [
              Container(
                width: 34, height: 34,
                decoration: BoxDecoration(
                  color: AppColors.orangeGlow,
                  border: Border.all(color: AppColors.orange, width: 2),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(initials, style: const TextStyle(color: AppColors.orangeLight, fontSize: 12, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user?.name ?? 'Voter',
                      style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
                      overflow: TextOverflow.ellipsis),
                    const Text('Voter', style: TextStyle(color: AppColors.white60, fontSize: 11)),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () { context.read<AuthProvider>().logout(); context.go('/'); },
                child: const Icon(Icons.logout, color: AppColors.white60, size: 18),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return name.isNotEmpty ? name[0].toUpperCase() : 'V';
  }
}

// ── SIDEBAR LABELS & NAV ITEMS ────────────────────────────────────────────────

class _SidebarLabel extends StatelessWidget {
  const _SidebarLabel(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
      child: Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.white30, letterSpacing: 0.8)),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({required this.icon, required this.label, required this.page, required this.currentPage, required this.onTap});
  final IconData icon;
  final String label, page, currentPage;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isActive = currentPage == page;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 2),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? AppColors.orangeGlow : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: isActive ? Border.all(color: AppColors.orange.withValues(alpha: 0.3)) : null,
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: isActive ? AppColors.orangeLight : AppColors.white60),
            const SizedBox(width: 10),
            Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: isActive ? AppColors.orangeLight : AppColors.white60)),
          ],
        ),
      ),
    );
  }
}

// ── TOP BAR ───────────────────────────────────────────────────────────────────

class _VoterTopBar extends StatelessWidget {
  const _VoterTopBar({
    required this.currentPage,
    required this.showMenuButton,
    required this.unreadCount,
    required this.onBellTap,
  });
  final String currentPage;
  final bool showMenuButton;
  final int unreadCount;
  final VoidCallback onBellTap;

  String get _title {
    switch (currentPage) {
      case 'dashboard':    return 'Dashboard';
      case 'registration': return 'Voter Registration';
      case 'qr':           return 'My QR Code';
      case 'profile':      return 'My Profile';
      case 'messages':     return 'Messages';
      default:             return 'Dashboard';
    }
  }

  String get _subtitle {
    switch (currentPage) {
      case 'dashboard':
        return 'Welcome to your voter portal v2.0';
      case 'registration': return 'Complete your voter registration';
      case 'qr':           return 'Your unique voter QR code';
      case 'profile':      return 'Manage your account details';
      case 'messages':     return 'Contact the election office';
      default:             return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppColors.surfaceBorder)),
      ),
      child: Row(
        children: [
          if (showMenuButton)
            IconButton(
              icon: const Icon(Icons.menu, color: AppColors.navy),
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
          if (showMenuButton) const SizedBox(width: 8),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_title, style: GoogleFonts.spaceGrotesk(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.navy)),
              Text(_subtitle, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
            ],
          ),
          const Spacer(),
          // Bell with badge
          GestureDetector(
            onTap: onBellTap,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 38, height: 38,
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.surfaceBorder, width: 1.5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.notifications_outlined, size: 18, color: AppColors.textMuted),
                ),
                if (unreadCount > 0)
                  Positioned(
                    top: -4, right: -4,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        color: AppColors.orange,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                      child: Text(
                        unreadCount > 9 ? '9+' : '$unreadCount',
                        style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w700),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}