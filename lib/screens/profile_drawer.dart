import 'dart:ui';

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../app_shell.dart';
import '../data/taal.dart';
import '../theme/dq_theme.dart';
import '../data/account.dart';
import '../data/instellingen.dart';
import '../data/profielfoto.dart';
import '../widgets/common.dart';

/// Scherm 10: profielmenu dat van rechts inschuift.
class ProfileDrawer extends StatelessWidget {
  const ProfileDrawer({super.key, required this.close, required this.go});

  final VoidCallback close;
  final Go go;
  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final pad = MediaQuery.paddingOf(context);
    return Positioned.fill(
      child: Stack(
        children: [
          Positioned.fill(
            child: Tap(
              onTap: close,
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                child: const ColoredBox(color: Color(0xBB000000)),
              ),
            ),
          ),
          Positioned(
            top: 0,
            bottom: 0,
            right: 0,
            width: (width * 0.88).clamp(0, 390),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 1, end: 0),
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
              builder: (_, t, child) => FractionalTranslation(
                translation: Offset(t, 0),
                child: child,
              ),
              child: Container(
                decoration: const BoxDecoration(
                  color: DQ.dark,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black,
                      blurRadius: 70,
                      offset: Offset(-25, 0),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(20, 74 + pad.top, 20, 25),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Profielfoto: tik erop om een foto te kiezen
                          const Align(
                            alignment: Alignment.centerLeft,
                            child: _Profielfoto(),
                          ),
                          const SizedBox(height: 17),
                          Text(
                            'WEEKEND WARRIOR',
                            style: inter(8, spacing: 1.5, color: DQ.red),
                          ),
                          const SizedBox(height: 6),
                          // Toon de MSAL-weergavenaam, niet het e-mailadres.
                          Text(
                            Account.displayName.isEmpty
                                ? Account.username
                                : Account.displayName,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: bc(42, italic: true, height: 0.85),
                          ),
                          const SizedBox(height: 24),
                          Tap(
                            onTap: () {
                              go(DqPage.ticket);
                              close();
                            },
                            child: Container(
                              constraints: const BoxConstraints(minHeight: 65),
                              color: DQ.red,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              child: Row(
                                children: [
                                  const DqIcon(
                                    'ticket',
                                    size: 20,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          t('TOEGANG'),
                                          style: inter(
                                            7,
                                            weight: FontWeight.w500,
                                            color: Colors.white,
                                          ),
                                        ),
                                        Text(
                                          t('OPEN MIJN TICKET'),
                                          style: bc(18, color: Colors.white),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const DqIcon(
                                    'Pijl_rechts',
                                    size: 20,
                                    color: Colors.white,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Container(height: 1, color: const Color(0xFF3A3A3A)),
                          const _Instellingen(),
                        ],
                      ),
                    ),
                    Positioned(
                      right: 17,
                      top: 18 + pad.top,
                      child: OutlineSquare(
                        icon: LucideIcons.x,
                        size: 42,
                        borderColor: DQ.line2,
                        iconColor: Colors.white,
                        onTap: close,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// De instellingen met werkende aan/uit-schakelaars.
class _Instellingen extends StatefulWidget {
  const _Instellingen();

  @override
  State<_Instellingen> createState() => _InstellingenState();
}

class _InstellingenState extends State<_Instellingen> {
  static const _schakelaars = [
    'Meldingen',
    'Locatie delen met squad',
    'Offline festivaldata',
    'Tijdbalk bij live acts',
  ];

  Widget _regel(String tekst, Widget rechts) => Container(
    height: 58,
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: Color(0xFF3A3A3A))),
    ),
    child: Row(
      children: [
        Expanded(
          child: Text(
            t(tekst),
            style: inter(10, weight: FontWeight.w500, color: Colors.white),
          ),
        ),
        rechts,
      ],
    ),
  );

  /// Twee knopjes naast elkaar: NL | EN.
  Widget _taalKnoppen() => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final (code, naam) in const [('nl', 'NL'), ('en', 'EN')])
        Tap(
          onTap: () => Taal.zet(code),
          child: Container(
            width: 44,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Taal.huidig.value == code ? DQ.lime : Colors.transparent,
              border: Border.all(
                color: Taal.huidig.value == code ? DQ.lime : DQ.line2,
              ),
            ),
            child: Text(
              naam,
              style: inter(
                9,
                color: Taal.huidig.value == code ? DQ.dark : DQ.muted,
              ),
            ),
          ),
        ),
    ],
  );

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _regel('Taal', _taalKnoppen()),
      for (final naam in _schakelaars)
        _regel(
          naam,
          Schakelaar(
            aan: Instellingen.aan(naam),
            onChanged: (waarde) async {
              await Instellingen.zet(naam, waarde);
              setState(() {});
            },
          ),
        ),
    ],
  );
}

/// Het vak met je profielfoto (of je letters als je nog geen foto hebt).
/// Tik erop: foto maken, uit je galerij kiezen of weghalen.
class _Profielfoto extends StatelessWidget {
  const _Profielfoto();

  @override
  Widget build(BuildContext context) => Tap(
    onTap: () => _kies(context),
    child: ValueListenableBuilder<Uint8List?>(
      valueListenable: Profielfoto.foto,
      builder: (_, foto, _) => SizedBox(
        width: 85,
        height: 85,
        child: Stack(
          children: [
            Container(
              width: 77,
              height: 77,
              color: DQ.lime,
              alignment: Alignment.center,
              child: foto == null
                  // Nog geen eigen foto: een kat van internet
                  // (geen internet = je letters)
                  ? Image.network(
                      Profielfoto.katUrl,
                      width: 77,
                      height: 77,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Text(
                        Account.voorletters,
                        style: bc(25, color: DQ.dark),
                      ),
                    )
                  : Image.memory(
                      foto,
                      width: 77,
                      height: 77,
                      fit: BoxFit.cover,
                    ),
            ),
            // Klein camera-icoontje rechtsonder
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: DQ.dark,
                  border: Border.all(color: DQ.lime, width: 2),
                ),
                child: const Picto('Camera', size: 12, color: DQ.lime),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  /// Menu onderin: foto maken / galerij / verwijderen.
  Future<void> _kies(BuildContext context) async {
    final heeftFoto = Profielfoto.foto.value != null;
    final keuze = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: DQ.dark,
      shape: const RoundedRectangleBorder(),
      builder: (sheet) {
        Widget regel(
          String waarde,
          Object icoon,
          String tekst, {
          Color kleur = Colors.white,
        }) => Tap(
          onTap: () => Navigator.of(sheet).pop(waarde),
          child: Container(
            height: 56,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: DQ.line)),
            ),
            child: Row(
              children: [
                DqIcon(icoon, size: 18, color: kleur),
                const SizedBox(width: 14),
                Text(t(tekst), style: inter(11, color: kleur)),
              ],
            ),
          ),
        );
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                child: Text(t('PROFIELFOTO'), style: bc(24)),
              ),
              Container(height: 1, color: DQ.line),
              regel('camera', 'Camera', 'FOTO MAKEN'),
              regel('galerij', 'Gallerij', 'KIES UIT GALERIJ'),
              if (heeftFoto)
                regel(
                  'weg',
                  LucideIcons.trash2,
                  'FOTO VERWIJDEREN',
                  kleur: DQ.red,
                ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
    switch (keuze) {
      case 'camera':
        await Profielfoto.kies(ImageSource.camera);
      case 'galerij':
        await Profielfoto.kies(ImageSource.gallery);
      case 'weg':
        await Profielfoto.verwijder();
    }
  }
}
