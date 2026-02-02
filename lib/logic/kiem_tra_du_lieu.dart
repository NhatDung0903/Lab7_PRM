class KiemTraDuLieu {
  static String? batBuoc(String? value, String tenTruong) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return '$tenTruong is required';
    return null;
  }

  static String? email(String? value, {String? loiAsync}) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Email is required';
    if (!v.contains('@') || !v.contains('.')) return 'Enter a valid email';
    if (loiAsync != null) return loiAsync;
    return null;
  }

  static String? matKhau(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Password is required';
    if (v.length < 8) return 'Password must be at least 8 characters';
    if (!RegExp(r'[0-9]').hasMatch(v)) return 'Password must contain at least 1 digit';
    return null;
  }

  static String? xacNhanMatKhau(String? value, String matKhauGoc) {
    final v = value ?? '';
    if (v.isEmpty) return 'Confirm password is required';
    if (v != matKhauGoc) return 'Passwords do not match';
    return null;
  }

  // Bonus: hiển thị mức độ mạnh yếu cho dễ demo
  static String nhanDoManhMatKhau(String password) {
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
}
