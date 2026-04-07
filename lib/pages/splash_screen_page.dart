import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'login_page.dart';

class SplashScreenPage extends StatefulWidget {
  const SplashScreenPage({super.key});

  @override
  State<SplashScreenPage> createState() => _SplashScreenPageState();
}

class _SplashScreenPageState extends State<SplashScreenPage> {
  String _statusMessage = 'Inisialisasi aplikasi...';
  bool _isConnected = false;

  // URL backend dari Vercel
  final String _backendUrl = 'https://be-smart-dorm-l1bqz7w7u-azrielnaufal763-9110s-projects.vercel.app';

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  /// ============================
  ///   CEK KONEKSI KE API BACKEND
  /// ============================
  ///
  /// Fungsi ini melakukan cek koneksi ke backend Vercel.
  /// Jika berhasil, lanjut ke LoginPage.
  /// Jika gagal, tetap bisa lanjut tapi dengan warning.
  Future<void> _initializeApp() async {
    try {
      setState(() => _statusMessage = 'Menghubungkan ke server...');

      // Cek koneksi ke API backend
      final response = await http.get(
        Uri.parse(_backendUrl),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200 || response.statusCode == 404) {
        // 200 = OK, 404 = server merespons (endpoint / tidak ada tapi server online)
        setState(() {
          _statusMessage = 'Backend terkoneksi!';
          _isConnected = true;
        });
      } else {
        setState(() {
          _statusMessage = 'Backend tidak tersedia, menggunakan fallback...';
          _isConnected = false;
        });
      }
    } catch (e) {
      // Koneksi gagal, tapi biarkan app tetap jalan dengan fallback
      setState(() {
        _statusMessage = 'Koneksi offline, gunakan akun dummy...';
        _isConnected = false;
      });
    }

    // Tunggu 2 detik sebelum navigasi ke LoginPage
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const LoginPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    const red = Color(0xFFD32F2F); // Warna merah yang benar

    return Scaffold(
      backgroundColor: Colors.white, // Background putih
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Logo dari asset - PATH YANG BENAR
              Image.asset(
                'assets/images/logoo.jpg', // HAPUS 'lib/' !!!
                width: 200,
                height: 200,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  // Fallback jika file tidak ditemukan
                  return Column(
                    children: [
                      const Icon(
                        Icons.lock_outline,
                        size: 100,
                        color: red,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'File tidak ditemukan: $error',
                        style: const TextStyle(fontSize: 10, color: Colors.red),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),
              const Text(
                'Smart Dorm Lock',
                style: TextStyle(
                  color: red,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Secure • Smart • Connected',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 32),
              const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(red),
              ),
              const SizedBox(height: 24),
              // Status message
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  _statusMessage,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _isConnected ? Colors.green : Colors.orange,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
