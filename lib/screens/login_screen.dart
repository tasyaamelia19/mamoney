import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/app_provider.dart';
import 'dashboard_screen.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  
  bool _isLoginMode = true; 
  bool _isLoading = false;

  void _handleAuth() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Email dan Password tidak boleh kosong!")),
      );
      return;
    }

    setState(() => _isLoading = true);
    
    try {
      if (_isLoginMode) {
        // Mode Login
        final success = await ref.read(dbProvider).signIn(email, password);
        if (success && mounted) {
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const DashboardScreen()));
        } else {
          throw "Email atau Password salah!";
        }
      } else {
        // Mode Daftar (Halaman yang sama)
        await ref.read(dbProvider).signUp(email, password);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Daftar Berhasil! Silakan masuk.")),
          );
          setState(() => _isLoginMode = true); // Otomatis balik ke login
        }
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Column(
            children: [
              // Gambar Celengan Babi menggunakan Icon sistem agar tidak hilang/berubah lagi
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.pink[50],
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.savings, size: 80, color: Colors.pinkAccent),
              ),
              const SizedBox(height: 25),
              
              Text(
                _isLoginMode ? "Selamat Datang 😊" : "Daftar Akun Baru",
                style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Color(0xFF333333)),
              ),
              const SizedBox(height: 10),
              const Text(
                "Senang melihat Anda kembali! Yuk,cek keuanganmu hari ini",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, fontSize: 13, height: 1.5),
              ),
              const SizedBox(height: 40),
              
              // Input Alamat Email
              _buildRoundedInput(controller: _emailController, hint: "Alamat Email", icon: Icons.email_outlined),
              const SizedBox(height: 15),
              
              // Input Kata Sandi
              _buildRoundedInput(controller: _passwordController, hint: "Kata Sandi", icon: Icons.lock_outline, isPass: true),
              const SizedBox(height: 30),
              
              // Tombol Masuk/Daftar Utama
              _isLoading 
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: _handleAuth,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4A90E2),
                      minimumSize: const Size(double.infinity, 55),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                      elevation: 0,
                    ),
                    child: Text(
                      _isLoginMode ? "Masuk Sekarang" : "Daftar Sekarang",
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ),
              const SizedBox(height: 25),
              
              // Tombol Toggle antara Login & Daftar
              GestureDetector(
                onTap: () => setState(() => _isLoginMode = !_isLoginMode),
                child: Text(
                  _isLoginMode ? "Belum punya akun? Daftar di sini" : "Sudah punya akun? Login di sini",
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRoundedInput({required TextEditingController controller, required String hint, required IconData icon, bool isPass = false}) {
    return TextField(
      controller: controller,
      obscureText: isPass,
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: const Color(0xFF4A90E2), size: 22),
        hintText: hint,
        filled: true,
        fillColor: const Color(0xFFF5F9FF), // Warna biru muda sesuai mockup
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
        contentPadding: const EdgeInsets.symmetric(vertical: 18),
      ),
    );
  }
}