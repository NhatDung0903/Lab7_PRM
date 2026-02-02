class DichVuEmail {
  // Lab 7.4: giả lập API check email bằng Future.delayed
  static Future<bool> kiemTraEmailConTrong(String email) async {
    await Future.delayed(const Duration(seconds: 2));
    return !email.toLowerCase().startsWith('taken');
  }
}
