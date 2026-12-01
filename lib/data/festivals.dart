import 'package:flutter/material.dart';

/// Eén festival in de festivalbalk links op het startscherm.
class Festival {
  const Festival(
    this.naam,
    this.kort,
    this.plaats,
    this.kleur, {
    this.open = false,
    this.beeld,
    this.logo,
  });

  final String naam; // bijv. 'QLIMAX'
  final String kort; // letters op het icoontje, bijv. 'QL'
  final String plaats;
  final Color kleur; // eigen kleur (voor Coming soon)
  final bool open; // false = nog op slot (Coming soon)

  /// Foto op het icoontje (als er nog geen logo is). null = alleen de letters.
  final String? beeld;

  /// Officieel logo van het festival (PNG met doorzichtige achtergrond).
  /// Zet het bestand in assets/festivals/ en vul hier het pad in,
  /// bijv. 'assets/festivals/qlimax.png'. Alleen met toestemming van het festival!
  /// Staat het festival op slot, dan maakt de app het logo vanzelf grijs.
  final String? logo;
}

/// Alle festivals, van onder naar boven in de balk (de eerste staat onderaan).
const festivals = [
  Festival(
    'DEFQON.1',
    'DQ',
    'Biddinghuizen',
    Color(0xFFFF2134),
    open: true,
    beeld: 'assets/images/defqon-fire.jpg',
    logo: 'assets/festivals/defqon.png',
  ),
  Festival(
    'QLIMAX',
    'QL',
    'Arnhem',
    Color(0xFF3D6BFF),
    logo: 'assets/festivals/qlimax.png',
  ),
  Festival(
    'THUNDERDOME',
    'TD',
    'Utrecht',
    Color(0xFF8338EC),
    logo: 'assets/festivals/thunderdome.png',
  ),
  Festival(
    'MYSTERYLAND',
    'ML',
    'Haarlemmermeer',
    Color(0xFFFF00FF),
    logo: 'assets/festivals/mysteryland.png',
  ),
  Festival(
    'DECIBEL',
    'DB',
    'Hilvarenbeek',
    Color(0xFF00D9D9),
    logo: 'assets/festivals/decibel.png',
  ),
  Festival(
    'PINKPOP',
    'PP',
    'Landgraaf',
    Color(0xFFFF3D9A),
    logo: 'assets/festivals/pinkpop.png',
  ),
  Festival(
    'PAASPOP',
    'PA',
    'Schijndel',
    Color(0xFF7A2CFF),
    logo: 'assets/festivals/paaspop.png',
  ),
  Festival(
    'DYNAMO METALFEST',
    'DM',
    'Eindhoven',
    Color(0xFFC8102E),
    logo: 'assets/festivals/dynamo.png',
  ),
  Festival(
    'WISH OUTDOOR',
    'WO',
    'Beek en Donk',
    Color(0xFF2FA36B),
    logo: 'assets/festivals/wish.png',
  ),
  Festival(
    'CONCERT AT SEA',
    'CS',
    'Brouwersdam',
    Color(0xFFFFB400),
    logo: 'assets/festivals/concertatsea.png',
  ),
  Festival(
    'KOZ FESTIVAL',
    'KZ',
    'Deurne',
    Color(0xFFE2462C),
    logo: 'assets/festivals/koz.png',
  ),
  Festival(
    'TRIBUTELAND',
    'TL',
    'Eindhoven',
    Color(0xFFF2A33A),
    logo: 'assets/festivals/tributeland.png',
  ),
];
