import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../auth/auth_service.dart';
import '../data/account.dart';
import '../data/festivals.dart';
import '../data/taal.dart';
import '../theme/fb_theme.dart';
import 'common.dart';

/// De smalle balk links op het startscherm:
/// bovenin je account, onderin de festivals (van onder naar boven).
class FestivalBalk extends StatelessWidget {
  const FestivalBalk({
    super.key,
    required this.gekozen,
    required this.onKies,
    required this.onUitgelogd,
  });

  /// Zo breed is de balk. Het startscherm houdt hier rekening mee.
  static const double breedte = 54;

  final Festival gekozen;
  final ValueChanged<Festival> onKies;
  final VoidCallback onUitgelogd;

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    return Container(
      width: breedte,
      decoration: const BoxDecoration(
        // Donker met een vleugje neon onderin
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [FB.balk, FB.balk, Color(0xFF1A0B24)],
          stops: [0, 0.6, 1],
        ),
        border: Border(right: BorderSide(color: Color(0x14FFFFFF))),
      ),
      child: Column(
        children: [
          SizedBox(height: pad.top + 14),
          // Account
          Tap(
            onTap: () => toonAccount(context, onUitgelogd: onUitgelogd),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                'assets/festibestie/icoon.png',
                width: 38,
                height: 38,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: 24,
            height: 3,
            decoration: BoxDecoration(
              gradient: FB.holo,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Festivals: de lijst begint onderaan en loopt naar boven
          // De icoontjes worden zo groot dat ze allemaal passen
          // (maximaal 42, minimaal 30), ook op een kleine telefoon.
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) {
                final ruimte = box.maxHeight - pad.bottom - 26;
                final maat = (ruimte / festivals.length - 6).clamp(30.0, 42.0);
                return ListView(
                  reverse: true,
                  padding: EdgeInsets.only(bottom: pad.bottom + 14, top: 12),
                  children: [
                    for (final f in festivals)
                      _FestivalIcoon(
                        festival: f,
                        gekozen: f == gekozen,
                        maat: maat,
                        onTap: () => onKies(f),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FestivalIcoon extends StatelessWidget {
  const _FestivalIcoon({
    required this.festival,
    required this.gekozen,
    required this.onTap,
    this.maat = 42,
  });

  final Festival festival;
  final bool gekozen;
  final VoidCallback onTap;
  final double maat; // breedte en hoogte van het icoontje

  @override
  Widget build(BuildContext context) {
    final logo = festival.logo;
    final open = festival.open;
    final inKleur = open || gekozen;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Tap(
        onTap: onTap,
        child: Center(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Gekozen festival: regenboogrand zoals de streep op de pas
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: maat,
                height: maat,
                padding: const EdgeInsets.all(2.5),
                decoration: BoxDecoration(
                  gradient: gekozen ? FB.holo : null,
                  borderRadius: BorderRadius.circular(maat * 0.34),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    color: FB.nacht,
                    borderRadius: BorderRadius.circular(maat * 0.3),
                  ),
                  padding: EdgeInsets.all(gekozen ? 2 : 0),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(
                      maat * (gekozen ? 0.24 : 0.3),
                    ),
                    child: logo == null
                        ? ColoredBox(
                            color: FB.vak,
                            child: Center(
                              child: Text(festival.kort, style: fbKop(12)),
                            ),
                          )
                        : inKleur
                        ? Image.asset(logo, fit: BoxFit.cover)
                        // Op slot: grijs en wat zachter
                        : Opacity(
                            opacity: 0.5,
                            child: ColorFiltered(
                              colorFilter: fbGrijs,
                              child: Image.asset(logo, fit: BoxFit.cover),
                            ),
                          ),
                  ),
                ),
              ),
              // Klein klokje bij festivals die nog komen
              if (!open && !gekozen)
                Positioned(
                  right: -1,
                  bottom: -1,
                  child: Container(
                    width: 15,
                    height: 15,
                    decoration: BoxDecoration(
                      color: FB.nacht,
                      shape: BoxShape.circle,
                      border: Border.all(color: FB.rand),
                    ),
                    child: const Icon(
                      LucideIcons.clock,
                      size: 8,
                      color: FB.grijs,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Klein menu als je op je account tikt.
Future<void> toonAccount(
  BuildContext context, {
  required VoidCallback onUitgelogd,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: FB.vak,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (sheet) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    'assets/festibestie/icoon.png',
                    width: 48,
                    height: 48,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t('Ingelogd als'),
                        style: fbTekst(12, color: FB.grijs),
                      ),
                      Text(
                        Account.displayName.isEmpty
                            ? Account.username
                            : Account.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: fbTekst(16, dik: true),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Taal: NL | EN
            Row(
              children: [
                for (final code in ['nl', 'en']) ...[
                  Expanded(
                    child: Tap(
                      onTap: () {
                        Navigator.of(sheet).pop();
                        Taal.zet(code);
                      },
                      child: Container(
                        height: 46,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Taal.huidig.value == code
                              ? FB.lime
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: Taal.huidig.value == code
                                ? FB.lime
                                : FB.rand,
                          ),
                        ),
                        child: Text(
                          code == 'nl' ? 'NEDERLANDS' : 'ENGLISH',
                          style: fbTekst(
                            13,
                            dik: true,
                            spacing: 1.5,
                            color: Taal.huidig.value == code
                                ? FB.nacht
                                : Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (code == 'nl') const SizedBox(width: 10),
                ],
              ],
            ),
            const SizedBox(height: 10),
            Tap(
              onTap: () async {
                Navigator.of(sheet).pop();
                try {
                  await Account.uitloggen();
                  onUitgelogd();
                } on AuthFailure catch (error) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text(error.message)));
                  }
                }
              },
              child: Container(
                height: 50,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: FB.rand),
                ),
                child: Text(
                  t('UITLOGGEN'),
                  style: fbTekst(14, dik: true, spacing: 2),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
