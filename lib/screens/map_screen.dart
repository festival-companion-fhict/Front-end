import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../app_shell.dart';
import '../data/festival_data.dart';
import '../data/festival_locations.dart';
import '../data/festivaltijd.dart';
import '../data/looproute.dart';
import '../data/map_coordinates.dart';
import '../data/squad_data.dart';
import '../data/stage_status.dart';
import '../data/taal.dart';
import '../theme/dq_theme.dart';
import '../widgets/common.dart';
import '../widgets/festival_kaart.dart';

double _deg(double d) => d * math.pi / 180;

enum _LocationSettingsTarget { device, app }

class _MapSearchResult {
  const _MapSearchResult({
    required this.title,
    required this.subtitle,
    required this.position,
    this.stage,
    this.point,
    this.artiest = false,
  });

  final String title;
  final String subtitle;
  final Offset position;
  final KaartStage? stage;
  final KaartPunt? point;
  final bool artiest; // een artiest uit de line-up (gaat naar zijn stage)

  /// Kleur en pictogram van het vakje in de zoeklijst.
  (Color, String) get stijl {
    if (stage case final s?) return (s.kleur, artiest ? 'Hart' : 'Stages');
    final p = puntStijl[point!.soort] ?? puntStijl['SERVICE']!;
    return (p.$1, p.$2);
  }
}

/// Met welke categorie de kaart opent (bijv. 'DRUKTE' vanaf HOME).
String kaartStartFilter = '';

/// Welke plek gekozen is als de kaart opent (bijv. 'RED STAGE' vanaf een artiest).
String kaartStartSelectie = '';

/// Moet de looproute meteen aan staan als de kaart opent?
bool kaartStartRoute = false;

/// Route naar het dichtstbijzijnde punt van deze soort ('WATER', 'WC' of
/// 'EHBO'), bijv. vanaf de NEAR YOU-knoppen op home.
String kaartStartSoort = '';

/// Scherm 3: GROUND MAP – plattegrond van het terrein.
class MapScreen extends StatefulWidget {
  const MapScreen({super.key, required this.go, this.loadLocations});

  final Go go;
  final Future<List<FestivalLocation>> Function()? loadLocations;

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  /// Welke categorieën aan staan. Elke knop zet zijn eigen categorie aan/uit.
  final Set<String> _filters = {...alleKaartFilters};
  String _selected = 'RED STAGE';
  StreamSubscription<Position>? _locationSubscription;
  Offset? _userMapPoint;
  double? _locationAccuracy;
  String? _locationMessage;
  _LocationSettingsTarget? _locationSettingsTarget;
  bool _requestingLocation = false;
  List<KaartPunt> _kaartPunten = const [];
  bool _locatiesLaden = true;
  String? _locatiesFout;

  // Hoe ver de kaart is ingezoomd als je het scherm opent.
  final _kaartZoom = TransformationController(
    Matrix4.diagonal3Values(2.0, 2.0, 1.0)
      ..setTranslationRaw(-180.0, -160.0, 0.0),
  );

  // Looproute
  bool _routeAan = false;
  String _routeNaam = ''; // naar welke stage of welk punt
  Offset? _routePlek; // waar dat is (null = zoek de stage op naam)
  String? _zoekSoort; // of: naar het dichtstbijzijnde punt van deze soort
  LoopRoute? _route;
  (Offset, String)? _routeVoor; // voor welke plek + doel _route berekend is

  @override
  void initState() {
    super.initState();
    Squad.versie.addListener(_onSquadChanged);
    Squad.liveLocaties.addListener(_onLiveLocationsChanged);
    unawaited(_laadLocaties());
    // Komt de gebruiker van een andere pagina (bijv. een artiest)?
    // Van de homepagina via 'drukte'? Dan alleen stages + drukte aan
    if (kaartStartFilter.isNotEmpty) {
      _filters
        ..clear()
        ..addAll({'STAGES', kaartStartFilter});
    }
    if (kaartStartSelectie.isNotEmpty) {
      _selected = kaartStartSelectie;
      _routeNaam = kaartStartSelectie;
    }
    var routeMeteen = kaartStartRoute;
    // Vanaf NEAR YOU: route naar het dichtstbijzijnde water/wc/EHBO
    if (kaartStartSoort.isNotEmpty) {
      _zoekSoort = kaartStartSoort;
      if (alleKaartFilters.contains(kaartStartSoort)) {
        _filters.add(kaartStartSoort);
      }
      routeMeteen = true;
    }
    kaartStartFilter = '';
    kaartStartSelectie = '';
    kaartStartRoute = false;
    kaartStartSoort = '';
    // Paden inlezen voor de looproute
    Looproute.laad().then((_) {
      if (mounted) setState(() {});
    });
    if (routeMeteen) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _startRoute());
    }
  }

  Future<void> _laadLocaties() async {
    setState(() {
      _locatiesLaden = true;
      _locatiesFout = null;
    });
    try {
      final load = widget.loadLocations ?? laadFestivalLocaties;
      final locaties = await load();
      final punten = locaties
          .map(KaartPunt.vanafLocatie)
          .whereType<KaartPunt>()
          .toList();
      if (!mounted) return;
      setState(() {
        _kaartPunten = punten;
        _locatiesLaden = false;
      });
      _onSquadChanged();
    } on Object catch (error, stackTrace) {
      debugPrint('Festival locations failed to load: $error\n$stackTrace');
      if (!mounted) return;
      setState(() {
        _locatiesLaden = false;
        _locatiesFout = 'Locaties konden niet worden geladen: $error';
      });
    }
  }

  void _onSquadChanged() {
    final hasDemoMembers = Squad.leden.any(
      (member) => member.demoId.isNotEmpty,
    );
    if (hasDemoMembers && _kaartPunten.isNotEmpty) {
      Squad.volgDemoLocaties(_kaartPunten.map((point) => point.titel));
    } else {
      Squad.stopDemoLocatiesVolgen();
    }
  }

  void _onLiveLocationsChanged() {
    if (mounted) setState(() {});
  }

  Map<String, KaartPunt> get _demoLocations {
    final pointsByTitle = {
      for (final point in _kaartPunten) point.titel: point,
    };
    final locations = <String, KaartPunt>{};
    for (final entry in Squad.liveLocaties.value.entries) {
      final point = pointsByTitle[entry.value];
      if (point != null) locations[entry.key] = point;
    }
    return locations;
  }

  List<_MapSearchResult> get _zoekbarePlekken => [
    for (final stage in kaartStages)
      _MapSearchResult(
        title: stage.naam,
        subtitle: t('STAGE'),
        position: stage.vak.center,
        stage: stage,
      ),
    for (final point in _kaartPunten)
      _MapSearchResult(
        title: point.titel,
        subtitle: point.soort,
        position: point.plek,
        point: point,
      ),
  ];

  // ── ZOEKEN ── (zoekbalk met uitklap-paneel: categorieën + resultaten)
  final _zoekTekst = TextEditingController();
  final _zoekFocus = FocusNode();
  final _zoekLink = LayerLink();
  final _zoekPaneel = OverlayPortalController();
  final _zoekGroep = Object(); // zoekbalk + paneel horen bij elkaar
  String _zoekCategorie = ''; // '' = alles
  double _zoekBreedte = 0;
  Offset? _afstandenVoor; // voor welke plek de looptijden berekend zijn
  final Map<String, String> _afstanden = {};

  static const _zoekCategorieen = [
    ('STAGES', 'STAGE', 'Stages'),
    ('ETEN', 'ETEN', 'Eten'),
    ('DRINKEN', 'DRINKEN', 'Drinken'),
    ('WATER', 'WATER', 'Waterpunt'),
    ('WC', 'WC', 'Wc'),
    ('EHBO', 'EHBO', 'EHBO'),
  ];

  /// Wat er in de lijst komt: passend bij de zoektekst én de categorie.
  /// Typ je een naam uit de line-up, dan zie je ook die artiest.
  List<_MapSearchResult> get _zoekResultaten {
    final zoek = _zoekTekst.text.trim().toLowerCase();
    final artiesten = <_MapSearchResult>[
      if (zoek.isNotEmpty)
        for (final act in lineup.where(
          (a) =>
              a.dag == FestivalTijd.vandaag &&
              a.artist.toLowerCase().contains(zoek),
        ))
          if (kaartStages.where((s) => s.naam == act.kaartNaam).firstOrNull
              case final stage?)
            _MapSearchResult(
              title: act.artist,
              subtitle: '${act.kaartNaam} · ${act.time}',
              position: stage.vak.center,
              stage: stage,
              artiest: true,
            ),
    ];
    bool pastBijCategorie(_MapSearchResult r) => switch (_zoekCategorie) {
      '' => true,
      'STAGE' => r.stage != null,
      final soort => r.point?.soort == soort,
    };
    bool pastBijZoek(_MapSearchResult r) =>
        zoek.isEmpty ||
        r.title.toLowerCase().contains(zoek) ||
        r.subtitle.toLowerCase().contains(zoek) ||
        (r.point?.info.toLowerCase().contains(zoek) ?? false);
    return [
      ..._zoekbarePlekken.where(pastBijZoek),
      ...artiesten,
    ].where(pastBijCategorie).toList();
  }

  /// Looptijd vanaf jouw locatie (alleen als je locatie aan staat).
  String _looptijd(_MapSearchResult r) {
    final ik = _userMapPoint;
    if (ik == null || !Looproute.klaar) return '';
    if (_afstandenVoor != ik) {
      _afstanden.clear();
      _afstandenVoor = ik;
    }
    return _afstanden.putIfAbsent(r.title, () {
      final route = Looproute.bereken(ik, r.position);
      return route == null ? '' : '${route.minuten} MIN';
    });
  }

  void _openZoeken() {
    if (!_zoekPaneel.isShowing) setState(_zoekPaneel.show);
  }

  void _sluitZoeken() {
    _zoekFocus.unfocus();
    if (_zoekPaneel.isShowing) setState(_zoekPaneel.hide);
  }

  void _selecteerZoekresultaat(_MapSearchResult result) {
    _sluitZoeken();
    setState(() {
      _selected = result.stage?.naam ?? result.title;
      if (result.stage != null) {
        _filters.add('STAGES');
      } else {
        switch (result.point!.soort) {
          case 'ETEN':
            _filters.add('FOOD');
          case 'WATER':
            _filters.add('WATER');
          case 'WC':
            _filters.add('WC');
        }
      }
    });
    _centreerOp(result.position, zoom: 2);
    if (result.stage case final stage?) {
      toonStageInfo(context, stage, onRoute: _routeNaar);
    } else {
      final point = result.point!;
      toonPuntInfo(context, point, onRoute: _routeNaar);
    }
  }

  /// ROUTE: route aan (en locatie volgen als dat nog niet aan staat).
  Future<void> _startRoute() async {
    setState(() => _routeAan = true);
    final ik = _userMapPoint;
    if (ik != null) {
      _gecentreerd = true;
      _centreerOp(ik);
    } else {
      // Nog geen locatie: laat alvast zien waar je heen gaat
      _gecentreerd = false;
      if (_doel case (_, final plek)) _centreerOp(plek);
    }
    if (_locationSubscription == null) await _startLocationTracking();
  }

  /// ROUTE-knop in het info-scherm van een stage of punt.
  void _routeNaar(String naam, Offset plek) {
    setState(() {
      _selected = naam;
      _routeNaam = naam;
      _routePlek = plek;
      _zoekSoort = null;
    });
    _startRoute();
  }

  void _stopRoute() => setState(() {
    _routeAan = false;
    _zoekSoort = null;
  });

  /// Waar gaat de route heen? (naam, plek op de kaart)
  (String, Offset)? get _doel {
    final soort = _zoekSoort;
    if (soort != null) {
      // Dichtstbij jou, of (zonder locatie) dichtstbij de stage waar je bent
      final vanaf =
          _userMapPoint ??
          kaartStages
              .firstWhere((s) => s.naam == stageBij(laatsteKaartPlek))
              .vak
              .center;
      final p = dichtstbijzijnde(soort, vanaf, punten: _kaartPunten);
      return p == null ? null : (p.titel, p.plek);
    }
    if (_routePlek case final plek?) return (_routeNaam, plek);
    final stage = kaartStages.where((s) => s.naam == _routeNaam).firstOrNull;
    return stage == null ? null : (stage.naam, stage.vak.center);
  }

  Size _venster = Size.zero; // hoe groot het kaartvak op het scherm is
  Size _kaart = Size.zero; // hoe groot de kaart zelf is (vult het vak)
  bool _gecentreerd = false; // al naar je locatie geschoven?
  bool _beginGezet = false; // kaart bij openen al in het midden gezet?

  /// Schuif de kaart zo dat [punt] (pixels van de kaart) in het midden staat.
  void _centreerOp(Offset punt, {double zoom = 1.6}) {
    if (_kaart == Size.zero) return;
    final schaal = _kaart.width / festivalMapWidth * zoom;
    final x = (_venster.width / 2 - punt.dx * schaal).clamp(
      math.min(0.0, _venster.width - _kaart.width * zoom),
      0.0,
    );
    final y = (_venster.height / 2 - punt.dy * schaal).clamp(
      math.min(0.0, _venster.height - _kaart.height * zoom),
      0.0,
    );
    _kaartZoom.value = Matrix4.diagonal3Values(zoom, zoom, 1.0)
      ..setTranslationRaw(x.toDouble(), y.toDouble(), 0.0);
  }

  /// In- of uitzoomen rond het midden van wat je nu ziet.
  void _zoom(double factor) {
    final m = _kaartZoom.value;
    final huidig = m.getMaxScaleOnAxis();
    final nieuw = (huidig * factor).clamp(1.0, 4.0);
    // Welk punt van de kaart staat nu in het midden?
    final midden = Offset(
      (_venster.width / 2 - m.getTranslation().x) / huidig,
      (_venster.height / 2 - m.getTranslation().y) / huidig,
    );
    final kaartPunt = Offset(
      midden.dx / _kaart.width * festivalMapWidth,
      midden.dy / _kaart.height * festivalMapHeight,
    );
    _centreerOp(kaartPunt, zoom: nieuw);
  }

  /// De route van jouw plek naar het doel, over de paden.
  /// Wordt alleen opnieuw berekend als je locatie of het doel verandert.
  LoopRoute? get _huidigeRoute {
    final ik = _userMapPoint;
    final doel = _doel;
    if (!_routeAan || ik == null || doel == null || !Looproute.klaar) {
      return null;
    }
    if (_routeVoor != (ik, doel.$1)) {
      _route = Looproute.bereken(ik, doel.$2);
      _routeVoor = (ik, doel.$1);
    }
    return _route;
  }

  @override
  void dispose() {
    Squad.versie.removeListener(_onSquadChanged);
    Squad.liveLocaties.removeListener(_onLiveLocationsChanged);
    unawaited(_locationSubscription?.cancel());
    _meldingTimer?.cancel();
    _zoekTekst.dispose();
    _zoekFocus.dispose();
    _kaartZoom.dispose();
    super.dispose();
  }

  Future<void> _toggleLocationTracking() async {
    if (_requestingLocation) return;

    final subscription = _locationSubscription;
    if (subscription != null) {
      _locationSubscription = null;
      await subscription.cancel();
      if (!mounted) return;
      setState(() {
        _routeAan = false;
        _userMapPoint = null;
        _locationAccuracy = null;
        _locationMessage = 'Locatie volgen gestopt.';
        _locationSettingsTarget = null;
      });
      return;
    }

    await _startLocationTracking();
  }

  Future<void> _startLocationTracking() async {
    setState(() {
      _requestingLocation = true;
      _locationMessage = 'Je locatie wordt opgehaald…';
      _locationSettingsTarget = null;
      _userMapPoint = null;
      _locationAccuracy = null;
    });

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!mounted) return;
      if (!serviceEnabled) {
        setState(() {
          _locationMessage =
              'Locatieservices staan uit. Schakel locatie in op je apparaat.';
          _locationSettingsTarget = _LocationSettingsTarget.device;
        });
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (!mounted) return;

      if (permission == LocationPermission.denied) {
        setState(() {
          _locationMessage =
              'Locatietoestemming geweigerd. Sta locatie toe om je positie op de kaart te zien.';
        });
        return;
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _locationMessage =
              'Locatietoestemming permanent geweigerd. Schakel toegang in via Instellingen.';
          _locationSettingsTarget = _LocationSettingsTarget.app;
        });
        return;
      }

      if (permission == LocationPermission.unableToDetermine) {
        setState(() {
          _locationMessage =
              'Locatietoestemming kan niet worden vastgesteld. Controleer de app-instellingen.';
          _locationSettingsTarget = _LocationSettingsTarget.app;
        });
        return;
      }

      await _locationSubscription?.cancel();
      if (!mounted) return;
      _locationSubscription =
          Geolocator.getPositionStream(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high,
              distanceFilter: 5,
            ),
          ).listen(
            (position) {
              final point = latLonNaarKaart(
                position.latitude,
                position.longitude,
              );
              if (!mounted) return;
              if (point != null) laatsteKaartPlek = point;
              // Eerste keer je locatie met de route aan: kaart naar jou toe
              if (point != null && _routeAan && !_gecentreerd) {
                _gecentreerd = true;
                _centreerOp(point);
              }
              setState(() {
                _userMapPoint = point;
                _locationAccuracy = position.accuracy;
                _locationMessage = point == null
                    ? 'Je bent buiten het in kaart gebrachte terrein.'
                    : null;
                _locationSettingsTarget = null;
              });
            },
            onError: (Object error, StackTrace stackTrace) {
              debugPrint('Location stream failed: $error\n$stackTrace');
              final failedSubscription = _locationSubscription;
              _locationSubscription = null;
              unawaited(failedSubscription?.cancel());
              if (!mounted) return;
              setState(() {
                _userMapPoint = null;
                _locationAccuracy = null;
                _locationMessage = 'Locatie kon niet worden opgehaald.';
                _locationSettingsTarget = null;
              });
            },
          );
      if (_userMapPoint == null && mounted) {
        setState(() => _locationMessage = 'Wachten op GPS-signaal…');
      }
    } on PlatformException catch (error, stackTrace) {
      debugPrint('Location setup failed: $error\n$stackTrace');
      if (mounted) {
        setState(() {
          _locationMessage = 'Locatie kon niet worden opgehaald.';
          _locationSettingsTarget = null;
        });
      }
    } finally {
      if (mounted) setState(() => _requestingLocation = false);
    }
  }

  Future<void> _openLocationSettings() async {
    final target = _locationSettingsTarget;
    if (target == null) return;

    try {
      final opened = target == _LocationSettingsTarget.device
          ? await Geolocator.openLocationSettings()
          : await Geolocator.openAppSettings();
      if (!opened && mounted) {
        setState(() {
          _locationMessage = 'Instellingen konden niet worden geopend.';
          _locationSettingsTarget = null;
        });
      }
    } on PlatformException catch (error, stackTrace) {
      debugPrint('Could not open location settings: $error\n$stackTrace');
      if (mounted) {
        setState(() {
          _locationMessage = 'Instellingen konden niet worden geopend.';
          _locationSettingsTarget = null;
        });
      }
    }
  }

  // Rustige knoppen op de kaart: donker vlak, dunne grijze rand
  static const _vlak = Color(0xD90B0B0B);
  static const _rand = Color(0xFF2E2E2E);

  /// Locatieknop: grijs = uit, lime = aan (met hoe nauwkeurig eronder).
  Widget _locatieKnop() {
    final aan = _locationSubscription != null;
    return Tooltip(
      message: t(aan ? 'STOP LOCATIEVOLGEN' : 'VOLG MIJN LOCATIE'),
      child: Tap(
        onTap: _requestingLocation ? null : _toggleLocationTracking,
        child: Container(
          width: 40,
          height: aan && _locationAccuracy != null ? 46 : 40,
          decoration: BoxDecoration(
            color: _vlak,
            border: Border.all(color: _rand),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (_requestingLocation)
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: DQ.muted,
                  ),
                )
              else
                Icon(
                  LucideIcons.locateFixed,
                  size: 16,
                  color: aan ? DQ.lime : DQ.muted,
                ),
              if (aan && _locationAccuracy != null) ...[
                const SizedBox(height: 2),
                Text(
                  '±${_locationAccuracy!.round()} M',
                  style: inter(5.5, color: DQ.muted),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// Route linksboven: doel, meters en minuten, en een kruisje om te stoppen.
  Widget _routeLabel() {
    final r = _huidigeRoute;
    final naam = _doel?.$1 ?? _routeNaam;
    return Container(
      height: 40,
      padding: const EdgeInsets.only(left: 10),
      decoration: BoxDecoration(
        color: _vlak,
        border: Border.all(color: _rand),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(LucideIcons.navigation, size: 12, color: DQ.lime),
          const SizedBox(width: 8),
          Flexible(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  naam,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: bc(14, color: Colors.white, height: 1),
                ),
                Text(
                  r == null
                      ? t('WACHTEN OP JE LOCATIE...')
                      : '${r.afstandTekst} · ${r.minuten} MIN',
                  style: inter(6, color: DQ.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Tooltip(
            message: t('STOP ROUTE'),
            child: Tap(
              onTap: _stopRoute,
              child: Container(
                width: 34,
                height: 38,
                decoration: const BoxDecoration(
                  border: Border(left: BorderSide(color: _rand)),
                ),
                child: const Icon(LucideIcons.x, size: 14, color: DQ.muted),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Meldingen linksonder: verdwijnen na 3 seconden, behalve als je iets
  // moet doen (locatie aanzetten in de instellingen).
  String? _getoondeMelding;
  String? _laatsteMelding;
  Timer? _meldingTimer;

  void _volgMelding() {
    final melding = _locationMessage;
    if (melding == _laatsteMelding) return;
    _laatsteMelding = melding;
    _meldingTimer?.cancel();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() => _getoondeMelding = melding);
      if (melding != null) {
        _meldingTimer = Timer(const Duration(seconds: 3), () {
          if (mounted) setState(() => _getoondeMelding = null);
        });
      }
    });
  }

  Widget? _melding() {
    final blijft = _locationSettingsTarget != null;
    final tekst = blijft ? _locationMessage : _getoondeMelding;
    if (tekst == null) return null;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: _vlak,
        border: Border.all(color: _rand),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(LucideIcons.info, size: 12, color: DQ.muted),
              const SizedBox(width: 7),
              Flexible(
                child: Text(t(tekst), style: inter(7, color: DQ.paper)),
              ),
            ],
          ),
          if (blijft)
            TextButton(
              onPressed: _openLocationSettings,
              style: TextButton.styleFrom(
                foregroundColor: DQ.lime,
                padding: EdgeInsets.zero,
                minimumSize: const Size(0, 30),
                alignment: Alignment.centerLeft,
              ),
              child: Text(
                t(
                  _locationSettingsTarget == _LocationSettingsTarget.app
                      ? 'APP-INSTELLINGEN OPENEN'
                      : 'LOCATIE-INSTELLINGEN OPENEN',
                ),
                style: inter(7, weight: FontWeight.w800, color: DQ.lime),
              ),
            ),
        ],
      ),
    );
  }

  /// De zoekbalk met uitklap-pijltje. Het paneel klapt over de kaart heen.
  Widget _zoekBalk() {
    final open = _zoekPaneel.isShowing;
    final actief = _zoekCategorieen
        .where((c) => c.$2 == _zoekCategorie)
        .firstOrNull;
    return LayoutBuilder(
      builder: (context, box) {
        _zoekBreedte = box.maxWidth;
        return CompositedTransformTarget(
          link: _zoekLink,
          child: OverlayPortal(
            controller: _zoekPaneel,
            overlayChildBuilder: (_) => CompositedTransformFollower(
              link: _zoekLink,
              targetAnchor: Alignment.bottomLeft,
              showWhenUnlinked: false,
              child: Align(
                alignment: Alignment.topLeft,
                child: SizedBox(
                  width: _zoekBreedte,
                  child: TapRegion(
                    groupId: _zoekGroep,
                    child: Material(
                      type: MaterialType.transparency,
                      child: _zoekPaneelInhoud(),
                    ),
                  ),
                ),
              ),
            ),
            child: TapRegion(
              groupId: _zoekGroep,
              onTapOutside: (_) => _sluitZoeken(),
              child: Container(
                height: 46,
                decoration: BoxDecoration(
                  color: const Color(0xFF121212),
                  border: Border.all(color: open ? DQ.paper : DQ.line2),
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 12),
                    const Icon(LucideIcons.search, size: 16, color: DQ.muted),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _zoekTekst,
                        focusNode: _zoekFocus,
                        onTap: _openZoeken,
                        onChanged: (_) => setState(_zoekPaneel.show),
                        style: inter(
                          11,
                          weight: FontWeight.w600,
                          color: Colors.white,
                        ),
                        cursorColor: DQ.lime,
                        decoration: InputDecoration(
                          isDense: true,
                          border: InputBorder.none,
                          hintText: t('Zoek stage, artiest, eten…'),
                          hintStyle: inter(
                            11,
                            weight: FontWeight.w500,
                            color: const Color(0xFF656565),
                          ),
                        ),
                      ),
                    ),
                    // Gekozen categorie als labeltje, met kruisje om te wissen
                    if (actief != null)
                      Tap(
                        onTap: () => setState(() => _zoekCategorie = ''),
                        child: Container(
                          height: 26,
                          padding: const EdgeInsets.symmetric(horizontal: 7),
                          color: DQ.paper,
                          child: Row(
                            children: [
                              DqIcon(actief.$3, size: 11, color: DQ.dark),
                              const SizedBox(width: 4),
                              Text(
                                t(actief.$1),
                                style: inter(7, color: DQ.dark),
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                LucideIcons.x,
                                size: 11,
                                color: DQ.dark,
                              ),
                            ],
                          ),
                        ),
                      ),
                    // Uitklap-pijltje
                    Tap(
                      onTap: open ? _sluitZoeken : _openZoeken,
                      child: SizedBox(
                        width: 44,
                        height: 44,
                        child: Icon(
                          open
                              ? LucideIcons.chevronUp
                              : LucideIcons.chevronDown,
                          size: 18,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// Het uitklap-paneel: categorieën + resultaten.
  Widget _zoekPaneelInhoud() {
    final resultaten = _zoekResultaten;
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF151515),
        border: Border(
          left: BorderSide(color: DQ.paper),
          right: BorderSide(color: DQ.paper),
          bottom: BorderSide(color: DQ.paper),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(t('CATEGORIE'), style: inter(7, spacing: 1.3, color: DQ.muted)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final (label, soort, picto) in _zoekCategorieen)
                Tap(
                  onTap: () => setState(
                    () => _zoekCategorie = _zoekCategorie == soort ? '' : soort,
                  ),
                  child: Container(
                    height: 36,
                    padding: const EdgeInsets.symmetric(horizontal: 9),
                    decoration: BoxDecoration(
                      color: _zoekCategorie == soort
                          ? DQ.paper
                          : Colors.transparent,
                      border: Border.all(
                        color: _zoekCategorie == soort ? DQ.paper : DQ.line2,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        DqIcon(
                          picto,
                          size: 12,
                          color: _zoekCategorie == soort ? DQ.dark : DQ.muted,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          t(label),
                          style: inter(
                            8,
                            weight: FontWeight.w800,
                            color: _zoekCategorie == soort ? DQ.dark : DQ.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            '${resultaten.length} ${t('RESULTATEN')}',
            style: inter(7, spacing: 1.3, color: DQ.muted),
          ),
          const SizedBox(height: 4),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 260),
            child: ListView(
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              children: [
                for (final r in resultaten)
                  Tap(
                    onTap: () => _selecteerZoekresultaat(r),
                    child: Container(
                      height: 46,
                      decoration: const BoxDecoration(
                        border: Border(bottom: BorderSide(color: DQ.line)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 26,
                            height: 26,
                            color: r.stijl.$1,
                            child: DqIcon(r.stijl.$2, size: 15, color: DQ.dark),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  r.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: bc(
                                    16,
                                    color: Colors.white,
                                    height: 1.1,
                                  ),
                                ),
                                // Bij een artiest: op welke stage en hoe laat
                                if (r.artiest)
                                  Text(
                                    r.subtitle,
                                    style: inter(7, color: DQ.muted),
                                  ),
                              ],
                            ),
                          ),
                          Text(_looptijd(r), style: inter(8, color: DQ.muted)),
                          const SizedBox(width: 6),
                          const Icon(
                            LucideIcons.chevronRight,
                            size: 14,
                            color: Color(0xFF555555),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (resultaten.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Text(
                      t('Niets gevonden.'),
                      style: inter(
                        10,
                        weight: FontWeight.w500,
                        color: DQ.muted,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static const _knoppen = [
    ('STAGES', 'Stages'),
    ('FOOD', 'Eten'),
    ('WATER', 'Waterpunt'),
    ('WC', 'Wc'),
    ('DRUKTE', 'Menigde'),
    ('VRIENDEN', 'Crew'),
  ];

  @override
  Widget build(BuildContext context) {
    _volgMelding();
    // Geen pagina die op en neer scrolt: de kaart vult het scherm.
    // Zo schudt er niks als je de kaart verschuift of je locatie bijwerkt.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const PageHeading(
                kicker: 'YOU ARE HERE',
                title: 'GROUND MAP',
                titleSize: 34,
              ),
              const SizedBox(height: 8),
              _zoekBalk(),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final (name, icon) in _knoppen)
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: Tap(
                          // Nog een keer tikken = filter uit (alles zien)
                          onTap: () => setState(
                            () => _filters.contains(name)
                                ? _filters.remove(name)
                                : _filters.add(name),
                          ),
                          child: Container(
                            height: 34,
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            decoration: BoxDecoration(
                              color: _filters.contains(name)
                                  ? DQ.paper
                                  : const Color(0xFF121212),
                              border: Border.all(
                                color: _filters.contains(name)
                                    ? DQ.paper
                                    : DQ.line2,
                              ),
                            ),
                            child: Row(
                              children: [
                                DqIcon(
                                  icon,
                                  size: 14,
                                  color: _filters.contains(name)
                                      ? DQ.dark
                                      : DQ.muted,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  t(name),
                                  style: inter(
                                    8,
                                    weight: FontWeight.w800,
                                    color: _filters.contains(name)
                                        ? DQ.dark
                                        : DQ.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) {
              // De kaart vult het hele vak (je schuift hem heen en weer)
              final venster = box.biggest;
              var kaart = Size(
                venster.height * festivalMapWidth / festivalMapHeight,
                venster.height,
              );
              if (kaart.width < venster.width) {
                kaart = Size(
                  venster.width,
                  venster.width * festivalMapHeight / festivalMapWidth,
                );
              }
              _venster = venster;
              _kaart = kaart;
              if (!_beginGezet) {
                _beginGezet = true;
                // Bij openen: midden van de kaart in beeld
                // (Niet als er al een route aan staat: die zet de kaart zelf)
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (_routeAan) return;
                  _centreerOp(
                    const Offset(festivalMapWidth / 2, festivalMapHeight / 2),
                    zoom: 1,
                  );
                });
              }
              return Stack(
                children: [
                  Positioned.fill(
                    child: ClipRect(
                      child: InteractiveViewer(
                        transformationController: _kaartZoom,
                        constrained: false,
                        minScale: 1,
                        maxScale: 4,
                        child: SizedBox(
                          width: kaart.width,
                          height: kaart.height,
                          child: FestivalKaart(
                            filters: _filters,
                            selected: _selected,
                            punten: _kaartPunten,
                            demoLocations: _demoLocations,
                            onSelect: (stage) =>
                                setState(() => _selected = stage),
                            userMapPoint: _userMapPoint,
                            route: _huidigeRoute,
                            onRoute: _routeNaar,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (_locatiesLaden || _locatiesFout != null)
                    Positioned(
                      left: 10,
                      top: 10,
                      right: 60,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        color: _vlak,
                        child: Row(
                          children: [
                            if (_locatiesLaden)
                              const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: DQ.lime,
                                ),
                              )
                            else
                              const Icon(
                                LucideIcons.info,
                                size: 14,
                                color: DQ.orange,
                              ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _locatiesLaden
                                    ? 'Locaties laden…'
                                    : _locatiesFout!,
                                style: inter(7, color: DQ.paper),
                              ),
                            ),
                            if (!_locatiesLaden)
                              TextButton(
                                onPressed: _laadLocaties,
                                child: Text(
                                  'OPNIEUW',
                                  style: inter(
                                    7,
                                    weight: FontWeight.w800,
                                    color: DQ.lime,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  // Rechtsboven: locatie en zoomen in één rustige kolom
                  Positioned(
                    right: 10,
                    top: 10,
                    child: Column(
                      children: [
                        _locatieKnop(),
                        const SizedBox(height: 6),
                        _ZoomKnop(
                          icoon: LucideIcons.plus,
                          onTap: () => _zoom(1.5),
                        ),
                        _ZoomKnop(
                          icoon: LucideIcons.minus,
                          onTap: () => _zoom(1 / 1.5),
                        ),
                      ],
                    ),
                  ),
                  // Linksboven: de route (alleen als die aan staat)
                  if (_routeAan)
                    Positioned(
                      left: 10,
                      right: 60,
                      top: 10,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: _routeLabel(),
                      ),
                    ),
                  // Linksonder: melding (naast de SOS-knop)
                  if (_melding() case final melding?)
                    Positioned(
                      left: 10,
                      right: 140,
                      bottom: 14,
                      child: Align(
                        alignment: Alignment.bottomLeft,
                        child: melding,
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

// Oude kaart: wordt (nog) niet gebruikt. Bespreken met Nanco.
// ignore: unused_element
class _FestivalMap extends StatelessWidget {
  const _FestivalMap({
    required this.filter,
    required this.selected,
    required this.onSelect,
  });

  final String filter;
  final String selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 475,
      decoration: BoxDecoration(
        color: const Color(0xFF181818),
        border: Border.all(color: DQ.line),
      ),
      clipBehavior: Clip.hardEdge,
      child: LayoutBuilder(
        builder: (context, box) {
          final w = box.maxWidth;
          // Hoe meer een filter actief is, hoe feller die iconen.
          double fade(String f) => filter == f || filter == 'STAGES' ? 1 : 0.35;

          return Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              const Positioned.fill(
                child: CustomPaint(painter: _GridPainter()),
              ),
              Positioned(
                left: 8,
                top: 8,
                child: Text(
                  '52°26\'18"N\n5°45\'58"E',
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 7,
                    height: 1.4,
                    color: Color(0xFF666666),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const _Road(left: -100, top: 205, width: 560, angle: -25),
              const _Road(left: 10, top: 160, width: 460, angle: 64),
              const _Road(left: -20, top: 475 - 70 - 10, width: 290, angle: 13),
              Positioned(
                right: -80,
                top: 40,
                child: Transform.rotate(
                  angle: _deg(12),
                  child: const CustomPaint(
                    size: Size(170, 370),
                    painter: _LakePainter(),
                  ),
                ),
              ),
              Positioned(left: 20, top: 70, child: _Zone('CAMPSITE', 23)),
              Positioned(right: 25, bottom: 50, child: _Zone('WASTELANDS', 18)),
              Positioned(
                left: w * 0.42,
                top: 80,
                child: _StageMarker(
                  'RED',
                  DQ.red,
                  selected == 'RED STAGE',
                  () => onSelect('RED STAGE'),
                ),
              ),
              Positioned(
                left: w * 0.18,
                bottom: 83,
                child: _StageMarker(
                  'BLUE',
                  DQ.blue,
                  selected == 'BLUE STAGE',
                  () => onSelect('BLUE STAGE'),
                ),
              ),
              Positioned(
                right: w * 0.13,
                top: 230,
                child: _StageMarker(
                  'BLACK',
                  const Color(0xFFEEEEEE),
                  selected == 'BLACK STAGE',
                  () => onSelect('BLACK STAGE'),
                ),
              ),
              Positioned(
                right: w * 0.25,
                top: 118,
                child: _Service(DQ.cyan, 'Waterpunt', fade('WATER')),
              ),
              Positioned(
                left: w * 0.23,
                top: 208,
                child: _Service(DQ.yellow, 'Eten', fade('FOOD')),
              ),
              Positioned(
                right: w * 0.33,
                bottom: 72,
                child: _Service(DQ.lime, 'Wc', fade('WC')),
              ),
              Positioned(
                left: w * 0.54,
                top: 220,
                child: const _CrewDot('MA', DQ.lime),
              ),
              Positioned(
                left: w * 0.27,
                top: 140,
                child: const _CrewDot('EM', DQ.cyan),
              ),
              Positioned(
                left: w * 0.47,
                bottom: 77,
                child: Container(
                  width: 39,
                  height: 39,
                  decoration: const BoxDecoration(
                    color: Color(0x33FF2134),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: DQ.red,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                    ),
                  ),
                ),
              ),
              // Donkere rand (vignet)
              const Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: Alignment(-0.06, 0.18),
                        radius: 1.1,
                        colors: [
                          Colors.transparent,
                          Colors.transparent,
                          Color(0x55000000),
                        ],
                        stops: [0, 0.35, 0.75],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 10,
                bottom: 10,
                child: Container(
                  width: 42,
                  height: 42,
                  color: DQ.paper,
                  child: const DqIcon('Target', color: DQ.dark),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  const _GridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = const Color(0x09FFFFFF);
    for (double x = 0; x < size.width; x += 22) {
      canvas.drawRect(Rect.fromLTWH(x, 0, 1, size.height), p);
    }
    for (double y = 0; y < size.height; y += 22) {
      canvas.drawRect(Rect.fromLTWH(0, y, size.width, 1), p);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _LakePainter extends CustomPainter {
  const _LakePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawOval(rect, Paint()..color = const Color(0xFF172426));
    canvas.drawArc(
      rect.deflate(1.5),
      math.pi * 0.62,
      math.pi * 0.76,
      false,
      Paint()
        ..color = DQ.cyan
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _Road extends StatelessWidget {
  const _Road({
    required this.left,
    required this.top,
    required this.width,
    required this.angle,
  });

  final double left;
  final double top;
  final double width;
  final double angle;

  @override
  Widget build(BuildContext context) => Positioned(
    left: left,
    top: top,
    child: Transform.rotate(
      angle: _deg(angle),
      child: Container(
        width: width,
        height: 10,
        decoration: BoxDecoration(
          color: const Color(0xFF272727),
          border: Border.all(color: const Color(0xFF555555)),
        ),
      ),
    ),
  );
}

class _Zone extends StatelessWidget {
  const _Zone(this.label, this.size);

  final String label;
  final double size;

  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: _deg(-12),
    child: Text(
      label,
      style: bc(size, spacing: 2, color: const Color(0xFF494949)),
    ),
  );
}

class _StageMarker extends StatelessWidget {
  const _StageMarker(this.label, this.color, this.selected, this.onTap);

  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tap(
    onTap: onTap,
    child: Column(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: color,
            border: Border.all(color: Colors.white, width: selected ? 3 : 2),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: color.withValues(alpha: 0.5),
                      blurRadius: 18,
                    ),
                  ]
                : null,
          ),
        ),
        Container(
          color: DQ.ink,
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
          child: Text(label, style: bc(11, color: Colors.white)),
        ),
      ],
    ),
  );
}

class _Service extends StatelessWidget {
  const _Service(this.color, this.icon, this.opacity);

  final Color color;
  final Object icon;
  final double opacity;

  @override
  Widget build(BuildContext context) => AnimatedOpacity(
    duration: const Duration(milliseconds: 200),
    opacity: opacity,
    child: Container(
      width: 31,
      height: 31,
      color: color,
      child: DqIcon(icon, size: 16, color: DQ.dark),
    ),
  );
}

class _CrewDot extends StatelessWidget {
  const _CrewDot(this.initials, this.color);

  final String initials;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 29,
    height: 29,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: color,
      shape: BoxShape.circle,
      border: Border.all(color: Colors.white, width: 2),
    ),
    child: Text(initials, style: inter(8, color: DQ.dark)),
  );
}

/// Vierkante knop om in of uit te zoomen op de kaart.
class _ZoomKnop extends StatelessWidget {
  const _ZoomKnop({required this.icoon, required this.onTap});

  final IconData icoon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tap(
    onTap: onTap,
    child: Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: _MapScreenState._vlak,
        border: Border.all(color: _MapScreenState._rand),
      ),
      child: Icon(icoon, size: 16, color: DQ.muted),
    ),
  );
}
