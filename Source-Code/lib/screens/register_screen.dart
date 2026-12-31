import 'package:material_ui/material_ui.dart';

import '../providers/vault_controller.dart';
import '../services/auth_service.dart';
import '../theme/vault_colors.dart';
import '../utils/validators.dart';
import '../widgets/vaulta_logo.dart';

/// Secure offline-first user registration screen with salted SHA-256 hashing.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({
    super.key,
    required this.controller,
    required this.onRegistered,
    this.onContinueAsGuest,
    this.onSwitchToLogin,
    this.isModal = false,
  });

  final VaultController controller;
  final VoidCallback onRegistered;
  final VoidCallback? onContinueAsGuest;
  final VoidCallback? onSwitchToLogin;
  final bool isModal;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _acceptedTerms = false;
  bool _termsError = false;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  int get _strength => AuthService.passwordStrength(_passwordController.text);

  String _strengthLabel(int score) => switch (score) {
        0 => 'Enter a password',
        1 => 'Weak',
        2 => 'Fair',
        3 => 'Good',
        _ => 'Strong',
      };

  Color _strengthColor(BuildContext context, int score) {
    final vc = context.vaultColors;
    return switch (score) {
      0 => Theme.of(context).colorScheme.outlineVariant,
      1 => vc.missing,
      2 => vc.drafting,
      3 => vc.ready,
      _ => vc.verified,
    };
  }

  Future<void> _submit() async {
    final validForm = _formKey.currentState!.validate();
    if (!_acceptedTerms) {
      setState(() => _termsError = true);
    } else {
      setState(() => _termsError = false);
    }
    if (!validForm || !_acceptedTerms) return;

    setState(() => _isSubmitting = true);
    try {
      await widget.controller.registerAccount(
        fullName: _nameController.text,
        email: _emailController.text,
        password: _passwordController.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Welcome to VAULTA, ${_nameController.text.trim()}!'),
        ),
      );
      widget.onRegistered();
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final vc = context.vaultColors;
    final password = _passwordController.text;
    final strength = _strength;
    final strengthColor = _strengthColor(context, strength);

    return Scaffold(
      appBar: widget.isModal
          ? AppBar(title: const Text('Create Account'))
          : null,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!widget.isModal) ...[
                  Row(
                    children: [
                      const VaultaLogo(size: 34, showWordmark: true, useRasterAsset: true),
                      const Spacer(),
                      if (widget.onContinueAsGuest != null)
                        TextButton(
                          onPressed: _isSubmitting ? null : widget.onContinueAsGuest,
                          child: const Text('Skip'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                ],

                // Executive branded header banner
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF0E1B33), Color(0xFF15294A), Color(0xFF0F2F42)],
                    ),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: const Color(0xFF2DD4BF).withValues(alpha: 0.25),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2DD4BF).withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.shield_outlined, size: 13, color: Color(0xFF99F6E4)),
                            SizedBox(width: 5),
                            Text(
                              'LOCAL ENCRYPTED PROFILE',
                              style: TextStyle(
                                color: Color(0xFF99F6E4),
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.0,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Create your secure VAULTA account',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.3,
                          height: 1.18,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Your password is protected on-device with a random salt and iterated SHA-256 digest. Nothing leaves your phone.',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.72),
                          fontSize: 12.5,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Form card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          controller: _nameController,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.name],
                          decoration: const InputDecoration(
                            labelText: 'Full Name',
                            hintText: 'e.g., Harini Shree',
                            prefixIcon: Icon(Icons.person_outline_rounded),
                          ),
                          validator: (v) => Validators.requiredText(v, label: 'Full name'),
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.email],
                          decoration: const InputDecoration(
                            labelText: 'Email Address',
                            hintText: 'you@example.com',
                            prefixIcon: Icon(Icons.mail_outline_rounded),
                          ),
                          validator: Validators.email,
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.newPassword],
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            labelText: 'Password',
                            hintText: 'Minimum 8 characters',
                            prefixIcon: const Icon(Icons.lock_outline_rounded),
                            suffixIcon: IconButton(
                              tooltip: _obscurePassword ? 'Show password' : 'Hide password',
                              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                            ),
                          ),
                          validator: Validators.password,
                        ),
                        const SizedBox(height: 10),

                        // Password strength bars
                        Row(
                          children: [
                            Expanded(
                              child: Row(
                                children: List.generate(4, (idx) {
                                  final active = idx < strength;
                                  return Expanded(
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 220),
                                      height: 5,
                                      margin: EdgeInsets.only(right: idx == 3 ? 0 : 6),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(99),
                                        color: active
                                            ? strengthColor
                                            : colors.outlineVariant.withValues(alpha: 0.5),
                                      ),
                                    ),
                                  );
                                }),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              _strengthLabel(strength),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: strength == 0 ? colors.onSurfaceVariant : strengthColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _RuleChip(label: '8+ chars', met: password.length >= 8),
                            _RuleChip(
                              label: 'Uppercase',
                              met: RegExp(r'[A-Z]').hasMatch(password),
                            ),
                            _RuleChip(
                              label: 'Number',
                              met: RegExp(r'[0-9]').hasMatch(password),
                            ),
                            _RuleChip(
                              label: 'Symbol',
                              met: RegExp(r'[^A-Za-z0-9]').hasMatch(password),
                            ),
                          ],
                        ),

                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _confirmController,
                          obscureText: _obscureConfirm,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => _submit(),
                          decoration: InputDecoration(
                            labelText: 'Confirm Password',
                            prefixIcon: const Icon(Icons.verified_user_outlined),
                            suffixIcon: IconButton(
                              tooltip: _obscureConfirm ? 'Show password' : 'Hide password',
                              onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                              icon: Icon(
                                _obscureConfirm
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                            ),
                          ),
                          validator: (v) =>
                              Validators.confirmPassword(v, _passwordController.text),
                        ),
                        const SizedBox(height: 12),

                        InkWell(
                          onTap: () => setState(() {
                            _acceptedTerms = !_acceptedTerms;
                            if (_acceptedTerms) _termsError = false;
                          }),
                          borderRadius: BorderRadius.circular(12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Checkbox(
                                value: _acceptedTerms,
                                onChanged: (v) => setState(() {
                                  _acceptedTerms = v ?? false;
                                  if (_acceptedTerms) _termsError = false;
                                }),
                              ),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(top: 10),
                                  child: Text(
                                    'I understand my VAULTA profile is stored locally on this device and no plaintext password is saved.',
                                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                          color: _termsError ? vc.missing : colors.onSurfaceVariant,
                                          height: 1.35,
                                        ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (_termsError)
                          Padding(
                            padding: const EdgeInsets.only(left: 12, bottom: 4),
                            child: Text(
                              'Please confirm the local privacy notice to continue.',
                              style: TextStyle(color: vc.missing, fontSize: 12),
                            ),
                          ),
                        const SizedBox(height: 14),
                        FilledButton.icon(
                          onPressed: _isSubmitting ? null : _submit,
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 15),
                          ),
                          icon: _isSubmitting
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(Icons.person_add_alt_1_rounded),
                          label: Text(_isSubmitting ? 'Creating Account...' : 'Create Account'),
                        ),
                      ],
                    ),
                  ),
                ),
                if (widget.onSwitchToLogin != null) ...[
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Already have an account?',
                        style: TextStyle(color: colors.onSurfaceVariant),
                      ),
                      TextButton(
                        onPressed: widget.onSwitchToLogin,
                        child: const Text('Sign In'),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.lock_rounded, size: 14, color: vc.goldAccent),
                    const SizedBox(width: 6),
                    Text(
                      'Protected with CSPRNG salt + SHA-256 (1,000 rounds)',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RuleChip extends StatelessWidget {
  const _RuleChip({required this.label, required this.met});

  final String label;
  final bool met;

  @override
  Widget build(BuildContext context) {
    final vc = context.vaultColors;
    final colors = Theme.of(context).colorScheme;
    final tone = met ? vc.verified : colors.onSurfaceVariant;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: met ? vc.verified.withValues(alpha: 0.12) : vc.subtleSurface,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            met ? Icons.check_circle_rounded : Icons.circle_outlined,
            size: 12,
            color: tone,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: tone,
            ),
          ),
        ],
      ),
    );
  }
}
