import 'package:flutter/material.dart';

import '../logic/kiem_tra_du_lieu.dart';
import '../logic/dich_vu_email.dart';
import '../giao_dien/nen_tet.dart';
import '../giao_dien/den_long.dart';
import '../giao_dien/widget_phu.dart';

class ManHinhDangKy extends StatefulWidget {
  const ManHinhDangKy({super.key});

  @override
  State<ManHinhDangKy> createState() => _ManHinhDangKyState();
}

class _ManHinhDangKyState extends State<ManHinhDangKy> {
  final _formKey = GlobalKey<FormState>();

  final _fullNameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  final _nameFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _confirmFocus = FocusNode();

  bool _isFormValid = false;
  bool _isCheckingEmail = false;
  String? _emailAsyncError;

  bool _termsAccepted = false;
  bool _showPassword = false;
  bool _showConfirmPassword = false;

  @override
  void initState() {
    super.initState();

    _fullNameCtrl.addListener(_recomputeFormValidity);
    _emailCtrl.addListener(() {
      if (_emailAsyncError != null) setState(() => _emailAsyncError = null);
      _recomputeFormValidity();
    });
    _passwordCtrl.addListener(_recomputeFormValidity);
    _confirmCtrl.addListener(_recomputeFormValidity);

    WidgetsBinding.instance.addPostFrameCallback((_) => _recomputeFormValidity());
  }

  @override
  void dispose() {
    _fullNameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();

    _nameFocus.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  void _recomputeFormValidity() {
    final formState = _formKey.currentState;
    if (formState == null) return;

    final validNow = formState.validate();
    final canSubmit = validNow && _termsAccepted && !_isCheckingEmail;

    if (canSubmit != _isFormValid) {
      setState(() => _isFormValid = canSubmit);
    }
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();

    final isValid = _formKey.currentState!.validate();
    if (!isValid) {
      _showSnack('Please fix errors before submitting.');
      _recomputeFormValidity();
      return;
    }

    if (!_termsAccepted) {
      _showSnack('Please accept Terms & Conditions.');
      _recomputeFormValidity();
      return;
    }

    _formKey.currentState!.save();

    setState(() => _isCheckingEmail = true);
    _recomputeFormValidity();

    final email = _emailCtrl.text.trim();
    final available = await DichVuEmail.kiemTraEmailConTrong(email);

    if (!mounted) return;

    setState(() => _isCheckingEmail = false);

    if (!available) {
      setState(() => _emailAsyncError = 'This email is already taken');
      _formKey.currentState!.validate();
      _recomputeFormValidity();
      _showSnack('This email is already taken.');
      return;
    }

    _showSnack('Signup successful! Welcome, ${_fullNameCtrl.text.trim()}');
    _recomputeFormValidity();
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    _fullNameCtrl.clear();
    _emailCtrl.clear();
    _passwordCtrl.clear();
    _confirmCtrl.clear();

    setState(() {
      _termsAccepted = false;
      _showPassword = false;
      _showConfirmPassword = false;
      _emailAsyncError = null;
      _isFormValid = false;
      _isCheckingEmail = false;
    });
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF1B1B1B),
          content: Text(message),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          margin: const EdgeInsets.all(12),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final strengthText = KiemTraDuLieu.nhanDoManhMatKhau(_passwordCtrl.text);

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: const Color(0xFFB71C1C),
        body: Stack(
          children: [
            const Positioned.fill(child: NenTet()),

            SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                    child: Row(
                      children: [
                        const VienThongBao(icon: Icons.fireplace_rounded, text: 'Tết Signup'),
                        const Spacer(),
                        IconButton(
                          onPressed: _isCheckingEmail ? null : _resetForm,
                          icon: const Icon(Icons.refresh_rounded, color: Colors.white),
                          tooltip: 'Reset',
                        ),
                      ],
                    ),
                  ),

                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
                      child: Column(
                        children: [
                          const TheTieuDe(
                            title: 'Create your account',
                            subtitle: 'Form + Validation + Good UX (Lab 7)',
                            badgeText: 'By CND',
                          ),
                          const SizedBox(height: 14),

                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(22),
                              color: Colors.white.withOpacity(0.13),
                              border: Border.all(color: Colors.white.withOpacity(0.22)),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.18),
                                  blurRadius: 18,
                                  offset: const Offset(0, 10),
                                )
                              ],
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Form(
                                key: _formKey,
                                autovalidateMode: AutovalidateMode.onUserInteraction,
                                onChanged: _recomputeFormValidity,
                                child: Column(
                                  children: [
                                    TextFormField(
                                      controller: _fullNameCtrl,
                                      focusNode: _nameFocus,
                                      decoration: oInput(
                                        label: 'Full Name',
                                        hint: 'e.g. Nguyễn Văn A',
                                        icon: Icons.badge_rounded,
                                      ),
                                      textInputAction: TextInputAction.next,
                                      onFieldSubmitted: (_) => FocusScope.of(context).requestFocus(_emailFocus),
                                      validator: (v) => KiemTraDuLieu.batBuoc(v, 'Name'),
                                    ),
                                    const SizedBox(height: 12),

                                    TextFormField(
                                      controller: _emailCtrl,
                                      focusNode: _emailFocus,
                                      decoration: oInput(
                                        label: 'Email',
                                        hint: 'e.g. abc@gmail.com',
                                        icon: Icons.alternate_email_rounded,
                                        suffix: _isCheckingEmail
                                            ? const Padding(
                                          padding: EdgeInsets.all(12),
                                          child: SizedBox(
                                            width: 18,
                                            height: 18,
                                            child: CircularProgressIndicator(strokeWidth: 2),
                                          ),
                                        )
                                            : null,
                                      ),
                                      keyboardType: TextInputType.emailAddress,
                                      textInputAction: TextInputAction.next,
                                      onFieldSubmitted: (_) => FocusScope.of(context).requestFocus(_passwordFocus),
                                      validator: (v) => KiemTraDuLieu.email(v, loiAsync: _emailAsyncError),
                                    ),
                                    const SizedBox(height: 12),

                                    TextFormField(
                                      controller: _passwordCtrl,
                                      focusNode: _passwordFocus,
                                      decoration: oInput(
                                        label: 'Password',
                                        hint: 'Min 8 chars, at least 1 digit',
                                        icon: Icons.lock_rounded,
                                        suffix: IconButton(
                                          tooltip: _showPassword ? 'Hide password' : 'Show password',
                                          onPressed: () => setState(() => _showPassword = !_showPassword),
                                          icon: Icon(
                                            _showPassword ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                                          ),
                                        ),
                                      ),
                                      obscureText: !_showPassword,
                                      textInputAction: TextInputAction.next,
                                      onFieldSubmitted: (_) => FocusScope.of(context).requestFocus(_confirmFocus),
                                      validator: KiemTraDuLieu.matKhau,
                                    ),
                                    const SizedBox(height: 8),

                                    // Chip strength (nhỏ, dễ demo)
                                    Align(
                                      alignment: Alignment.centerLeft,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.55),
                                          borderRadius: BorderRadius.circular(999),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(Icons.security_rounded, size: 16, color: Color(0xFF3A1D00)),
                                            const SizedBox(width: 6),
                                            Text(
                                              strengthText,
                                              style: const TextStyle(
                                                color: Color(0xFF3A1D00),
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),

                                    const SizedBox(height: 12),

                                    TextFormField(
                                      controller: _confirmCtrl,
                                      focusNode: _confirmFocus,
                                      decoration: oInput(
                                        label: 'Confirm Password',
                                        hint: 'Re-type your password',
                                        icon: Icons.verified_user_rounded,
                                        suffix: IconButton(
                                          tooltip: _showConfirmPassword ? 'Hide password' : 'Show password',
                                          onPressed: () => setState(() => _showConfirmPassword = !_showConfirmPassword),
                                          icon: Icon(
                                            _showConfirmPassword ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                                          ),
                                        ),
                                      ),
                                      obscureText: !_showConfirmPassword,
                                      textInputAction: TextInputAction.done,
                                      onFieldSubmitted: (_) => _submit(),
                                      validator: (v) => KiemTraDuLieu.xacNhanMatKhau(v, _passwordCtrl.text),
                                    ),
                                    const SizedBox(height: 12),

                                    OTerms(
                                      enabled: !_isCheckingEmail,
                                      value: _termsAccepted,
                                      onChanged: (v) {
                                        setState(() => _termsAccepted = v);
                                        _recomputeFormValidity();
                                      },
                                    ),

                                    const SizedBox(height: 12),

                                    SizedBox(
                                      height: 52,
                                      width: double.infinity,
                                      child: ElevatedButton(
                                        onPressed: (_isFormValid && !_isCheckingEmail) ? _submit : null,
                                        style: ElevatedButton.styleFrom(
                                          elevation: 0,
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                                          backgroundColor: const Color(0xFFFFD54F),
                                          foregroundColor: const Color(0xFF3A1D00),
                                        ),
                                        child: _isCheckingEmail
                                            ? Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: const [
                                            SizedBox(
                                              width: 18,
                                              height: 18,
                                              child: CircularProgressIndicator(strokeWidth: 2),
                                            ),
                                            SizedBox(width: 12),
                                            Text('Checking email...'),
                                          ],
                                        )
                                            : Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: const [
                                            Icon(Icons.celebration_rounded),
                                            SizedBox(width: 10),
                                            Text('Submit'),
                                          ],
                                        ),
                                      ),
                                    ),

                                    const SizedBox(height: 10),

                                    TextButton.icon(
                                      onPressed: _isCheckingEmail ? null : _resetForm,
                                      icon: const Icon(Icons.restore_rounded, color: Colors.white),
                                      label: const Text('Reset form', style: TextStyle(color: Colors.white)),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 14),
                          Opacity(
                            opacity: 0.9,
                            child: Text(
                              'Tip: Try email "taken123@gmail.com" to see async error.',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const Positioned(top: 40, right: 18, child: DenLong(size: 56)),
            const Positioned(top: 100, right: 78, child: DenLong(size: 40)),
          ],
        ),
      ),
    );
  }
}
