# DEFQON.1 Companion – Flutter-app

Gemaakt van Emi's Figma-ontwerp "defcon festival".

## Starten in VS Code

1. Pak de zip uit en open de map `defqon_app` in VS Code (**File → Open Folder**).
2. Installeer de extensies **Flutter** en **Dart** als je die nog niet hebt.
3. Open een terminal in VS Code (**Terminal → New Terminal**) en typ:
   ```
   flutter pub get
   ```
4. Kies rechtsonder een apparaat (Chrome, een Android-emulator of je telefoon) en druk op **F5**.
   To test the stages API in Chrome, select **Flutter (Chrome - API enabled)** in the Run and Debug
   configurations; it uses port `5000`, which is allowed by the API's CORS settings.
   Or run `flutter run -d chrome --web-port=5000` in the terminal. Android/iOS can use **F5** as usual.

## Waar staat wat?

| Map / bestand | Wat zit erin |
|---|---|
| `lib/main.dart` | Start van de app |
| `lib/app_shell.dart` | Header, menubalk, SOS-knop en wisselen tussen schermen |
| `lib/theme/dq_theme.dart` | **Alle kleuren en lettertypes**: hier pas je de stijl aan |
| `lib/data/festival_data.dart` | Line-up uit de API; crew en nieuws (voorbeelddata) |
| `lib/screens/` | Eén bestand per scherm |
| `lib/widgets/` | Herbruikbare onderdelen (knoppen, logo, menubalk...) |
| `assets/` | Foto's en lettertypes (Barlow Condensed + Inter) |

## Schermen

Start · Home · Map · Line-up · Artiest · SOS · Melden · Nieuws · Crew · Profiel · Ticket

Tip: het startscherm zie je maar één keer. Wil je het opnieuw zien? Verwijder de app
van je telefoon/emulator, of in Chrome: wis de sitegegevens.

## Aanmelden

De Android-app gebruikt MSAL en haalt de weergavenaam en gebruikersnaam uit het
Entra-account. Selecteer in VS Code **Flutter (Android - MSAL)** om de emulator
te starten met de ingestelde client-ID en API-scope.

Voeg in de Android-platforminstellingen van de Entra-appregistratie ook deze
redirect-URI toe (het hoofdscherm gebruikt een andere pakketnaam dan de losse
demo):

```text
msauth://nl.emi.defqon_app/zVNf9zLOQ0pLDZV1FNR6SSLLwhk%3D
```

De losse [auth_demo/README.md](./auth_demo/README.md) blijft beschikbaar als
kleine MSAL-referentiedemo. De app-brede `msal_auth`-login werkt momenteel
alleen op Android; op web wordt de login niet nagebootst.
