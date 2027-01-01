import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

class AuthPage extends StatelessWidget {
  const AuthPage({super.key});

  static AuthCredential? waiting;
  static String? waitingEmail;

  Future<void> signIn(BuildContext context, AuthProvider provider) async {
    try {
      final result = await FirebaseAuth.instance.signInWithPopup(provider);
      if (waiting != null && result.user?.email == waitingEmail) {
        await result.user?.linkWithCredential(waiting!);
        waiting = null;
      }
      if (!context.mounted) return;
      Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      String message = 'Login failed: ${e.code}';
      if (e.code == 'account-exists-with-different-credential') {
        waiting = e.credential;
        waitingEmail = e.email;
        message = 'This email already uses Google. Continue with Google once.';
      }
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green.shade50,
      appBar: AppBar(title: const Text('Sign in')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FilledButton(
              onPressed: () => signIn(context, GoogleAuthProvider()),
              child: const Text('Continue with Google'),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => signIn(
                context,
                GithubAuthProvider().addScope('user:email'),
              ),
              child: const Text('Continue with GitHub'),
            ),
          ],
        ),
      ),
    );
  }
}
