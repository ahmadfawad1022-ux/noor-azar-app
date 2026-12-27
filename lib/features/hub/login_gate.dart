import 'package:flutter/material.dart';
import 'package:eshop/features/home/presentation/views/main_view.dart';
import 'odoo_auth_service.dart';
import 'odoo_registration_view.dart';

class LoginGate extends StatefulWidget {
  const LoginGate({super.key});

  @override
  State<LoginGate> createState() => _LoginGateState();
}

class _LoginGateState extends State<LoginGate> {
  final _auth = OdooAuthService();
  final _email = TextEditingController();
  final _password = TextEditingController();
  String? _error;
  bool _busy = true;

  @override
  void initState() {
    super.initState();
    _restore();
  }

  Future<void> _restore() async {
    try {
      await _auth.restoreSession();
    } catch (_) {
      // Invalid or expired sessions return the user to sign in.
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _login() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await _auth.signIn(login: _email.text, password: _password.text);
      _password.clear();
    } on OdooAuthException catch (error) {
      _error = error.message;
    } catch (_) {
      _error = 'Could not reach Noor Azar Hub. Check your connection.';
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_busy) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_auth.isAuthenticated) return const MainView();
    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F2),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.all(24),
              children: [
                const SizedBox(height: 48),
                const Icon(Icons.storefront_rounded,
                    size: 56, color: Color(0xFF641D32)),
                const SizedBox(height: 20),
                Text('Noor Azar International Gateway',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: const Color(0xFF641D32),
                          fontWeight: FontWeight.w700,
                        )),
                const SizedBox(height: 8),
                const Text('Sign in with your Noor Azar account',
                    textAlign: TextAlign.center),
                const SizedBox(height: 32),
                TextField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  autocorrect: false,
                  decoration: const InputDecoration(labelText: 'Email or username'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _password,
                  obscureText: true,
                  onSubmitted: (_) => _login(),
                  decoration: const InputDecoration(labelText: 'Password'),
                ),
                const SizedBox(height: 16),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(_error!,
                        style: const TextStyle(color: Colors.red)),
                  ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF641D32),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: _busy ? null : _login,
                  child: Text(_busy ? 'Signing in…' : 'Sign in'),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFF641D32)),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const OdooRegistrationView()),
                  ),
                  child: const Text('Create an account'),
                ),
                const SizedBox(height: 16),
                const Text(
                  'New accounts must verify their email. Seller and institutional applications also require Registry Manager approval.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFF625B60), fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
