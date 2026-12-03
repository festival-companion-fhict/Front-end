import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../app_shell.dart';
import '../data/looproute.dart';
import '../data/map_coordinates.dart';
import '../data/taal.dart';
import '../theme/dq_theme.dart';
import '../widgets/common.dart';
import '../widgets/festival_kaart.dart';

double _deg(double d) => d * math.pi / 180;

enum _LocationSettingsTarget { device, app }

/// Met welke categorie de kaart opent (bijv. 'DRUKTE' vanaf HOME).
String kaartStartFilter = '';

/// Welke plek gekozen is als de kaart opent (bijv. 'RED STAGE' vanaf een artiest).
String kaartStartSelectie = '';

/// Moet de looproute meteen aan staan als de kaart opent?
bool kaartStartRoute = false;

/// Scherm 3: GROUND MAP – plattegrond van het terrein.
class MapScreen extends StatefulWidget {
  const MapScreen({super.key, required this.go});

  final Go go;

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

  // Hoe ver de kaart is ingezoomd als je het scherm opent.
  final _kaartZoom = TransformationController(
    Matrix4.diagonal3Values(2.0, 2.0, 1.0)
      ..setTranslationRaw(-180.0, -160.0, 0.0),
  );

  // Looproute
  bool _routeAan = false;
  LoopRoute? _route;
  (Offset, String)? _routeVoor; // voor welke plek + stage _route berekend is

  @override
  void initState() {
    super.initState();
    // Komt de gebruiker van een andere pagina (bijv. een artiest)?
    // Van de homepagina via 'drukte'? Dan alleen stages + drukte aan
    if (kaartStartFilter.isNotEmpty) {
      _filters
        ..clear()
        ..addAll({'STAGES', kaartStartFilter});
    }
    if (kaartStartSelectie.isNotEmpty) _selected = kaartStartSelectie;
    final routeMeteen = kaartStartRoute;
    kaartStartFilter = '';
    kaartStartSelectie = '';
    kaartStartRoute = false;
    // Paden inlezen voor de looproute
    Looproute.laad().then((_) {
      if (mounted) setState(() {});
    });
    if (routeMeteen) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _startRoute());
    }
  }

  /// GO: route aan (en locatie volgen als dat nog niet aan staat).
  Future<void> _startRoute() async {
    if (_routeAan) {
      setState(() => _routeAan = false);
      return;
    }
    setState(() => _routeAan = true);
    final ik = _userMapPoint;
    if (ik != null) {
      _gecentreerd = true;
      _centreerOp(ik);
    } else {
      _gecentreerd = false;
    }
    if (_locationSubscription == null) await _startLocationTracking();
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

  /// De route van jouw plek naar de gekozen stage, over de paden.
  /// Wordt alleen opnieuw berekend als je locatie of je keuze verandert.
  LoopRoute? get _huidigeRoute {
    final ik = _userMapPoint;
    if (!_routeAan || ik == null || !Looproute.klaar) return null;
    if (_routeVoor != (ik, _selected)) {
      final doel = kaartStages.where((s) => s.naam == _selected).firstOrNull;
      _route = doel == null ? null : Looproute.bereken(ik, doel.vak.center);
      _routeVoor = (ik, _selected);
    }
    return _route;
  }

  @override
  void dispose() {
    unawaited(_locationSubscription?.cancel());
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

  Widget _locationControls() {
    final tracking = _locationSubscription != null;
    final statusMessage =
        _locationMessage ??
        (_userMapPoint == null ? null : 'Je locatie wordt live bijgewerkt.');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Tap(
          onTap: _requestingLocation ? null : _toggleLocationTracking,
          child: Container(
            height: 38,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: tracking ? DQ.red : const Color(0xE60B0B0B),
              border: Border.all(color: tracking ? DQ.red : DQ.line2),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_requestingLocation)
                  const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: DQ.paper,
                    ),
                  )
                else
                  Icon(
                    tracking ? Icons.location_off : Icons.my_location,
                    size: 16,
                    color: DQ.paper,
                  ),
                const SizedBox(width: 8),
                Text(
                  t(
                    _requestingLocation
                        ? 'LOCATIE OPHALEN...'
                        : tracking
                        ? 'STOP LOCATIEVOLGEN'
                        : 'VOLG MIJN LOCATIE',
                  ),
                  style: inter(9, weight: FontWeight.w800, color: DQ.paper),
                ),
                // Hoe nauwkeurig je locatie is, klein ernaast
                if (tracking && _locationAccuracy != null) ...[
                  const SizedBox(width: 8),
                  Text(
                    '±${_locationAccuracy!.round()} M',
                    style: inter(8, color: DQ.paper),
                  ),
                ],
              ],
            ),
          ),
        ),
        // Melding: alleen bij iets belangrijks (niet bij elke GPS-update),
        // en hij ligt over de kaart heen, dus de kaart springt niet.
        if (statusMessage != null &&
            (_locationSettingsTarget != null ||
                _userMapPoint == null ||
                _locationMessage != null)) ...[
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            color: const Color(0xE60B0B0B),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      _locationSettingsTarget == null
                          ? Icons.my_location
                          : Icons.info_outline,
                      size: 14,
                      color: _locationSettingsTarget == null
                          ? DQ.lime
                          : DQ.yellow,
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        t(statusMessage),
                        style: inter(9, color: DQ.paper),
                      ),
                    ),
                  ],
                ),
                if (_locationSettingsTarget != null)
                  TextButton(
                    onPressed: _openLocationSettings,
                    style: TextButton.styleFrom(
                      foregroundColor: DQ.red,
                      padding: EdgeInsets.zero,
                      alignment: Alignment.centerLeft,
                    ),
                    child: Text(
                      t(
                        _locationSettingsTarget == _LocationSettingsTarget.app
                            ? 'APP-INSTELLINGEN OPENEN'
                            : 'LOCATIE-INSTELLINGEN OPENEN',
                      ),
                      style: inter(8, weight: FontWeight.w800, color: DQ.red),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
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
                                color: _filters.contains(name) ? DQ.paper : DQ.line2,
                              ),
                            ),
                            child: Row(
                              children: [
                                DqIcon(
                                  icon,
                                  size: 14,
                                  color: _filters.contains(name) ? DQ.dark : DQ.muted,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  t(name),
                                  style: inter(
                                    8,
                                    weight: FontWeight.w800,
                                    color: _filters.contains(name) ? DQ.dark : DQ.muted,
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
                WidgetsBinding.instance.addPostFrameCallback(
                  (_) => _centreerOp(
                    const Offset(festivalMapWidth / 2, festivalMapHeight / 2),
                    zoom: 1,
                  ),
                );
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
                            onSelect: (stage) =>
                                setState(() => _selected = stage),
                            userMapPoint: _userMapPoint,
                            route: _huidigeRoute,
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Locatieknop en meldingen liggen óp de kaart
                  Positioned(
                    left: 10,
                    right: 10,
                    top: 10,
                    child: _locationControls(),
                  ),
                  // Inzoomen en uitzoomen met knoppen (makkelijker dan knijpen)
                  Positioned(
                    right: 10,
                    top: 60,
                    child: Column(
                      children: [
                        _ZoomKnop(
                          icoon: LucideIcons.plus,
                          onTap: () => _zoom(1.5),
                        ),
                        const SizedBox(height: 6),
                        _ZoomKnop(
                          icoon: LucideIcons.minus,
                          onTap: () => _zoom(1 / 1.5),
                        ),
                      ],
                    ),
                  ),
                  // Bestemming + GO onderin, boven de SOS-knop.
                  // Met het kruisje haal je hem weg; tik een stage aan
                  // en hij komt terug.
                  if (_selected.isNotEmpty)
                    Positioned(
                      left: 10,
                      right: 10,
                      bottom: 72,
                      child: _MapSheet(
                        selected: _selected,
                        routeAan: _routeAan,
                        route: _huidigeRoute,
                        heeftLocatie: _userMapPoint != null,
                        onGo: _startRoute,
                        onSluit: () => setState(() {
                          _selected = '';
                          _routeAan = false;
                        }),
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

class _MapSheet extends StatelessWidget {
  const _MapSheet({
    required this.selected,
    required this.onGo,
    required this.routeAan,
    required this.route,
    required this.heeftLocatie,
    required this.onSluit,
  });

  final String selected;
  final VoidCallback onGo;
  final VoidCallback onSluit; // kruisje: balk weg
  final bool routeAan;
  final LoopRoute? route;
  final bool heeftLocatie;

  /// Bijv. '420 M · 6 MIN LOPEN'.
  String get _routeTekst {
    final r = route;
    if (r != null) return '${r.afstandTekst} · ${r.minuten} ${t('MIN LOPEN')}';
    if (routeAan && !heeftLocatie) return t('WACHTEN OP JE LOCATIE...');
    return t('TIK OP GO VOOR DE ROUTE');
  }

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      _blok(),
      // Kruisje rechtsboven: balk sluiten
      Positioned(
        right: -8,
        top: -8,
        child: Tap(
          onTap: onSluit,
          child: Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: DQ.dark,
              border: Border.all(color: DQ.line2),
            ),
            child: const Icon(LucideIcons.x, size: 16, color: Colors.white),
          ),
        ),
      ),
    ],
  );

  Widget _blok() => Container(
    color: DQ.paper,
    padding: const EdgeInsets.all(10),
    child: IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(width: 7, color: DQ.red),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'DESTINATION 01',
                        style: inter(
                          7,
                          weight: FontWeight.w800,
                          spacing: 1.2,
                          color: DQ.muted,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  selected,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: bc(22, color: DQ.dark),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    const DqIcon('Stages', size: 13, color: DQ.red),
                    const SizedBox(width: 3),
                    Text(
                      _routeTekst,
                      style: inter(8, weight: FontWeight.w800, color: DQ.dark),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Center(
            child: Tap(
              onTap: onGo,
              child: Container(
                width: 54,
                height: 54,
                color: routeAan ? DQ.dark : DQ.red,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      routeAan ? LucideIcons.x : LucideIcons.navigation,
                      size: 20,
                      color: Colors.white,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      routeAan ? 'STOP' : 'GO',
                      style: inter(9, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ),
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
        color: const Color(0xE60B0B0B),
        border: Border.all(color: DQ.line2),
      ),
      child: Icon(icoon, size: 18, color: Colors.white),
    ),
  );
}
