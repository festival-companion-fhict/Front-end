import 'package:flutter/material.dart';

import '../data/account.dart';
import '../data/taal.dart';
import '../theme/fb_theme.dart';
import '../widgets/common.dart';

/// Het inlogscherm van FestiBestie (komt vóór alles).
/// DEMO: elk e-mailadres met een wachtwoord werkt.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.onIngelogd});

  final VoidCallback onIngelogd;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _wachtwoord = TextEditingController();
  final _voornaam = TextEditingController();
  final _tussenvoegsel = TextEditingController();
  final _achternaam = TextEditingController();
  bool _fout = false;

  @override
  void dispose() {
    _email.dispose();
    _wachtwoord.dispose();
    _voornaam.dispose();
    _tussenvoegsel.dispose();
    _achternaam.dispose();
    super.dispose();
  }

  Future<void> _inloggen() async {
    final email = _email.text.trim();
    if (!email.contains('@') ||
        _wachtwoord.text.isEmpty ||
        _voornaam.text.trim().isEmpty ||
        _achternaam.text.trim().isEmpty) {
      setState(() => _fout = true);
      return;
    }
    await Account.inloggen(
      email,
      voor: _voornaam.text,
      tussen: _tussenvoegsel.text,
      achter: _achternaam.text,
    );
    widget.onIngelogd();
  }

  @override
  Widget build(BuildContext context) {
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
                    _Veld(
                      controller: _email,
                      hint: t('E-mail'),
                      toetsenbord: TextInputType.emailAddress,
                      onChanged: () => setState(() => _fout = false),
                    ),
                    const SizedBox(height: 10),
                    _Veld(
                      controller: _wachtwoord,
                      hint: t('Wachtwoord'),
                      geheim: true,
                      onChanged: () => setState(() => _fout = false),
                    ),
                    const SizedBox(height: 10),
                    _Veld(
                      controller: _voornaam,
                      hint: t('Voornaam'),
                      toetsenbord: TextInputType.name,
                      onChanged: () => setState(() => _fout = false),
                    ),
                    const SizedBox(height: 10),
                    // Tussenvoegsel (smal, mag leeg) + achternaam
                    Row(
                      children: [
                        SizedBox(
                          width: 110,
                          child: _Veld(
                            controller: _tussenvoegsel,
                            hint: t('Tussenv.'),
                            toetsenbord: TextInputType.name,
                            onChanged: () => setState(() => _fout = false),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _Veld(
                            controller: _achternaam,
                            hint: t('Achternaam'),
                            toetsenbord: TextInputType.name,
                            onChanged: () => setState(() => _fout = false),
                            onKlaar: _inloggen,
                          ),
                        ),
                      ],
                    ),
                    if (_fout) ...[
                      const SizedBox(height: 8),
                      Text(
                        t('Vul je e-mail, wachtwoord, voornaam en achternaam in.'),
                        style: fbTekst(13, color: FB.roze),
                      ),
                    ],
                    const SizedBox(height: 16),
                    Tap(
                      onTap: _inloggen,
                      child: Container(
                        height: 54,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: FB.lime,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          t('INLOGGEN'),
                          style: fbTekst(
                            15,
                            color: FB.nacht,
                            dik: true,
                            spacing: 2,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      t('Demo: elk e-mailadres met een wachtwoord werkt.'),
                      textAlign: TextAlign.center,
                      style: fbTekst(12, color: FB.grijs),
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

class _Veld extends StatelessWidget {
  const _Veld({
    required this.controller,
    required this.hint,
    required this.onChanged,
    this.geheim = false,
    this.toetsenbord,
    this.onKlaar,
  });

  final TextEditingController controller;
  final String hint;
  final VoidCallback onChanged;
  final bool geheim;
  final TextInputType? toetsenbord;
  final VoidCallback? onKlaar;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder rand(Color kleur) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: kleur),
    );
    return TextField(
      controller: controller,
      obscureText: geheim,
      keyboardType: toetsenbord,
      autocorrect: false,
      onChanged: (_) => onChanged(),
      onSubmitted: (_) => onKlaar?.call(),
      style: fbTekst(15),
      cursorColor: FB.lime,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: fbTekst(15, color: FB.grijs),
        filled: true,
        fillColor: FB.vak,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        enabledBorder: rand(FB.rand),
        focusedBorder: rand(FB.magenta),
      ),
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
