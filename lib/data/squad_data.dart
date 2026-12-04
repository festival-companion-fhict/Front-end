import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/dq_theme.dart';
import 'account.dart';
import 'festival_data.dart';

/// Squads (groepen vrienden op het festival).
///
/// DEMO ZONDER DATABASE: alle squads worden op DIT apparaat bewaard.
/// Wil je testen met twee mensen? Log uit, log in met een ander
/// e-mailadres en vul de code in. Dan zitten jullie in dezelfde squad.
/// De code 'B7U-114' is een demo-squad met de vrienden uit festival_data.dart.
///
/// LATER (backend/database): vervang alleen de inhoud van [laad], [maak],
/// [doeMee] en [verlaat] door API-aanroepen. De schermen blijven hetzelfde.
class Squad {
  Squad._();

  /// Demo-squad die altijd bestaat.
  static const demoCode = 'B7U-114';

  /// Hoeveel mensen er maximaal in een squad mogen (jijzelf meegeteld).
  static const maxLeden = 10;

  /// Hoeveel mensen zitten er in deze squad (ook de demo-vrienden)?
  static int aantal(String squadCode) =>
      (_squads[squadCode]?.length ?? 0) +
      (squadCode == demoCode ? crew.length : 0);

  /// Zit jouw squad al vol?
  static bool get vol => code != null && aantal(code!) >= maxLeden;

  /// Alle squads: code -> lijst met leden {email, naam}.
  static Map<String, List<Map<String, String>>> _squads = {};

  /// Schermen luisteren hiernaar: verandert er iets, dan bouwen ze opnieuw.
  static final ValueNotifier<int> versie = ValueNotifier(0);

  /// Laatst bekende locaties van demoleden, bijgewerkt door de kaart.
  static final ValueNotifier<Map<String, String>> liveLocaties = ValueNotifier(
    const {},
  );
  static Timer? _demoLocatieTimer;
  static List<String> _demoLocatieOpties = const [];

  static bool _isMij(Map<String, String> lid) {
    if (Account.id.isNotEmpty && lid['id'] == Account.id) return true;
    return Account.username.isNotEmpty &&
        lid['email']?.toLowerCase() == Account.username.toLowerCase();
  }

  static String locatieVan(CrewMember lid) => lid.demoId.isEmpty
      ? lid.location
      : liveLocaties.value[lid.demoId] ?? lid.location;

  static void werkLiveLocatiesBij(Map<String, String> locaties) {
    liveLocaties.value = Map.unmodifiable(locaties);
  }

  static void volgDemoLocaties(Iterable<String> opties) {
    _demoLocatieOpties = opties.toSet().toList();
    if (_demoLocatieOpties.isEmpty) {
      stopDemoLocatiesVolgen();
      return;
    }

    _updateDemoLocaties();
    _demoLocatieTimer ??= Timer.periodic(
      const Duration(seconds: 15),
      (_) => _updateDemoLocaties(),
    );
  }

  static void stopDemoLocatiesVolgen() {
    _demoLocatieTimer?.cancel();
    _demoLocatieTimer = null;
    _demoLocatieOpties = const [];
    werkLiveLocatiesBij(const {});
  }

  static void _updateDemoLocaties() {
    final demoLeden = leden.where((lid) => lid.demoId.isNotEmpty).toList();
    if (demoLeden.isEmpty) {
      stopDemoLocatiesVolgen();
      return;
    }

    final vorigeLocaties = liveLocaties.value;
    final nieuweLocaties = <String, String>{};
    final gebruikteLocaties = <String>{};
    final random = Random();

    for (final lid in demoLeden) {
      var opties = _demoLocatieOpties
          .where(
            (locatie) =>
                locatie != vorigeLocaties[lid.demoId] &&
                !gebruikteLocaties.contains(locatie),
          )
          .toList();
      if (opties.isEmpty) {
        opties = _demoLocatieOpties
            .where((locatie) => locatie != vorigeLocaties[lid.demoId])
            .toList();
      }
      if (opties.isEmpty) opties = _demoLocatieOpties;

      final locatie = opties[random.nextInt(opties.length)];
      nieuweLocaties[lid.demoId] = locatie;
      gebruikteLocaties.add(locatie);
    }

    werkLiveLocatiesBij(nieuweLocaties);
  }

  /// Code van jouw squad. null = je zit nog niet in een squad.
  static String? get code {
    for (final e in _squads.entries) {
      if (e.value.any(_isMij)) return e.key;
    }
    return null;
  }

  static bool get heeftSquad => code != null;

  /// Wie zit er in je squad (zonder jezelf).
  static List<CrewMember> get leden {
    final mijnCode = code;
    if (mijnCode == null) return const [];
    final anderen = [
      for (final lid in _squads[mijnCode]!)
        if (!_isMij(lid))
          _alsCrew(
            lid['naam'] ?? '?',
            demoId: lid['email']?.startsWith('test-') == true
                ? lid['email']!
                : '',
          ),
    ];
    // De demo-squad heeft ook de demo-vrienden
    return mijnCode == demoCode ? [...crew, ...anderen] : anderen;
  }

  /// Bij het starten van de app: squads ophalen.
  static Future<void> laad() async {
    final prefs = await SharedPreferences.getInstance();
    final tekst = prefs.getString('squads');
    _squads = {};
    if (tekst != null) {
      final data = jsonDecode(tekst) as Map<String, dynamic>;
      _squads = {
        for (final e in data.entries)
          e.key: [
            for (final lid in e.value as List)
              Map<String, String>.from(lid as Map),
          ],
      };
    }
    _squads.putIfAbsent(demoCode, () => []);
  }

  /// Klopt de vorm van de code? 3 letters/cijfers, streepje, 3 cijfers.
  static bool geldigeCode(String tekst) =>
      RegExp(r'^[A-Z0-9]{3}-[0-9]{3}$').hasMatch(tekst);

  /// Nieuwe squad maken: je krijgt een eigen code om te delen.
  static Future<String> maak() async {
    const tekens = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789'; // geen O/0 en I/1
    final r = Random();
    String nieuw;
    do {
      final voor = List.generate(3, (_) => tekens[r.nextInt(tekens.length)]);
      nieuw = '${voor.join()}-${r.nextInt(900) + 100}';
    } while (_squads.containsKey(nieuw));
    _haalMijWeg();
    _squads[nieuw] = [_mij()];
    await _bewaar();
    return nieuw;
  }

  /// Meedoen met de squad van een vriend.
  /// Geeft een foutmelding terug, of null als het gelukt is.
  static Future<String?> doeMee(String squadCode) async {
    if (!_squads.containsKey(squadCode)) {
      return 'Deze squad bestaat niet. Check de code nog eens.';
    }
    if (aantal(squadCode) >= maxLeden) {
      return 'Deze squad is vol (max. 10 mensen).';
    }
    _haalMijWeg();
    _squads[squadCode]!.add(_mij());
    await _bewaar();
    return null;
  }

  /// Squad verlaten.
  static Future<void> verlaat() async {
    _haalMijWeg();
    await _bewaar();
  }

  static Map<String, String> _mij() {
    // Gebruik de geverifieerde weergavenaam, anders de MSAL-gebruikersnaam.
    final naam = Account.displayName.isNotEmpty
        ? Account.displayName.toUpperCase()
        : Account.username.split('@').first.toUpperCase();
    return {'id': Account.id, 'email': Account.username, 'naam': naam};
  }

  /// Haal jezelf uit je huidige squad.
  /// De squad zelf blijft bestaan, dus de code blijft geldig.
  static void _haalMijWeg() {
    for (final leden in _squads.values) {
      leden.removeWhere(_isMij);
    }
  }

  /// DEMO: zet een nep-vriend in je squad, om te testen zonder in te loggen.
  static Future<void> voegTestvriendToe() async {
    final mijnCode = code;
    if (mijnCode == null || vol) return; // geen squad, of al 10 mensen
    const namen = [
      'SAM',
      'NOOR',
      'LUCA',
      'JADE',
      'MILAN',
      'FENNA',
      'DAAN',
      'LIZ',
      'BRAM',
      'SIR GIDEON OFNIR THE ALL KNOWING',
      'PETER PINGUIN PANNKOEK',
      'FREDDY FAZBEAR',
      'BATHOLOMEW III BALTAHZARIUS BLACKHAND',
      'PIBBLES THE CAT',
      'LORD VOLDERMORT',
      'LAQUISHA BONODORIUS',
      'THE MOUNT EVEREST OF MOUNTAINS',
      'SIR REGINALD THE THIRD OF HIS NAME',
      'CORNELIUS WIGGLESWORTH MCBOTTHOMEW',
      'MF DOOM',
      'KLONT',
      'GOOBY MC GOOBERT',
      'GLORIOUS GILBERT THE GREAT',
      'LARRY DONNY NOODLE',
      'GIEL',
      'BOBR KURWA',
      'FABIAN',
      'EMI',
      'NANCO',
      'IMRAN',
      'MOAAD',
      'KARSTEN',
      'JUSTIN',
      'AHMED',
      'JOP',
      'DAVEY',
      'NILS',
      'TOM',
      'SENNE DE RUYTER',
      'JAN OONK',
      'MONIQUE VISSERS',
      'KARIN DIELEMANS',
      'DAAN JANSSEN',
      'GILGAMESH DESTROYER OF UNIVERSES',
      'PITA BROODJE',
      'SIR PETER OF THE HOUSE OF PETER',
      'KAKAPOOPOO',
      'Kikker Koning',
      'KANYE EAST',
      'CRUNCH WRAP SUPREME',
      'JAN HERTOG',
    ];
    final leden = _squads[mijnCode]!;
    final vrij = namen.where((n) => !leden.any((l) => l['naam'] == n)).toList();
    if (vrij.isEmpty) return;
    final naam = vrij[Random().nextInt(vrij.length)];
    leden.add({'email': 'test-${naam.toLowerCase()}', 'naam': naam});
    await _bewaar();
  }

  static Future<void> _bewaar() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('squads', jsonEncode(_squads));
    versie.value++;
  }

  /// Een lid tonen zoals de demo-vrienden (blokje met letters).
  static CrewMember _alsCrew(String naam, {String demoId = ''}) {
    const kleuren = [DQ.lime, DQ.cyan, DQ.orange, DQ.fuchsia, DQ.yellow];
    final kleur =
        kleuren[naam.codeUnits.fold(0, (a, b) => a + b) % kleuren.length];
    final letters = naam.replaceAll(RegExp('[^A-Z0-9]'), '');
    return CrewMember(
      letters.length >= 2 ? letters.substring(0, 2) : letters.padRight(2, '?'),
      naam,
      'HIDDEN', // locatie komt pas als de database er is
      kleur,
      darkText: kleur != DQ.fuchsia,
      demoId: demoId,
    );
  }
}
