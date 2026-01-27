import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/app_colors.dart';
import 'home_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool isSignIn = true;
  bool isLoading = false;

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final jobController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    nameController.dispose();
    phoneController.dispose();
    jobController.dispose();
    super.dispose();
  }

  Future<void> handleAuth() async {
    if (emailController.text.isEmpty || passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Email and Password are required")),
      );
      return;
    }

    setState(() => isLoading = true);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    try {
      if (isSignIn) {
        // --- LOGIKA LOGIN ---
        await Supabase.instance.client.auth.signInWithPassword(
          email: emailController.text.trim(),
          password: passwordController.text.trim(),
        );
      } else {
        // --- LOGIKA REGISTER ---
        // Kita mengirim data ke 'data' (metadata) agar SQL Trigger di Supabase
        // bisa otomatis memasukkannya ke tabel public.profiles
        await Supabase.instance.client.auth.signUp(
          email: emailController.text.trim(),
          password: passwordController.text.trim(),
          data: {
            'full_name': nameController.text.trim(),
            'phone': phoneController.text.trim(),
            'job': jobController.text.trim(),
          },
        );

        messenger.showSnackBar(
          const SnackBar(content: Text("Registration successful! Please check your email or Sign In.")),
        );
        
        // Opsional: pindahkan ke tab Sign In setelah daftar
        setState(() => isSignIn = true);
        setState(() => isLoading = false);
        return; 
      }

      // Berpindah ke Home jika Login Berhasil
      navigator.pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );

    } on AuthException catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(e.message), backgroundColor: Colors.redAccent),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text("Error: $e"), backgroundColor: Colors.redAccent),
      );
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: AppColors.bgAuthGradient),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(30),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  Text(
                    isSignIn ? "Welcome back" : "Join us today",
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 26, 
                      fontWeight: FontWeight.bold, 
                      color: Colors.white,
                      letterSpacing: 1.1
                    ),
                  ),
                  const SizedBox(height: 40),
                  
                  // Tab Switcher
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      buildTab("Sign In", isSignIn, () => setState(() => isSignIn = true)),
                      const SizedBox(width: 30),
                      buildTab("Sign Up", !isSignIn, () => setState(() => isSignIn = false)),
                    ],
                  ),
                  const SizedBox(height: 30),

                  // Input Fields
                  textField(emailController, "Email", Icons.email, TextInputType.emailAddress),
                  const SizedBox(height: 15),
                  textField(passwordController, "Password", Icons.lock, TextInputType.text, obscure: true),
                  
                  if (!isSignIn) ...[
                    const SizedBox(height: 15),
                    textField(nameController, "Full Name", Icons.person, TextInputType.name),
                    const SizedBox(height: 15),
                    textField(phoneController, "Phone Number", Icons.phone, TextInputType.phone),
                    const SizedBox(height: 15),
                    textField(jobController, "Job", Icons.work, TextInputType.text),
                  ],

                  const SizedBox(height: 35),

                  // Submit Button
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.purpleBtn,
                      minimumSize: const Size(double.infinity, 55),
                      elevation: 4,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                    ),
                    onPressed: isLoading ? null : handleAuth,
                    child: isLoading
                        ? const SizedBox(
                            height: 20, 
                            width: 20, 
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                          )
                        : Text(
                            isSignIn ? "SIGN IN" : "CREATE ACCOUNT", 
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildTab(String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Text(
            label, 
            style: TextStyle(
              color: active ? Colors.white : Colors.white60, 
              fontWeight: FontWeight.bold,
              fontSize: 16
            )
          ),
          const SizedBox(height: 6),
          AnimatedContainer(
            duration: const Duration(milliseconds: 300), 
            height: 3, 
            width: active ? 40 : 0, 
            color: Colors.pinkAccent
          ),
        ],
      ),
    );
  }

  Widget textField(
    TextEditingController ctr, 
    String hint, 
    IconData icon, 
    TextInputType type,
    {bool obscure = false}
  ) {
    return TextField(
      controller: ctr,
      obscureText: obscure,
      keyboardType: type,
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: Colors.purple.shade300),
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.grey),
        filled: true,
        fillColor: Colors.white.withOpacity(0.9),
        contentPadding: const EdgeInsets.symmetric(vertical: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15), 
          borderSide: BorderSide.none
        ),
      ),
    );
  }
}