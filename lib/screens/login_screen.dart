import 'package:flutter/material.dart';

import '../auth/auth_service.dart';
import '../data/account.dart';
import '../data/taal.dart';
import '../theme/fb_theme.dart';
import '../widgets/common.dart';

/// Het inlogscherm van FestiBestie.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.onIngelogd});

  final VoidCallback onIngelogd;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _busy = false;
  String? _fout;

  Future<void> _inloggen() async {
    if (!authService.supportsCurrentPlatform) return;

    setState(() {
      _busy = true;
      _fout = null;
    });

    try {
      await Account.inloggen();
      widget.onIngelogd();
    } on AuthFailure catch (error) {
      if (!mounted) return;
      setState(() {
        _fout = error.cancelled ? t('Aanmelden geannuleerd.') : error.message;
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final configIssues = EntraAuthConfig.fromEnvironment.configurationIssues;
    final supported = authService.supportsCurrentPlatform;
    final configured = configIssues.isEmpty;

    return Stack(
      fit: StackFit.expand,
      children: [
        const FbGloed(),
        SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Align(
                      alignment: Alignment.centerRight,
                      child: _TaalKnop(),
                    ),
                    Image.asset('assets/festibestie/logo_pas.png', height: 230),
                    const SizedBox(height: 22),
                    Text(
                      t('Log in om je festivals te zien.'),
                      textAlign: TextAlign.center,
                      style: fbTekst(15, color: FB.grijs),
                    ),
                    const SizedBox(height: 18),
                    if (!supported)
                      Text(
                        t(
                          'Microsoft-aanmelden is momenteel alleen beschikbaar op Android.',
                        ),
                        textAlign: TextAlign.center,
                        style: fbTekst(13, color: FB.grijs),
                      )
                    else if (!configured)
                      Text(
                        '${t('MSAL-configuratie ontbreekt:')} ${configIssues.join(', ')}',
                        textAlign: TextAlign.center,
                        style: fbTekst(13, color: FB.roze),
                      ),
                    if (_fout ?? Account.authError case final error?) ...[
                      const SizedBox(height: 12),
                      Text(
                        error,
                        textAlign: TextAlign.center,
                        style: fbTekst(13, color: FB.roze),
                      ),
                    ],
                    const SizedBox(height: 18),
                    Tap(
                      onTap: _busy || !supported || !configured
                          ? null
                          : _inloggen,
                      child: Container(
                        height: 54,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: FB.lime,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: _busy
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: FB.nacht,
                                ),
                              )
                            : Text(
                                t('AANMELDEN MET MICROSOFT'),
                                style: fbTekst(
                                  15,
                                  color: FB.nacht,
                                  dik: true,
                                  spacing: 1.5,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// NL | EN
class _TaalKnop extends StatelessWidget {
  const _TaalKnop();

  @override
  Widget build(BuildContext context) {
    Widget knop(String code) {
      final aan = Taal.huidig.value == code;
      return Tap(
        onTap: () => Taal.zet(code),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          child: Text(
            code.toUpperCase(),
            style: fbTekst(13, dik: true, color: aan ? Colors.white : FB.grijs),
          ),
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        knop('nl'),
        Text('|', style: fbTekst(13, color: FB.rand)),
        knop('en'),
      ],
    );
  }
}
