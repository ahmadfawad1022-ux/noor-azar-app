import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:eshop/features/home/presentation/views/main_view.dart';

const _url = 'https://hub.noorazar.af';
const _db = String.fromEnvironment('ODOO_DB');

// Session cookie for later API calls. Kept in memory only.
String? odooSession;

class LoginGate extends StatefulWidget {
  const LoginGate({super.key});
  @override
  State<LoginGate> createState() => _LoginGateState();
}

class _LoginGateState extends State<LoginGate> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  String? _error;
  bool _busy = false;

  Future<void> _login() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    String? error;
    try {
      final res = await http
          .post(Uri.parse('$_url/web/session/authenticate'),
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({
                'jsonrpc': '2.0',
                'method': 'call',
                'params': {
                  'db': _db,
                  'login': _email.text.trim(),
                  'password': _password.text,
                },
              }))
          .timeout(const Duration(seconds: 20));
      final uid = jsonDecode(res.body)['result']?['uid'];
      final cookie = RegExp(r'session_id=([^;]+)')
          .firstMatch(res.headers['set-cookie'] ?? '')
          ?.group(1);
      if (uid is int && cookie != null) {
        odooSession = cookie;
        _password.clear();
      } else {
        error = 'Sign in failed. Check your email and password.';
      }
    } catch (_) {
      error = 'Could not reach the server. Check your connection.';
    }
    if (mounted) {
      setState(() {
        _busy = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (odooSession != null) return const MainView();
    return Scaffold(
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.all(24), children: [
          const SizedBox(height: 60),
          Text('Noor Azar International Gateway',
              style: Theme.of(context).textTheme.headlineSmall),
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            autocorrect: false,
            decoration: const InputDecoration(labelText: 'Email'),
          ),
          TextField(
            controller: _password,
            obscureText: true,
            onSubmitted: (_) => _login(),
            decoration: const InputDecoration(labelText: 'Password'),
          ),
          const SizedBox(height: 20),
          if (_error != null) Text(_error!),
          FilledButton(
            onPressed: _busy ? null : _login,
            child: Text(_busy ? 'Signing in…' : 'Sign in'),
          ),
        ]),
      ),
    );
  }
}
