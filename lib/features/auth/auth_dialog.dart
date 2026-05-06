import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../models/app_user.dart';
import '../../providers/auth_provider.dart';

class AuthDialog extends StatefulWidget {
  const AuthDialog({super.key, required this.role});
  final UserRole role;

  @override
  State<AuthDialog> createState() => _AuthDialogState();
}

class _AuthDialogState extends State<AuthDialog> {
  bool _isLogin = true;
  late UserRole _role;
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  bool _obscure = true;

  @override
  void initState() {
    super.initState();
    _role = widget.role;
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(24),
        child: Center(
          child: Container(
            width: 420,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            padding: const EdgeInsets.all(32),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 24),
                  _buildTabs(),
                  const SizedBox(height: 8),
                  _buildForm(),
                  const SizedBox(height: 4),
                  _buildSwitchRow(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          width: 48, height: 48,
          decoration: BoxDecoration(
            color: AppColors.navy,
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: const Text('E',
            style: TextStyle(color: AppColors.orange, fontSize: 22,
              fontWeight: FontWeight.w800)),
        ),
        const Spacer(),
        GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: const Icon(Icons.close, color: AppColors.textMuted, size: 22),
        ),
      ],
    );
  }

  Widget _buildTabs() {
    return Row(
      children: [
        Expanded(child: _buildTab('Admin', UserRole.admin)),
        const SizedBox(width: 8),
        Expanded(child: _buildTab('Voter', UserRole.voter)),
      ],
    );
  }

  Widget _buildTab(String label, UserRole role) {
    final isActive = _role == role;
    return GestureDetector(
      onTap: () => setState(() => _role = role),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? Colors.white : AppColors.bgLight,
          borderRadius: BorderRadius.circular(8),
          boxShadow: isActive
            ? [BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 4)]
            : null,
        ),
        alignment: Alignment.center,
        child: Text(label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isActive ? AppColors.navy : AppColors.textMuted,
          )),
      ),
    );
  }

  Widget _buildForm() {
    final auth = context.watch<AuthProvider>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _isLogin
            ? (_role == UserRole.admin ? 'Admin Login' : 'Voter Login')
            : 'Create Account',
          style: GoogleFonts.spaceGrotesk(
            fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.navy),
        ),
        const SizedBox(height: 4),
        Text(
          _isLogin ? 'Sign in to your account' : 'Register as a voter',
          style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
        ),
        const SizedBox(height: 16),

        if (!_isLogin) ...[
          _label('Full Name'),
          _field(_nameCtrl, 'Juan dela Cruz', Icons.person_outline),
          const SizedBox(height: 12),
        ],

        _label('Email Address'),
        _field(_emailCtrl, 'you@example.com', Icons.email_outlined),
        const SizedBox(height: 12),

        _label('Password'),
        _passField(),
        const SizedBox(height: 4),

        if (_isLogin)
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 4),
            child: Text(
              _role == UserRole.admin
                ? 'Demo: admin@ems.com / admin123'
                : 'Demo: voter@ems.com / voter123',
              style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
            ),
          ),

        if (auth.error != null) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.danger.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(auth.error!,
              style: const TextStyle(color: AppColors.danger, fontSize: 12)),
          ),
        ],

        const SizedBox(height: 16),

        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: auth.isLoading ? null : _submit,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.navy,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8)),
              elevation: 0,
            ),
            child: auth.isLoading
              ? const SizedBox(width: 18, height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.white))
              : Text(_isLogin ? 'Sign In' : 'Create Account',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700, fontSize: 15)),
          ),
        ),
      ],
    );
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(text,
      style: const TextStyle(
        fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.navy)),
  );

  Widget _field(TextEditingController ctrl, String hint, IconData icon) {
    return TextField(
      controller: ctrl,
      style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, size: 18, color: AppColors.textMuted),
        contentPadding:
          const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide:
            const BorderSide(color: AppColors.surfaceBorder, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide:
            const BorderSide(color: AppColors.surfaceBorder, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.orange, width: 1.5),
        ),
        filled: true,
        fillColor: Colors.white,
      ),
    );
  }

  Widget _passField() {
    return TextField(
      controller: _passCtrl,
      obscureText: _obscure,
      style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
      decoration: InputDecoration(
        hintText: '••••••••',
        prefixIcon: const Icon(
          Icons.lock_outline, size: 18, color: AppColors.textMuted),
        suffixIcon: GestureDetector(
          onTap: () => setState(() => _obscure = !_obscure),
          child: Icon(
            _obscure
              ? Icons.visibility_off_outlined
              : Icons.visibility_outlined,
            size: 18, color: AppColors.textMuted),
        ),
        contentPadding:
          const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide:
            const BorderSide(color: AppColors.surfaceBorder, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide:
            const BorderSide(color: AppColors.surfaceBorder, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.orange, width: 1.5),
        ),
        filled: true,
        fillColor: Colors.white,
      ),
    );
  }

  Widget _buildSwitchRow() {
    return Center(
      child: TextButton(
        onPressed: () {
          setState(() => _isLogin = !_isLogin);
          context.read<AuthProvider>().clearError();
        },
        child: RichText(
          text: TextSpan(
            style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
            children: [
              TextSpan(
                text: _isLogin
                  ? "Don't have an account? "
                  : 'Already have an account? '),
              TextSpan(
                text: _isLogin ? 'Register' : 'Sign In',
                style: const TextStyle(
                  color: AppColors.orange, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    final auth = context.read<AuthProvider>();
    final router = GoRouter.of(context);

    if (_isLogin) {
      final success = await auth.login(
        email: _emailCtrl.text.trim(),
        password: _passCtrl.text,
        role: _role,
      );
      if (success && mounted) {
        Navigator.of(context).pop();
        router.go(_role == UserRole.admin ? '/admin' : '/voter');
      }
    } else {
      final success = await auth.register(
        name: _nameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        password: _passCtrl.text,
        role: _role,
      );
      if (success && mounted) {
        Navigator.of(context).pop();
        router.go('/voter');
      }
    }
  }
}