import 'package:flutter/material.dart';

import '../services/auth_session.dart';

import 'dashboard_page.dart';
import 'signup_page.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static const navy = Color(0xFF15233B);
  static const teal = Color(0xFF397D73);

  final formKey = GlobalKey<FormState>();
  final name = TextEditingController();
  final password = TextEditingController();
  bool hidePassword = true;
  bool isLoggingIn = false;

  Future<void> _logIn() async {
    if (!formKey.currentState!.validate() || isLoggingIn) return;
    setState(() => isLoggingIn = true);
    final userName = name.text.trim();
    await AuthSession.save(userName);
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => DashboardPage(initialName: userName)),
      (_) => false,
    );
  }

  @override
  void dispose() {
    name.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBFCFE),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 29),
                child: Form(
                  key: formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 28),
                      const Center(child: _Logo()),
                      const SizedBox(height: 14),
                      const Center(
                        child: Text('Welcome back', style: _heading),
                      ),
                      const SizedBox(height: 10),
                      const Center(
                        child: Text(
                          'Sign in to keep your streak alive',
                          style: TextStyle(
                            color: Color(0xFF4F5E78),
                            fontSize: 15,
                          ),
                        ),
                      ),
                      const SizedBox(height: 29),
                      const Text('Name', style: _label),
                      const SizedBox(height: 8),
                      _Field(
                        controller: name,
                        hint: 'Enter your name',
                        icon: Icons.mail_outline_rounded,
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? 'Please enter your name'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('PASSWORD', style: _passwordLabel),
                          Text('Forgot?', style: _forgot),
                        ],
                      ),
                      const SizedBox(height: 6),
                      _Field(
                        controller: password,
                        hint: '••••••••',
                        icon: Icons.lock_outline_rounded,
                        obscure: hidePassword,
                        suffix: IconButton(
                          onPressed: () =>
                              setState(() => hidePassword = !hidePassword),
                          icon: Icon(
                            hidePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            color: navy,
                            size: 23,
                          ),
                        ),
                        validator: (value) => value == null || value.isEmpty
                            ? 'Please enter your password'
                            : null,
                      ),
                      const SizedBox(height: 26),
                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: ElevatedButton(
                          onPressed: _logIn,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: teal,
                            foregroundColor: Colors.black,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: isLoggingIn
                              ? const SizedBox.square(
                                  dimension: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text(
                                  'Log in',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 70,
              child: Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'New here? ',
                        style: TextStyle(
                          color: Color(0xFF647693),
                          fontSize: 14,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const SignUpScreen(),
                            ),
                          );
                        },
                        child: Text(
                          'Create account',
                          style: TextStyle(
                            color: teal,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static const _heading = TextStyle(
    color: navy,
    fontSize: 31,
    height: 1.15,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.8,
  );
  static const _label = TextStyle(
    color: navy,
    fontSize: 14,
    fontWeight: FontWeight.w700,
  );
  static const _passwordLabel = TextStyle(
    color: navy,
    fontSize: 12,
    fontWeight: FontWeight.w800,
    letterSpacing: 0.5,
  );
  static const _forgot = TextStyle(
    color: teal,
    fontSize: 12,
    fontWeight: FontWeight.w700,
  );
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 150,
      height: 150,
      child: Image.asset('assets/images/logo.png', fit: BoxFit.contain),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.controller,
    required this.hint,
    required this.icon,
    this.obscure = false,
    this.suffix,
    this.validator,
  });

  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool obscure;
  final Widget? suffix;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      validator: validator,
      style: const TextStyle(color: _LoginScreenState.navy, fontSize: 16),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Color(0xFF9BA2AF), fontSize: 15),
        prefixIcon: Icon(icon, color: _LoginScreenState.navy, size: 23),
        suffixIcon: suffix,
        filled: true,
        fillColor: const Color(0xFFFDFDFE),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 17,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE1E6EC)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: _LoginScreenState.teal,
            width: 1.4,
          ),
        ),
      ),
    );
  }
}
