import 'package:flutter/material.dart';
import 'package:msal_auth/msal_auth.dart';

import '../auth/external_id_demo_auth.dart';
import '../auth_config.dart';

class AuthDemoScreen extends StatefulWidget {
  const AuthDemoScreen({super.key, required this.config});

  final EntraAuthConfig config;

  @override
  State<AuthDemoScreen> createState() => _AuthDemoScreenState();
}

class _AuthDemoScreenState extends State<AuthDemoScreen> {
  final _auth = ExternalIdDemoAuth();
  bool _busy = false;
  DemoAuthSession? _session;
  String? _message;
  bool _messageIsError = false;

  Future<void> _signIn() async {
    setState(() {
      _busy = true;
      _message = null;
      _messageIsError = false;
    });

    try {
      final session = await _auth.signIn(widget.config);
      if (!mounted) return;
      setState(() {
        _session = session;
        _message = 'MSAL sign-in succeeded. Tokens are not displayed.';
      });
    } on MsalUserCancelException {
      if (!mounted) return;
      setState(() {
        _message = 'Sign-in was cancelled.';
        _messageIsError = false;
      });
    } on MsalException catch (error) {
      if (!mounted) return;
      setState(() {
        _message = error.message;
        _messageIsError = true;
      });
    } on StateError catch (error) {
      if (!mounted) return;
      setState(() {
        _message = error.message;
        _messageIsError = true;
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _signOut() async {
    setState(() {
      _busy = true;
      _message = null;
      _messageIsError = false;
    });

    try {
      await _auth.signOut();
      if (!mounted) return;
      setState(() {
        _session = null;
        _message = 'Signed out of the MSAL account.';
      });
    } on MsalUserCancelException {
      if (!mounted) return;
      setState(() {
        _message = 'Sign-out was cancelled; the account is still signed in.';
        _messageIsError = false;
      });
    } on MsalException catch (error) {
      if (!mounted) return;
      setState(() {
        _message = error.message;
        _messageIsError = true;
      });
    } on StateError catch (error) {
      if (!mounted) return;
      setState(() {
        _message = error.message;
        _messageIsError = true;
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final issues = widget.config.configurationIssues;

    return Scaffold(
      appBar: AppBar(title: const Text('Microsoft Entra sign-in demo')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              'Android sign-in proof of concept',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            const Text(
              'Uses the native MSAL Android SDK. MSAL manages its token cache; '
              'this demo does not display tokens or send them to an API.',
            ),
            const SizedBox(height: 24),
            if (issues.isNotEmpty) ...[
              const Text(
                'Configuration required',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text('Run with these Dart defines:'),
              for (final issue in issues)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text('• $issue'),
                ),
              const SizedBox(height: 16),
            ],
            const Text('Authority is configured for your workforce tenant.'),
            FilledButton(
              key: const Key('sign-in'),
              onPressed:
                  _busy || !widget.config.isConfigured || _session != null
                  ? null
                  : _signIn,
              child: const Text('Sign in with Entra'),
            ),
            if (_session case final session?) ...[
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  leading: Icon(Icons.verified_user),
                  title: Text('Authenticated'),
                  subtitle: Text(
                    '${session.displayName}\n'
                    'Access token expires: ${session.expiresOn.toLocal()}\n'
                    'Scopes: ${session.grantedScopes.join(', ')}',
                  ),
                ),
              ),
              OutlinedButton(
                key: const Key('sign-out'),
                onPressed: _busy ? null : _signOut,
                child: const Text('Sign out'),
              ),
            ],
            if (_message != null) ...[
              const SizedBox(height: 16),
              SelectableText(
                _message!,
                style: TextStyle(
                  color: _messageIsError
                      ? Theme.of(context).colorScheme.error
                      : null,
                ),
              ),
            ],
            if (_busy) ...[
              const SizedBox(height: 16),
              const Center(child: CircularProgressIndicator()),
            ],
          ],
        ),
      ),
    );
  }
}
