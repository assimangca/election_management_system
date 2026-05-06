import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_card.dart';
import '../../../providers/auth_provider.dart';
import '../../../services/supabase_service.dart';

class VoterRegistrationPage extends StatefulWidget {
  const VoterRegistrationPage({super.key, required this.onNavigate});
  final void Function(String) onNavigate;

  @override
  State<VoterRegistrationPage> createState() => _VoterRegistrationPageState();
}

class _VoterRegistrationPageState extends State<VoterRegistrationPage> {
  int _step = 0;
  bool _loading = false;
  bool _submitted = false;
  Map<String, dynamic>? _existingVoter;
  bool _checkingStatus = true;

  // Controllers
  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  final _dobCtrl = TextEditingController();
  String _gender = 'Male';

  final _barangayCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();

  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _checkExisting();
  }

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _dobCtrl.dispose();
    _barangayCtrl.dispose();
    _addressCtrl.dispose();
    _cityCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _checkExisting() async {
    final userId = context.read<AuthProvider>().currentUser?.id;
    if (userId == null) return;
    try {
      final voter = await SupabaseService.getVoterByUserId(userId);
      setState(() {
        _existingVoter = voter;
        _checkingStatus = false;
      });
    } catch (_) {
      setState(() => _checkingStatus = false);
    }
  }

  Future<void> _submit() async {
    final userId = context.read<AuthProvider>().currentUser?.id;
    if (userId == null) return;

    setState(() => _loading = true);
    try {
      await SupabaseService.registerVoter(
        userId: userId,
        barangay: _barangayCtrl.text.trim(),
        address:
            '${_addressCtrl.text.trim()}, ${_cityCtrl.text.trim()}',
        phone: _phoneCtrl.text.trim(),
        dob: _dobCtrl.text.trim(),
        gender: _gender,
      );
      setState(() {
        _submitted = true;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_checkingStatus) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_existingVoter != null) {
      return _AlreadyRegistered(
        voter: _existingVoter!,
        onNavigate: widget.onNavigate,
      );
    }

    if (_submitted) {
      return _SuccessView(onNavigate: widget.onNavigate);
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Step indicator
          _StepIndicator(currentStep: _step),
          const SizedBox(height: 28),

          // Step content
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildStepContent(),
                const SizedBox(height: 28),
                // Navigation buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (_step > 0)
                      OutlinedButton.icon(
                        onPressed: () => setState(() => _step--),
                        icon: const Icon(Icons.arrow_back, size: 16),
                        label: const Text('Back'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.navy,
                          side: const BorderSide(
                              color: AppColors.surfaceBorder),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      )
                    else
                      const SizedBox(),
                    ElevatedButton.icon(
                      onPressed: _loading
                          ? null
                          : () {
                              if (_step < 3) {
                                setState(() => _step++);
                              } else {
                                _submit();
                              }
                            },
                      icon: _loading
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Icon(
                              _step < 3
                                  ? Icons.arrow_forward
                                  : Icons.check,
                              size: 16,
                            ),
                      label: Text(
                        _step < 3 ? 'Next' : 'Submit Registration',
                      ),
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
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepContent() {
    switch (_step) {
      case 0:
        return _PersonalStep(
          firstNameCtrl: _firstNameCtrl,
          lastNameCtrl: _lastNameCtrl,
          dobCtrl: _dobCtrl,
          gender: _gender,
          onGenderChanged: (v) => setState(() => _gender = v ?? 'Male'),
        );
      case 1:
        return _AddressStep(
          barangayCtrl: _barangayCtrl,
          addressCtrl: _addressCtrl,
          cityCtrl: _cityCtrl,
        );
      case 2:
        return _ContactStep(
          phoneCtrl: _phoneCtrl,
          emailCtrl: _emailCtrl,
        );
      case 3:
        return _ReviewStep(
          firstName: _firstNameCtrl.text,
          lastName: _lastNameCtrl.text,
          dob: _dobCtrl.text,
          gender: _gender,
          barangay: _barangayCtrl.text,
          address: _addressCtrl.text,
          city: _cityCtrl.text,
          phone: _phoneCtrl.text,
          email: _emailCtrl.text,
        );
      default:
        return const SizedBox();
    }
  }
}

// ── STEP INDICATOR ────────────────────────────────────────────────────────────

class _StepIndicator extends StatelessWidget {
  const _StepIndicator({required this.currentStep});
  final int currentStep;

  @override
  Widget build(BuildContext context) {
    final steps = ['Personal', 'Address', 'Contact', 'Review'];
    return Row(
      children: List.generate(steps.length, (i) {
        final isDone = i < currentStep;
        final isActive = i == currentStep;
        return Expanded(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    Row(
                      children: [
                        if (i > 0)
                          Expanded(
                            child: Container(
                              height: 2,
                              color: isDone || isActive
                                  ? AppColors.orange
                                  : AppColors.surfaceBorder,
                            ),
                          ),
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: isDone
                                ? AppColors.orange
                                : isActive
                                    ? AppColors.navy
                                    : AppColors.surfaceBorder,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: isDone
                                ? const Icon(Icons.check,
                                    color: Colors.white, size: 16)
                                : Text(
                                    '${i + 1}',
                                    style: TextStyle(
                                      color: isActive
                                          ? Colors.white
                                          : AppColors.textMuted,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                    ),
                                  ),
                          ),
                        ),
                        if (i < steps.length - 1)
                          Expanded(
                            child: Container(
                              height: 2,
                              color: isDone
                                  ? AppColors.orange
                                  : AppColors.surfaceBorder,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      steps[i],
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isActive || isDone
                            ? AppColors.navy
                            : AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

// ── STEP FORMS ────────────────────────────────────────────────────────────────

class _PersonalStep extends StatelessWidget {
  const _PersonalStep({
    required this.firstNameCtrl,
    required this.lastNameCtrl,
    required this.dobCtrl,
    required this.gender,
    required this.onGenderChanged,
  });
  final TextEditingController firstNameCtrl, lastNameCtrl, dobCtrl;
  final String gender;
  final void Function(String?) onGenderChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _stepTitle('Personal Information', Icons.person_outline),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(child: _formField('First Name', firstNameCtrl,
                hint: 'Juan')),
            const SizedBox(width: 16),
            Expanded(child: _formField('Last Name', lastNameCtrl,
                hint: 'dela Cruz')),
          ],
        ),
        const SizedBox(height: 16),
        _formField('Date of Birth', dobCtrl, hint: 'YYYY-MM-DD'),
        const SizedBox(height: 16),
        _label('Gender'),
        DropdownButtonFormField<String>(
          value: gender,
          onChanged: onGenderChanged,
          decoration: _inputDecoration('Select gender'),
          items: ['Male', 'Female', 'Prefer not to say']
              .map((g) => DropdownMenuItem(value: g, child: Text(g)))
              .toList(),
        ),
      ],
    );
  }
}

class _AddressStep extends StatelessWidget {
  const _AddressStep({
    required this.barangayCtrl,
    required this.addressCtrl,
    required this.cityCtrl,
  });
  final TextEditingController barangayCtrl, addressCtrl, cityCtrl;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _stepTitle('Address Information', Icons.location_on_outlined),
        const SizedBox(height: 20),
        _formField('Barangay', barangayCtrl, hint: 'e.g. Barangay 1'),
        const SizedBox(height: 16),
        _formField('Street / House No.', addressCtrl,
            hint: '123 Rizal Street'),
        const SizedBox(height: 16),
        _formField('City / Municipality', cityCtrl,
            hint: 'e.g. Cebu City'),
      ],
    );
  }
}

class _ContactStep extends StatelessWidget {
  const _ContactStep({
    required this.phoneCtrl,
    required this.emailCtrl,
  });
  final TextEditingController phoneCtrl, emailCtrl;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _stepTitle('Contact Information', Icons.contact_phone_outlined),
        const SizedBox(height: 20),
        _formField('Phone Number', phoneCtrl, hint: '09XX XXX XXXX'),
        const SizedBox(height: 16),
        _formField('Email Address', emailCtrl,
            hint: 'you@example.com'),
      ],
    );
  }
}

class _ReviewStep extends StatelessWidget {
  const _ReviewStep({
    required this.firstName,
    required this.lastName,
    required this.dob,
    required this.gender,
    required this.barangay,
    required this.address,
    required this.city,
    required this.phone,
    required this.email,
  });
  final String firstName, lastName, dob, gender;
  final String barangay, address, city, phone, email;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _stepTitle('Review & Submit', Icons.fact_check_outlined),
        const SizedBox(height: 20),
        _ReviewSection(title: 'Personal', items: {
          'Full Name': '$firstName $lastName',
          'Date of Birth': dob,
          'Gender': gender,
        }),
        const SizedBox(height: 16),
        _ReviewSection(title: 'Address', items: {
          'Barangay': barangay,
          'Street': address,
          'City': city,
        }),
        const SizedBox(height: 16),
        _ReviewSection(title: 'Contact', items: {
          'Phone': phone,
          'Email': email,
        }),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.orangeGlow,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
                color: AppColors.orange.withValues(alpha: 0.3)),
          ),
          child: const Row(
            children: [
              Icon(Icons.info_outline,
                  color: AppColors.orange, size: 18),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'By submitting, you confirm that all information is accurate. Your registration will be reviewed by the admin.',
                  style: TextStyle(
                      fontSize: 12, color: AppColors.textPrimary),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ReviewSection extends StatelessWidget {
  const _ReviewSection(
      {required this.title, required this.items});
  final String title;
  final Map<String, String> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgLight,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.surfaceBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: AppColors.navy,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 10),
          ...items.entries.map((e) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    SizedBox(
                      width: 120,
                      child: Text(
                        e.key,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        e.value.isEmpty ? '—' : e.value,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}

// ── ALREADY REGISTERED ────────────────────────────────────────────────────────

class _AlreadyRegistered extends StatelessWidget {
  const _AlreadyRegistered(
      {required this.voter, required this.onNavigate});
  final Map<String, dynamic> voter;
  final void Function(String) onNavigate;

  @override
  Widget build(BuildContext context) {
    final status = voter['status'] ?? 'Pending';
    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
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
              child: const Icon(Icons.how_to_reg,
                  color: AppColors.orange, size: 36),
            ),
            const SizedBox(height: 16),
            const Text(
              'Already Registered',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Your registration status is: $status',
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => onNavigate('dashboard'),
              icon: const Icon(Icons.dashboard_outlined, size: 16),
              label: const Text('Go to Dashboard'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.navy,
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

// ── SUCCESS VIEW ──────────────────────────────────────────────────────────────

class _SuccessView extends StatelessWidget {
  const _SuccessView({required this.onNavigate});
  final void Function(String) onNavigate;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: AppCard(
        child: Column(
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                color: Color(0xFFDCFCE7),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_circle_outline,
                  color: AppColors.success, size: 40),
            ),
            const SizedBox(height: 16),
            const Text(
              'Registration Submitted!',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Your registration is under review.\nYou will be notified once verified by the admin.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => onNavigate('dashboard'),
              icon: const Icon(Icons.dashboard_outlined, size: 16),
              label: const Text('Back to Dashboard'),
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

Widget _stepTitle(String title, IconData icon) {
  return Row(
    children: [
      Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppColors.orangeGlow,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: AppColors.orange, size: 18),
      ),
      const SizedBox(width: 12),
      Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: AppColors.navy,
        ),
      ),
    ],
  );
}

Widget _label(String text) => Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: AppColors.navy,
        ),
      ),
    );

Widget _formField(
  String label,
  TextEditingController ctrl, {
  String hint = '',
}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _label(label),
      TextField(
        controller: ctrl,
        style: const TextStyle(
            fontSize: 14, color: AppColors.textPrimary),
        decoration: _inputDecoration(hint),
      ),
    ],
  );
}

InputDecoration _inputDecoration(String hint) {
  return InputDecoration(
    hintText: hint,
    hintStyle:
        const TextStyle(color: AppColors.textMuted, fontSize: 13),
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
      borderSide:
          const BorderSide(color: AppColors.orange, width: 1.5),
    ),
    filled: true,
    fillColor: Colors.white,
  );
}