import 'package:flutter/material.dart';
import '../main.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';

/// Screen 2 — Sign In / Create Account (Inline Validation + Demo Quick Access)
class AuthScreen extends StatefulWidget {
  final AppState appState;
  const AuthScreen({super.key, required this.appState});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController(text: 'maya.lin@vervefit.store');
  final _passCtrl = TextEditingController(text: 'vervefit123');
  bool _isSignUp = false;
  bool _obscure = true;

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    widget.appState.signIn(_emailCtrl.text.trim(), name: _isSignUp ? _nameCtrl.text : 'Maya Lin');
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => MainNavigationShell(appState: widget.appState)),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isSignUp ? 'Create Account' : 'Sign In')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Your measurements, synced everywhere.',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, height: 1.15),
              ),
              const SizedBox(height: 6),
              const Text(
                'Save body profiles, track orders, and enjoy free 30-day size exchanges.',
                style: TextStyle(fontSize: 13.5, color: VerveTheme.inkSecondary),
              ),
              const SizedBox(height: 20),
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: false, label: Text('Sign In')),
                  ButtonSegment(value: true, label: Text('Create Account')),
                ],
                selected: {_isSignUp},
                onSelectionChanged: (v) => setState(() => _isSignUp = v.first),
              ),
              const SizedBox(height: 18),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        if (_isSignUp) ...[
                          TextFormField(
                            controller: _nameCtrl,
                            decoration: const InputDecoration(labelText: 'Full Name', prefixIcon: Icon(Icons.person_outline)),
                            validator: (v) => (v == null || v.trim().length < 2) ? 'Enter your full name' : null,
                          ),
                          const SizedBox(height: 14),
                        ],
                        TextFormField(
                          controller: _emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(labelText: 'Email Address', prefixIcon: Icon(Icons.email_outlined)),
                          validator: (v) => (v == null || !v.contains('@')) ? 'Enter a valid email address' : null,
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _passCtrl,
                          obscureText: _obscure,
                          decoration: InputDecoration(
                            labelText: 'Password',
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              tooltip: _obscure ? 'Show password' : 'Hide password',
                              icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                              onPressed: () => setState(() => _obscure = !_obscure),
                            ),
                          ),
                          validator: (v) => (v == null || v.length < 6) ? 'Minimum 6 characters required' : null,
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _submit,
                            child: Text(_isSignUp ? 'Create Account & Continue' : 'Sign In'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Card(
                color: VerveTheme.primarySoft,
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: VerveTheme.primary,
                    child: Icon(Icons.fingerprint_rounded, color: Colors.white),
                  ),
                  title: const Text('Quick Demo Sign-In', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                  subtitle: const Text('Enter as Maya Lin (Active Fit: Size M)', style: TextStyle(fontSize: 12)),
                  trailing: TextButton(onPressed: _submit, child: const Text('Tap')),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => MainNavigationShell(appState: widget.appState)),
                    (_) => false,
                  ),
                  child: const Text('Continue as Guest →'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
