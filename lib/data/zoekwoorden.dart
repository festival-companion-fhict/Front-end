// ─────────────────────────────────────────────────────────────
//  ZOEKWOORDEN voor de zoekbalk op de kaart.
//  Zo vind je ook iets als je niet de precieze naam typt:
//  'hamburger' vindt de burgertruck, 'bami' vindt de Aziatische truck.
//  Pas de lijsten hieronder gerust aan of breid ze uit.
// ─────────────────────────────────────────────────────────────

/// Wat je typt → woorden die in de naam of omschrijving van de plek staan.
const zoekwoorden = <List<String>, List<String>>{
  // Eten
  ['hamburger', 'cheeseburger', 'burger', 'vlees']: ['burger'],
  [
    'bami',
    'nasi',
    'noodles',
    'noedels',
    'mie',
    'rijst',
    'sushi',
    'wok',
    'ramen',
    'pad thai',
    'loempia',
    'saté',
    'sate',
    'chinees',
    'japans',
    'thais',
    'aziaat',
    'aziatisch',
    'babi pangang',
    'teriyaki',
    'curry',
  ]: [
    'aziatisch',
  ],
  ['friet', 'frietjes', 'patat', 'patatje', 'fries', 'frites', 'mayo']: [
    'friet',
  ],
  ['kebab', 'doner', 'döner', 'shoarma', 'shawarma', 'durum', 'pita', 'turks']:
      ['kebab'],
  ['broodje', 'brood', 'sandwich', 'wrap', 'tosti', 'panini', 'lunch']: [
    'broodjes',
    'wraps',
  ],
  ['cake', 'taart', 'gebak', 'cupcake', 'brownie', 'koek', 'zoet', 'dessert']: [
    'cakes',
  ],
  ['ijs', 'ijsje', 'ice cream', 'softijs', 'gelato', 'sorbet', 'toetje']: [
    'ijs',
    'ice cream',
  ],
  ['snack', 'kroket', 'frikandel', 'bitterbal', 'kaassouffle', 'nuggets']: [
    'snacks',
  ],
  ['supermarkt', 'winkel', 'boodschappen', 'chips', 'snoep', 'spullen']: [
    'supermarkt',
  ],
  // Drinken
  [
    'bier',
    'biertje',
    'drank',
    'drankje',
    'cola',
    'fris',
    'wijn',
    'cocktail',
    'alcohol',
    'borrel',
    'mixdrank',
  ]: [
    'bar ',
  ],
  ['token', 'munten', 'muntjes', 'betalen', 'opwaarderen']: ['token'],
  // Overig
  ['water', 'drinkwater', 'dorst', 'bijvullen', 'flesje', 'kraan']: [
    'waterpunt',
    'drinkwater',
  ],
  ['toilet', 'wc', 'plassen', 'poepen', 'sanitair', 'dixi']: ['toilet', 'wc '],
  ['ehbo', 'medic', 'dokter', 'gewond', 'eerste hulp', 'pleister', 'ziek']: [
    'ehbo',
    'medische',
  ],
  ['security', 'beveiliging', 'veiligheid', 'hulp']: ['security'],
  ['info', 'informatie', 'vraag', 'vragen']: ['info'],
  ['opladen', 'oplader', 'batterij', 'telefoon', 'powerbank']: [
    'opla',
    'charging',
  ],
  ['locker', 'kluisje', 'spullen opbergen', 'tas']: ['locker'],
  ['afval', 'recycle', 'prullenbak', 'statiegeld', 'beker']: ['recycle'],
  ['afspreken', 'verzamelen', 'meeting', 'meetingpoint']: [
    'verzamelpunt',
    'meeting',
  ],
  ['ingang', 'uitgang', 'entrance', 'naar huis']: ['ingang', 'entrance'],
};

/// Categorie-woorden: typ je 'food' of 'bar', dan zie je alles van die soort.
const categorieWoorden = <String, List<String>>{
  'ETEN': ['eten', 'food', 'foodtruck', 'honger', 'eetkraam', 'maaltijd'],
  'DRINKEN': ['bar', 'drinken', 'drinks', 'kroeg'],
  'WATER': ['water', 'waterpunt'],
  'WC': ['wc', 'toilet', 'toiletten'],
  'EHBO': ['ehbo', 'medic', 'medisch'],
};

/// Kleine letters en zonder accenten (döner → doner, saté → sate).
String zoekNormaal(String tekst) => tekst
    .toLowerCase()
    .replaceAll(RegExp('[öó]'), 'o')
    .replaceAll(RegExp('[éèë]'), 'e')
    .replaceAll(RegExp('[ïí]'), 'i')
    .replaceAll(RegExp('[üú]'), 'u')
    .replaceAll(RegExp('[äá]'), 'a')
    .trim();

/// Past een zoekwoord bij wat je typt? Ook als je nog aan het typen bent:
/// 'bam' past al bij 'bami'.
bool _pastWoord(String zoek, String woord) {
  final w = zoekNormaal(woord);
  return zoek.contains(w) || (zoek.length >= 3 && w.startsWith(zoek));
}

/// Past deze plek bij wat je typt?
/// [tekst] = naam + omschrijving van de plek, [soort] = bijv. 'ETEN'.
bool pastBijZoekwoord(String zoek, String tekst, String soort) {
  final z = zoekNormaal(zoek);
  if (z.isEmpty) return true;
  final t = zoekNormaal(tekst);
  // 1. Gewoon in de naam of omschrijving
  if (t.contains(z)) return true;
  // 2. Een categorie-woord, bijv. 'food' → alle eten
  if (categorieWoorden[soort]?.any((w) => _pastWoord(z, w)) ?? false) {
    return true;
  }
  // 3. Een zoekwoord, bijv. 'bami' → de Aziatische foodtruck
  for (final MapEntry(key: woorden, value: doelen) in zoekwoorden.entries) {
    if (woorden.any((w) => _pastWoord(z, w)) &&
        doelen.any((d) => t.contains(zoekNormaal(d)))) {
      return true;
    }
  }
  return false;
}
