import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'nexus_api.dart';
import 'main.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});
  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  static const storage = FlutterSecureStorage();
  bool checking = true;
  String? email;
  String? restoreError;

  @override
  void initState() {
    super.initState();
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    try {
      final token = await storage.read(key: 'nexus_access_token');
      if (token != null) {
        NexusApi.authToken = token;
        final api = NexusApi();
        try {
          final user = await api.currentUser();
          email = user['email']?.toString();
          restoreError = null;
        } catch (e) {
          final message = e.toString();
          if (message.contains('Session expired')) {
            await storage.delete(key: 'nexus_access_token');
            NexusApi.authToken = null;
          } else {
            restoreError = 'AI NEXUS cannot reach the server right now. Check your internet connection and retry. Your saved session has been kept.';
          }
        } finally {
          api.close();
        }
      }
    } catch (_) {
      restoreError = 'Unable to check your saved session. Please retry.';
    }
    if (mounted) setState(() => checking = false);
  }

  Future<void> _signedIn(String token, String userEmail) async {
    await storage.write(key: 'nexus_access_token', value: token);
    NexusApi.authToken = token;
    if (mounted) setState(() { email = userEmail; checking = false; });
  }

  Future<void> _signOut() async {
    await storage.delete(key: 'nexus_access_token');
    NexusApi.authToken = null;
    if (mounted) setState(() {
      email = null;
      restoreError = null;
      checking = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (checking) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (email != null) {
      return NexusHome(email: email!, onLogout: _signOut);
    }
    if (restoreError != null) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.cloud_off, size: 48, color: Colors.orangeAccent),
                    const SizedBox(height: 16),
                    const Text('Connection unavailable',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    Text(restoreError!, textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white70)),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: () {
                        setState(() { checking = true; restoreError = null; });
                        _restoreSession();
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry connection'),
                    ),
                    TextButton(
                      onPressed: _signOut,
                      child: const Text('Sign in with another account'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }
    return SignInPage(onSignedIn: _signedIn);
  }
}

class SignInPage extends StatefulWidget {
  final Future<void> Function(String token, String email) onSignedIn;
  const SignInPage({super.key, required this.onSignedIn});
  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final email = TextEditingController();
  final password = TextEditingController();
  final api = NexusApi();
  bool registering = false;
  bool busy = false;
  bool obscure = true;
  String? error;

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    api.close();
    super.dispose();
  }

  Future<void> submit() async {
    if (busy) return;
    final address = email.text.trim();
    final secret = password.text;
    if (!address.contains('@') || secret.length < 8) {
      setState(() => error = 'Enter a valid email and a password of at least 8 characters.');
      return;
    }
    setState(() { busy = true; error = null; });
    try {
      final result = registering
          ? await api.register(address, secret)
          : await api.login(address, secret);
      final user = Map<String, dynamic>.from(result['user'] as Map);
      await widget.onSignedIn(result['access_token'] as String, user['email'] as String);
    } catch (e) {
      if (mounted) setState(() => error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.auto_awesome, size: 58, color: Color(0xFF38BDF8)),
                  const SizedBox(height: 14),
                  const Text('AI NEXUS 10K', textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                  const SizedBox(height: 8),
                  Text(registering ? 'Create your secure account' : 'Sign in to your AI workspace',
                    textAlign: TextAlign.center, style: const TextStyle(color: Colors.white60)),
                  const SizedBox(height: 30),
                  TextField(controller: email, keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    decoration: const InputDecoration(labelText: 'Email address', prefixIcon: Icon(Icons.email_outlined))),
                  const SizedBox(height: 14),
                  TextField(controller: password, obscureText: obscure,
                    autofillHints: [registering ? AutofillHints.newPassword : AutofillHints.password],
                    decoration: InputDecoration(labelText: 'Password', prefixIcon: const Icon(Icons.lock_outline),
                      helperText: registering ? 'Use at least 8 characters.' : null,
                      suffixIcon: IconButton(onPressed: () => setState(() => obscure = !obscure),
                        icon: Icon(obscure ? Icons.visibility : Icons.visibility_off))),
                    onSubmitted: (_) => submit()),
                  if (error != null) ...[
                    const SizedBox(height: 12),
                    Text(error!, style: const TextStyle(color: Colors.orangeAccent)),
                  ],
                  const SizedBox(height: 22),
                  FilledButton(
                    onPressed: busy ? null : submit,
                    child: Padding(padding: const EdgeInsets.all(13),
                      child: busy ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                        : Text(registering ? 'Create account' : 'Sign in')),
                  ),
                  TextButton(
                    onPressed: busy ? null : () => setState(() { registering = !registering; error = null; }),
                    child: Text(registering ? 'Already have an account? Sign in' : 'New to AI NEXUS? Create account'),
                  ),
                  const SizedBox(height: 12),
                  const Text('Your password is stored as a salted hash on the server. Your session token is stored in Android secure storage.',
                    textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: Colors.white38)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
