import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'light_cloud.dart';

class LightAccountPage extends StatefulWidget {
  const LightAccountPage({super.key});
  @override
  State<LightAccountPage> createState() => _LightAccountPageState();
}

class _LightAccountPageState extends State<LightAccountPage> {
  final email = TextEditingController();
  final password = TextEditingController();
  bool loading = false;
  bool create = false;
  bool reveal = false;
  String message = '';

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (email.text.trim().isEmpty || password.text.length < 8) {
      setState(() => message = 'Enter an email and a password with at least 8 characters.');
      return;
    }
    setState(() { loading = true; message = ''; });
    try {
      if (create) {
        final result = await lightSupabase.auth.signUp(
          email: email.text.trim(),
          password: password.text,
        );
        if (result.session == null) {
          message = 'Account created. Check your email to confirm it, then sign in.';
        } else {
          message = 'Your LIGHT account is ready.';
        }
      } else {
        await lightSupabase.auth.signInWithPassword(
          email: email.text.trim(),
          password: password.text,
        );
        message = 'Signed in successfully.';
      }
    } on AuthException catch (e) {
      message = e.message;
    } catch (_) {
      message = 'Could not reach LIGHT accounts. Check your connection and try again.';
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> signOut() async {
    await lightSupabase.auth.signOut();
    if (mounted) setState(() => message = 'Signed out.');
  }

  @override
  Widget build(BuildContext context) {
    final user = lightSupabase.auth.currentUser;
    return Scaffold(
      appBar: AppBar(title: const Text('LIGHT Account')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(22),
          children: [
            const SizedBox(height: 20),
            const Icon(Icons.cloud_outlined, size: 54),
            const SizedBox(height: 12),
            Text(user == null ? 'Your browser, synced.' : 'You are signed in',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(user?.email ?? 'Create a LIGHT account to use cloud sync.',
                textAlign: TextAlign.center),
            const SizedBox(height: 28),
            if (user == null) ...[
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: false, label: Text('Sign in')),
                  ButtonSegment(value: true, label: Text('Create account')),
                ],
                selected: {create},
                onSelectionChanged: (v) => setState(() { create = v.first; message = ''; }),
              ),
              const SizedBox(height: 18),
              TextField(
                controller: email,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: password,
                obscureText: !reveal,
                autofillHints: [create ? AutofillHints.newPassword : AutofillHints.password],
                decoration: InputDecoration(
                  labelText: 'Password (8+ characters)',
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    onPressed: () => setState(() => reveal = !reveal),
                    icon: Icon(reveal ? Icons.visibility_off : Icons.visibility),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: loading ? null : submit,
                child: Text(loading ? 'Please wait…' : create ? 'Create LIGHT account' : 'Sign in'),
              ),
            ] else ...[
              const ListTile(
                leading: Icon(Icons.sync),
                title: Text('Cloud sync setup'),
                subtitle: Text('Your account is connected. Sync options become available when cloud storage is configured.'),
              ),
              OutlinedButton(onPressed: signOut, child: const Text('Sign out')),
            ],
            if (message.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(message, textAlign: TextAlign.center),
            ],
            const SizedBox(height: 22),
            const Text(
              'Your account password is handled by Supabase Auth. LIGHT will not store it in its browser database.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
