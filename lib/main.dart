import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_shell.dart';
import 'data/account.dart';
import 'data/instellingen.dart';
import 'data/live_locatie.dart';
import 'data/pushmeldingen.dart';
import 'data/profielfoto.dart';
import 'data/squad_data.dart';
import 'data/taal.dart';
import 'data/weer.dart';
import 'theme/dq_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Instellingen.laad(); // bewaarde aan/uit-keuzes ophalen
  await Taal.laad(); // NL of EN
  await Account.laad(); // is er al iemand ingelogd?
  await Profielfoto.laad(); // bewaarde profielfoto ophalen
  await Squad.laad(); // zat je al in een squad?
  Weer.start(); // het weer ophalen (en elke 15 min opnieuw)
  LiveLocatie.herstel(); // locatie weer aan als die de vorige keer aan stond
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const DefqonApp());
  Pushmeldingen.start(); // belangrijke updates als melding op je telefoon
}

class DefqonApp extends StatelessWidget {
  const DefqonApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Kies je een andere taal? Dan bouwt de app zich helemaal opnieuw op.
    return ValueListenableBuilder<String>(
      valueListenable: Taal.huidig,
      builder: (context, taal, _) => MaterialApp(
        key: ValueKey(taal),
        title: 'FestiBestie',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: const AppShell(),
      ),
    );
  }
}
