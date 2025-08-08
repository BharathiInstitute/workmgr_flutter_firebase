
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthGate extends StatefulWidget {
  final Widget Function(User user) builder;
  const AuthGate({super.key, required this.builder});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  Future<void> forgotPassword() async {
    if (email.isEmpty) {
      setState(() { err = 'Enter your email above first.'; });
      return;
    }
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      if (mounted) {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Password Reset'),
            content: Text('A password reset link has been sent to $email.'),
            actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK'))],
          ),
        );
      }
    } catch (e) {
      setState(() { err = 'Reset failed: $e'; });
    }
  }
  User? user;
  bool loading = true;
  String email = '';
  String password = '';
  String err = '';

  @override
  void initState() {
    super.initState();
    FirebaseAuth.instance.authStateChanges().listen((u) {
      setState(() { user = u; loading = false; });
    });
  }

  Future<void> emailSignIn() async {
    setState(() { err = ''; });
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(email: email, password: password);
    } catch (e) {
      setState(() { err = e.toString(); });
    }
  }

  Future<void> emailSignUp() async {
    setState(() { err = ''; });
    try {
      await FirebaseAuth.instance.createUserWithEmailAndPassword(email: email, password: password);
    } catch (e) {
      setState(() { err = e.toString(); });
    }
  }

  Future<void> googleSignIn() async {
    setState(() { err = ''; });
    try {
      final googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) return;
      final auth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(accessToken: auth.accessToken, idToken: auth.idToken);
      await FirebaseAuth.instance.signInWithCredential(credential);
    } catch (e) {
      setState(() { err = 'Google sign-in failed: $e'; });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (user == null) {
      return Scaffold(
        body: Center(
          child: Container(
            width: 360,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: const [BoxShadow(blurRadius: 12, color: Colors.black12)]),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Text('Work Manager — Sign in', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              TextField(decoration: const InputDecoration(labelText: 'Email'), onChanged: (v) => email = v),
              TextField(decoration: const InputDecoration(labelText: 'Password'), obscureText: true, onChanged: (v) => password = v),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: forgotPassword,
                  child: const Text('Forgot password?'),
                ),
              ),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(child: OutlinedButton(onPressed: emailSignIn, child: const Text('Sign in'))),
                const SizedBox(width: 8),
                Expanded(child: FilledButton(onPressed: emailSignUp, child: const Text('Sign up'))),
              ]),
              const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Text('or')),
              OutlinedButton(onPressed: googleSignIn, child: const Text('Continue with Google')),
              if (err.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 8), child: Text(err, style: const TextStyle(color: Colors.red, fontSize: 12))),
            ]),
          ),
        ),
      );
    }
    return widget.builder(user!);
  }
}
