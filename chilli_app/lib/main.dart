import 'package:flutter/material.dart';

import 'core/storage/token_storage.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/chilli_detection/presentation/pages/home_scan_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Deteksi Penyakit Cabai',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      home: FutureBuilder<String?>(
        future: TokenStorage.getToken(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (snapshot.data != null && snapshot.data!.isNotEmpty) {
            return const HomeScanPage();
          }
          return const LoginPage();
        },
      ),
    );
  }
}
