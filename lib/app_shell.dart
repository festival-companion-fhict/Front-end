import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'data/account.dart';
import 'data/festival_data.dart';
import 'data/festivals.dart';
import 'screens/artist_screen.dart';
import 'screens/coming_soon_screen.dart';
import 'screens/crew_screen.dart';
import 'screens/emergency_sheet.dart';
import 'screens/home_screen.dart';
import 'screens/lineup_screen.dart';
import 'screens/login_screen.dart';
import 'screens/map_screen.dart';
import 'screens/news_screen.dart';
import 'screens/profile_drawer.dart';
import 'screens/report_screen.dart';
import 'screens/screen_info_podia.dart';
import 'screens/start_screen.dart';
import 'screens/ticket_screen.dart';
import 'theme/dq_theme.dart';
import 'widgets/chrome.dart';
import 'widgets/common.dart';
import 'widgets/festival_balk.dart';

/// Alle pagina's van de app.
enum DqPage { home, lineup, map, report, news, crew, ticket, artist, podia }

/// Functie om naar een andere pagina te gaan.
typedef Go = void Function(DqPage page);

/// De "schil" om de app heen: header, live-strook, inhoud, menubalk en SOS-knop.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  static const _startedKey = 'dq-started';

  DqPage _page = DqPage.home;
  bool? _started; // null = nog aan het laden
  bool _emergency = false;
  bool _profile = false;
  bool _sosKlein = false; // wordt true als je naar beneden scrolt
  Festival? _comingSoon; // festival op slot dat je net hebt aangetikt

  @override
  void initState() {
    super.initState();
    unawaited(laadLineup());
    SharedPreferences.getInstance().then((prefs) {
      if (mounted) {
        setState(() => _started = prefs.getBool(_startedKey) ?? false);
      }
    });
  }

  Future<void> _start() async {
    setState(() {
      _started = true;
      _page = DqPage.home;
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_startedKey, true);
  }

  Future<void> _openPodiaFromStart() async {
    setState(() {
      _started = true;
      _page = DqPage.podia;
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_startedKey, true);
  }

  void _go(DqPage page) => setState(() {
    _page = page;
    _sosKlein = false;
  });

  /// SOS-knop klein maken als je naar beneden scrolt, weer groot als je omhoog scrolt.
  /// Pas na 40 pixels in één richting, en niet bij het "verend" stuiteren
  /// aan het eind van een pagina, anders gaat de knop heen en weer springen.
  double _scrollSom = 0;

  bool _opScroll(ScrollNotification n) {
    if (n.depth != 0 || n.metrics.axis != Axis.vertical) return false;
    if (n is! ScrollUpdateNotification || n.dragDetails == null) return false;
    final m = n.metrics;
    if (m.pixels <= m.minScrollExtent) {
      _scrollSom = 0;
      if (_sosKlein) setState(() => _sosKlein = false);
      return false;
    }
    if (m.pixels >= m.maxScrollExtent) return false; // stuiteren onderaan
    final stap = n.scrollDelta ?? 0;
    if (stap.sign != _scrollSom.sign) _scrollSom = 0; // andere richting
    _scrollSom += stap;
    if (_scrollSom > 40 && !_sosKlein) setState(() => _sosKlein = true);
    if (_scrollSom < -40 && _sosKlein) setState(() => _sosKlein = false);
    return false;
  }

  Future<void> _backToStart() async {
    setState(() => _started = false);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_startedKey, false);
  }

  /// Welke tab in de menubalk actief is (artiest en ticket horen bij SCHEMA).
  DqPage get _navPage =>
      _page == DqPage.ticket || _page == DqPage.artist ? DqPage.lineup : _page;

  Widget _content() => NotificationListener<ScrollNotification>(
    onNotification: _opScroll,
    child: switch (_page) {
      DqPage.home => HomeScreen(go: _go),
      DqPage.lineup => LineupScreen(go: _go),
      DqPage.artist => ArtistScreen(go: _go),
      DqPage.map => MapScreen(go: _go),
      DqPage.report => const ReportScreen(),
      DqPage.news => NewsScreen(go: _go),
      DqPage.crew => CrewScreen(go: _go),
      DqPage.ticket => TicketScreen(
        go: _go,
        openProfile: () => setState(() => _profile = true),
      ),
      DqPage.podia => const ScreenInfoPodia(),
    },
  );

  @override
  Widget build(BuildContext context) {
    final started = _started;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: DQ.ink,
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          if (!Account.ingelogd)
            // Na het inloggen kom je altijd eerst op het startscherm
            LoginScreen(onIngelogd: _backToStart)
          else if (started == null)
            const SizedBox.expand()
          else if (!started)
            // Startscherm met links de festivalbalk
            Row(
              children: [
                FestivalBalk(
                  gekozen: _comingSoon ?? festivals.first,
                  onKies: (f) =>
                      setState(() => _comingSoon = f.open ? null : f),
                  onUitgelogd: () => setState(() => _comingSoon = null),
                ),
                Expanded(
                  child: _comingSoon != null
                      ? ComingSoonScreen(
                          festival: _comingSoon!,
                          onTerug: () => setState(() => _comingSoon = null),
                        )
                      : StartScreen(
                          onStart: _start,
                          onOpenPodia: _openPodiaFromStart,
                        ),
                ),
              ],
            )
          else
            Column(
              children: [
                SafeArea(
                  bottom: false,
                  child: _page == DqPage.ticket
                      ? const SizedBox.shrink()
                      : Column(
                          children: [
                            DqHeader(
                              go: _go,
                              openProfile: () =>
                                  setState(() => _profile = true),
                              openStart: _backToStart,
                            ),
                            const LiveStrip(),
                          ],
                        ),
                ),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 280),
                    switchInCurve: Curves.easeOut,
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: Tween(begin: 0.3, end: 1.0).animate(animation),
                      child: SlideTransition(
                        position: Tween(
                          begin: const Offset(0, 0.012),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    ),
                    layoutBuilder: (current, previous) =>
                        current ?? const SizedBox.shrink(),
                    child: KeyedSubtree(
                      key: ValueKey(_page),
                      child: _content(),
                    ),
                  ),
                ),
                DqNav(active: _navPage, go: _go),
              ],
            ),

          // Geel-zwarte strepen rechtsboven (alleen bij DEFQON.1).
          if (Account.ingelogd && _comingSoon == null)
            const Positioned(
              top: 0,
              right: 0,
              child: HazardStripes(width: 115, height: 8),
            ),

          // SOS-knop (niet op het startscherm).
          if (Account.ingelogd && (started ?? false))
            Positioned(
              right: 12,
              bottom: 81 + bottomInset,
              child: SosButton(
                onTap: () => setState(() => _emergency = true),
                klein: _sosKlein,
              ),
            ),

          if (_emergency)
            EmergencySheet(close: () => setState(() => _emergency = false)),
          if (_profile)
            ProfileDrawer(
              close: () => setState(() => _profile = false),
              go: _go,
            ),
        ],
      ),
    );
  }
}
