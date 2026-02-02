import 'package:flutter/material.dart';
import 'man_hinh/man_hinh_dang_ky.dart';

void main() => runApp(const UngDungLab7());

class UngDungLab7 extends StatelessWidget {
  const UngDungLab7({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Lab 7 - Signup (Tet UI)',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFD32F2F)),
      ),
      home: const ManHinhDangKy(),
    );
  }
}
