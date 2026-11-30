import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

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
  static const double breedte = 64;

  final Festival gekozen;
  final ValueChanged<Festival> onKies;
  final VoidCallback onUitgelogd;

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    return Container(
      width: breedte,
      decoration: const BoxDecoration(
        color: FB.balk,
        border: Border(right: BorderSide(color: Color(0xFF221D30))),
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
                width: 44,
                height: 44,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Container(width: 28, height: 2, color: const Color(0xFF221D30)),
          // Festivals: de lijst begint onderaan en loopt naar boven
          Expanded(
            child: ListView(
              reverse: true,
              padding: EdgeInsets.only(bottom: pad.bottom + 14, top: 12),
              children: [
                for (final f in festivals)
                  _FestivalIcoon(
                    festival: f,
                    gekozen: f == gekozen,
                    onTap: () => onKies(f),
                  ),
              ],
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
  });

  final Festival festival;
  final bool gekozen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final beeld = festival.beeld;
    final logo = festival.logo;
    final open = festival.open;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Tap(
        onTap: onTap,
        child: SizedBox(
          height: 44,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Wit streepje links = dit festival is gekozen
              Positioned(
                left: 0,
                top: gekozen ? 6 : 16,
                bottom: gekozen ? 6 : 16,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: gekozen ? 4 : 0,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.horizontal(
                      right: Radius.circular(4),
                    ),
                  ),
                ),
              ),
              Center(
                child: Container(
                  width: 44,
                  height: 44,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(
                      12,
                    ), // vierkant met ronde hoekjes
                    color: open
                        ? festival.kleur
                        : gekozen
                        ? festival.kleur.withValues(alpha: 0.45)
                        : const Color(0xFF221F2B),
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (logo != null)
                        // Echt logo (vierkant, met eigen achtergrond):
                        // op slot = grijs en iets doorzichtig
                        open || gekozen
                            ? Image.asset(logo, fit: BoxFit.cover)
                            : Opacity(
                                opacity: 0.55,
                                child: ColorFiltered(
                                  colorFilter: fbGrijs,
                                  child: Image.asset(logo, fit: BoxFit.cover),
                                ),
                              )
                      else if (beeld != null) ...[
                        Image.asset(beeld, fit: BoxFit.cover),
                        const ColoredBox(color: Color(0x66000000)),
                      ],
                      if (logo == null)
                        Center(
                          child: Text(
                            festival.kort,
                            style: fbKop(
                              12,
                              color: open || gekozen
                                  ? Colors.white
                                  : const Color(0xFF6E6880),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              // Slotje bij festivals die nog niet open zijn
              if (!open)
                Positioned(
                  right: 4,
                  bottom: -2,
                  child: Container(
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      color: FB.balk,
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFF221D30)),
                    ),
                    child: const Icon(
                      LucideIcons.lock,
                      size: 10,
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
                        Account.email,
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
            Tap(
              onTap: () async {
                Navigator.of(sheet).pop();
                await Account.uitloggen();
                onUitgelogd();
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
