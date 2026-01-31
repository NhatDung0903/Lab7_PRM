import 'dart:math';
import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Lab 7 - Signup (Tet UI)',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFD32F2F)),
        fontFamily: null,
      ),
      home: const SignupScreen(),
    );
  }
}

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  // ===== Lab 7.1 =====
  final _formKey = GlobalKey<FormState>();

  final _fullNameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  // ===== Lab 7.3 Focus =====
  final _nameFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _confirmFocus = FocusNode();

  // ===== UX states =====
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

  // ===== Lab 7.2 Validators =====
  String? _validateRequired(String? value, String fieldName) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return '$fieldName is required';
    return null;
  }

  String? _validateEmail(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Email is required';
    if (!v.contains('@') || !v.contains('.')) return 'Enter a valid email';
    if (_emailAsyncError != null) return _emailAsyncError;
    return null;
  }

  String? _validatePassword(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Password is required';
    if (v.length < 8) return 'Password must be at least 8 characters';
    if (!RegExp(r'[0-9]').hasMatch(v)) return 'Password must contain at least 1 digit';
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Confirm password is required';
    if (v != _passwordCtrl.text) return 'Passwords do not match';
    return null;
  }

  // ===== Bonus strength label =====
  String _passwordStrengthLabel(String password) {
    if (password.isEmpty) return 'Strength: -';
    int score = 0;
    if (password.length >= 8) score++;
    if (RegExp(r'[0-9]').hasMatch(password)) score++;
    if (RegExp(r'[A-Z]').hasMatch(password)) score++;
    if (RegExp(r'[!@#\$%^&*(),.?":{}|<>_\-\\/\[\]]').hasMatch(password)) score++;
    if (score <= 1) return 'Strength: Weak';
    if (score == 2) return 'Strength: Medium';
    return 'Strength: Strong';
  }

  // ===== Disable submit when invalid =====
  void _recomputeFormValidity() {
    final formState = _formKey.currentState;
    if (formState == null) return;
    final validNow = formState.validate();
    final canSubmit = validNow && _termsAccepted && !_isCheckingEmail;
    if (canSubmit != _isFormValid) setState(() => _isFormValid = canSubmit);
  }

  // ===== Lab 7.4 async check =====
  Future<bool> _checkEmailAvailable(String email) async {
    await Future.delayed(const Duration(seconds: 2));
    return !email.toLowerCase().startsWith('taken');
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
    final available = await _checkEmailAvailable(email);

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

  // ===== UI Helpers =====
  InputDecoration _decor({
    required String label,
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon),
      suffixIcon: suffix,
      filled: true,
      fillColor: Colors.white.withOpacity(0.92),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Colors.white.withOpacity(0.65)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFFFD54F), width: 1.8),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFFF6F61), width: 1.2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strengthText = _passwordStrengthLabel(_passwordCtrl.text);

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: const Color(0xFFB71C1C),
        body: Stack(
          children: [
            // ===== Tết background (gradient + pattern) =====
            const Positioned.fill(child: TetBackground()),

            // ===== Main content =====
            SafeArea(
              child: Column(
                children: [
                  // Top “AppBar” custom
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                    child: Row(
                      children: [
                        _IconPill(
                          icon: Icons.fireplace_rounded,
                          text: 'Tết Signup',
                        ),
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
                          // Header card
                          _HeaderCard(
                            title: 'Create your account',
                            subtitle: 'Form + Validation + Good UX (Lab 7)',
                            badgeText: 'By CND',
                          ),
                          const SizedBox(height: 14),

                          // Form card (glassmorphism style)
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
                                      decoration: _decor(
                                        label: 'Full Name',
                                        hint: 'e.g. Nguyễn Văn A',
                                        icon: Icons.badge_rounded,
                                      ),
                                      textInputAction: TextInputAction.next,
                                      onFieldSubmitted: (_) => FocusScope.of(context).requestFocus(_emailFocus),
                                      validator: (v) => _validateRequired(v, 'Name'),
                                    ),
                                    const SizedBox(height: 12),

                                    TextFormField(
                                      controller: _emailCtrl,
                                      focusNode: _emailFocus,
                                      decoration: _decor(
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
                                      validator: _validateEmail,
                                    ),
                                    const SizedBox(height: 12),

                                    TextFormField(
                                      controller: _passwordCtrl,
                                      focusNode: _passwordFocus,
                                      decoration: _decor(
                                        label: 'Password',
                                        hint: 'Min 8 chars, at least 1 digit',
                                        icon: Icons.lock_rounded,
                                        suffix: IconButton(
                                          tooltip: _showPassword ? 'Hide password' : 'Show password',
                                          onPressed: () => setState(() => _showPassword = !_showPassword),
                                          icon: Icon(_showPassword ? Icons.visibility_off_rounded : Icons.visibility_rounded),
                                        ),
                                      ),
                                      obscureText: !_showPassword,
                                      textInputAction: TextInputAction.next,
                                      onFieldSubmitted: (_) => FocusScope.of(context).requestFocus(_confirmFocus),
                                      validator: _validatePassword,
                                    ),
                                    const SizedBox(height: 8),

                                    _StrengthChip(text: strengthText),

                                    const SizedBox(height: 12),

                                    TextFormField(
                                      controller: _confirmCtrl,
                                      focusNode: _confirmFocus,
                                      decoration: _decor(
                                        label: 'Confirm Password',
                                        hint: 'Re-type your password',
                                        icon: Icons.verified_user_rounded,
                                        suffix: IconButton(
                                          tooltip: _showConfirmPassword ? 'Hide password' : 'Show password',
                                          onPressed: () => setState(() => _showConfirmPassword = !_showConfirmPassword),
                                          icon: Icon(_showConfirmPassword ? Icons.visibility_off_rounded : Icons.visibility_rounded),
                                        ),
                                      ),
                                      obscureText: !_showConfirmPassword,
                                      textInputAction: TextInputAction.done,
                                      onFieldSubmitted: (_) => _submit(),
                                      validator: _validateConfirmPassword,
                                    ),
                                    const SizedBox(height: 12),

                                    _TermsTile(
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
                                        child: AnimatedSwitcher(
                                          duration: const Duration(milliseconds: 200),
                                          child: _isCheckingEmail
                                              ? Row(
                                            key: const ValueKey('loading'),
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
                                            key: const ValueKey('submit'),
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: const [
                                              Icon(Icons.celebration_rounded),
                                              SizedBox(width: 10),
                                              Text('Submit'),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),

                                    const SizedBox(height: 10),

                                    TextButton.icon(
                                      onPressed: _isCheckingEmail ? null : _resetForm,
                                      icon: const Icon(Icons.restore_rounded, color: Colors.white),
                                      label: const Text(
                                        'Reset form',
                                        style: TextStyle(color: Colors.white),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 14),

                          // Footer hint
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

            // Decorative lanterns (vector)
            const Positioned(top: 40, right: 18, child: Lantern(size: 56)),
            const Positioned(top: 100, right: 78, child: Lantern(size: 40)),
          ],
        ),
      ),
    );
  }
}

/* =========================
   BEAUTIFUL TẾT BACKGROUND
   - gradient + hoa mai/hoa đào pattern + bokeh
   - no assets needed
========================= */

class TetBackground extends StatelessWidget {
  const TetBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Gradient base
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFFB71C1C),
                Color(0xFFD32F2F),
                Color(0xFFFF6F00),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),

        // Soft bokeh circles
        Positioned.fill(
          child: CustomPaint(
            painter: BokehPainter(),
          ),
        ),

        // Blossom pattern
        Positioned.fill(
          child: Opacity(
            opacity: 0.65,
            child: CustomPaint(
              painter: BlossomPatternPainter(),
            ),
          ),
        ),

        // Bottom glow
        Positioned(
          left: -60,
          right: -60,
          bottom: -80,
          child: Container(
            height: 260,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(300),
              gradient: RadialGradient(
                colors: [
                  Colors.white.withOpacity(0.20),
                  Colors.transparent,
                ],
                radius: 0.9,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class BokehPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rnd = Random(7);
    for (int i = 0; i < 18; i++) {
      final r = rnd.nextDouble() * 50 + 18;
      final dx = rnd.nextDouble() * size.width;
      final dy = rnd.nextDouble() * size.height;
      final paint = Paint()
        ..color = Colors.white.withOpacity(0.05 + rnd.nextDouble() * 0.06)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
      canvas.drawCircle(Offset(dx, dy), r, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class BlossomPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rnd = Random(12);
    for (int i = 0; i < 36; i++) {
      final x = rnd.nextDouble() * size.width;
      final y = rnd.nextDouble() * size.height;
      final s = rnd.nextDouble() * 10 + 8;
      final isPeach = rnd.nextBool();

      _drawBlossom(
        canvas,
        Offset(x, y),
        s,
        petalColor: isPeach ? const Color(0xFFFFC1D6) : const Color(0xFFFFF2A6),
        centerColor: const Color(0xFFFFD54F),
      );
    }
  }

  void _drawBlossom(
      Canvas canvas,
      Offset c,
      double size, {
        required Color petalColor,
        required Color centerColor,
      }) {
    final petalPaint = Paint()..color = petalColor.withOpacity(0.55);
    final centerPaint = Paint()..color = centerColor.withOpacity(0.65);

    // 5 petals
    for (int i = 0; i < 5; i++) {
      final angle = (2 * pi / 5) * i;
      final dx = cos(angle) * size * 0.55;
      final dy = sin(angle) * size * 0.55;

      final rect = Rect.fromCenter(
        center: Offset(c.dx + dx, c.dy + dy),
        width: size * 0.95,
        height: size * 1.25,
      );

      canvas.save();
      canvas.translate(rect.center.dx, rect.center.dy);
      canvas.rotate(angle);
      canvas.translate(-rect.center.dx, -rect.center.dy);

      final rrect = RRect.fromRectAndRadius(rect, Radius.circular(size));
      canvas.drawRRect(rrect, petalPaint);

      canvas.restore();
    }

    canvas.drawCircle(c, size * 0.35, centerPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/* =========================
   DECORATIVE WIDGETS
========================= */

class Lantern extends StatelessWidget {
  final double size;
  const Lantern({super.key, required this.size});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size * 1.35),
      painter: LanternPainter(),
    );
  }
}

class LanternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Rope
    final rope = Paint()
      ..color = Colors.white.withOpacity(0.65)
      ..strokeWidth = 2;
    canvas.drawLine(Offset(w * 0.5, 0), Offset(w * 0.5, h * 0.12), rope);

    // Body gradient
    final rect = Rect.fromLTWH(w * 0.18, h * 0.12, w * 0.64, h * 0.72);
    final bodyPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFF3D00), Color(0xFFD50000)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(rect);

    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(w * 0.22));
    canvas.drawRRect(rrect, bodyPaint);

    // Highlight
    final hiPaint = Paint()..color = Colors.white.withOpacity(0.10);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.26, h * 0.18, w * 0.10, h * 0.54),
        Radius.circular(w * 0.12),
      ),
      hiPaint,
    );

    // Top/bottom caps
    final capPaint = Paint()..color = const Color(0xFFFFD54F).withOpacity(0.95);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.24, h * 0.10, w * 0.52, h * 0.10),
        Radius.circular(10),
      ),
      capPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.24, h * 0.78, w * 0.52, h * 0.10),
        Radius.circular(10),
      ),
      capPaint,
    );

    // Tassel
    final tasselPaint = Paint()
      ..color = const Color(0xFFFFD54F).withOpacity(0.9)
      ..strokeWidth = 2;
    canvas.drawLine(Offset(w * 0.5, h * 0.88), Offset(w * 0.5, h * 1.10), tasselPaint);

    for (int i = -2; i <= 2; i++) {
      canvas.drawLine(
        Offset(w * 0.5, h * 1.02),
        Offset(w * 0.5 + i * (w * 0.04), h * 1.20),
        tasselPaint..color = const Color(0xFFFFD54F).withOpacity(0.55),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _HeaderCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String badgeText;

  const _HeaderCard({
    required this.title,
    required this.subtitle,
    required this.badgeText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color: Colors.white.withOpacity(0.14),
        border: Border.all(color: Colors.white.withOpacity(0.22)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CircleAvatar(
            radius: 22,
            backgroundColor: Color(0xFFFFD54F),
            child: Icon(Icons.person_add_alt_1_rounded, color: Color(0xFF3A1D00)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    )),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: Colors.white.withOpacity(0.20)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.star_rounded, size: 16, color: Color(0xFFFFD54F)),
                        const SizedBox(width: 6),
                        Text(
                          badgeText,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white),
                        ),
                      ],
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

class _IconPill extends StatelessWidget {
  final IconData icon;
  final String text;

  const _IconPill({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withOpacity(0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: const Color(0xFFFFD54F)),
          const SizedBox(width: 8),
          Text(
            text,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _StrengthChip extends StatelessWidget {
  final String text;
  const _StrengthChip({required this.text});

  @override
  Widget build(BuildContext context) {
    final isWeak = text.contains('Weak');
    final isMedium = text.contains('Medium');

    Color bg;
    Color fg = const Color(0xFF3A1D00);

    if (text.endsWith('-')) {
      bg = Colors.white.withOpacity(0.55);
    } else if (isWeak) {
      bg = const Color(0xFFFFB4A9);
    } else if (isMedium) {
      bg = const Color(0xFFFFE082);
    } else {
      bg = const Color(0xFFB9F6CA);
    }

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.security_rounded, size: 16, color: fg),
            const SizedBox(width: 6),
            Text(text, style: TextStyle(color: fg, fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}

class _TermsTile extends StatelessWidget {
  final bool enabled;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _TermsTile({
    required this.enabled,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.20)),
      ),
      child: CheckboxListTile(
        value: value,
        onChanged: enabled ? (v) => onChanged(v ?? false) : null,
        controlAffinity: ListTileControlAffinity.leading,
        activeColor: const Color(0xFFFFD54F),
        checkColor: const Color(0xFF3A1D00),
        title: const Text(
          'I accept Terms & Conditions',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          'Required before submitting',
          style: TextStyle(color: Colors.white.withOpacity(0.85)),
        ),
      ),
    );
  }
}
