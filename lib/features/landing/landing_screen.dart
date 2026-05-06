import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';

class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.navy,
      body: Column(
        children: [
          _NavBar(onLogin: (role) => context.go('/login/$role')),
          Expanded(child: _HeroSection(onLogin: (role) => context.go('/login/$role'))),
        ],
      ),
    );
  }
}

// ── NAV BAR ───────────────────────────────────────────────────────────────────

class _NavBar extends StatelessWidget {
  const _NavBar({required this.onLogin});
  final void Function(String role) onLogin;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 20),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.white10, width: 1),
        ),
      ),
      child: Row(
        children: [
          // Logo
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.orange,
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: const Text(
                  'E',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'ElectVote',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const Spacer(),
          // Nav buttons
          _NavBtn(
            label: 'Admin Login',
            ghost: true,
            onTap: () => onLogin('admin'),
          ),
          const SizedBox(width: 12),
          _NavBtn(
            label: 'Register / Vote',
            ghost: false,
            onTap: () => onLogin('voter'),
          ),
        ],
      ),
    );
  }
}

class _NavBtn extends StatelessWidget {
  const _NavBtn({
    required this.label,
    required this.ghost,
    required this.onTap,
  });
  final String label;
  final bool ghost;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 9),
        decoration: BoxDecoration(
          color: ghost ? AppColors.white10 : AppColors.orange,
          border: Border.all(
            color: ghost ? AppColors.white30 : Colors.transparent,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

// ── HERO SECTION ──────────────────────────────────────────────────────────────

class _HeroSection extends StatelessWidget {
  const _HeroSection({required this.onLogin});
  final void Function(String role) onLogin;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 64),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Badge
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.orangeGlow,
                border: Border.all(color: AppColors.orange),
                borderRadius: BorderRadius.circular(999),
              ),
              child: const Text(
                '🗳️  OFFICIAL ELECTION MANAGEMENT SYSTEM',
                style: TextStyle(
                  color: AppColors.orangeLight,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            const SizedBox(height: 28),

            // Headline
            RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 52,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  height: 1.1,
                ),
                children: const [
                  TextSpan(text: 'Empowering\n'),
                  TextSpan(
                    text: 'Democracy ',
                    style: TextStyle(color: AppColors.orange),
                  ),
                  TextSpan(text: 'Through\nDigital Voting'),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Subtitle
            const Text(
              'A secure, transparent, and efficient platform\nfor managing elections and voter registration.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.white60,
                fontSize: 16,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 40),

            // CTA buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _HeroBtn(
                  label: 'Admin Portal',
                  icon: Icons.admin_panel_settings_outlined,
                  primary: false,
                  onTap: () => onLogin('admin'),
                ),
                const SizedBox(width: 16),
                _HeroBtn(
                  label: 'Register / Vote',
                  icon: Icons.how_to_vote_outlined,
                  primary: true,
                  onTap: () => onLogin('voter'),
                ),
              ],
            ),
            const SizedBox(height: 64),

            // Stats row
            Container(
              padding: const EdgeInsets.symmetric(vertical: 24),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: AppColors.white10),
                ),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _StatItem(number: '12,480', label: 'Registered Voters'),
                  SizedBox(width: 64),
                  _StatItem(number: '98.2%', label: 'System Uptime'),
                  SizedBox(width: 64),
                  _StatItem(number: '24/7', label: 'Support Available'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroBtn extends StatelessWidget {
  const _HeroBtn({
    required this.label,
    required this.icon,
    required this.primary,
    required this.onTap,
  });
  final String label;
  final IconData icon;
  final bool primary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        decoration: BoxDecoration(
          color: primary ? AppColors.orange : Colors.white,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: primary ? Colors.white : AppColors.navy,
            ),
            const SizedBox(width: 10),
            Text(
              label,
              style: TextStyle(
                color: primary ? Colors.white : AppColors.navy,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({required this.number, required this.label});
  final String number, label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          number,
          style: GoogleFonts.spaceGrotesk(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: AppColors.orange,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.white60,
          ),
        ),
      ],
    );
  }
}