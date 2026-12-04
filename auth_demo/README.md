# Microsoft Entra Android sign-in demo

This isolated Flutter demo uses the native MSAL Android SDK with a Microsoft
Entra workforce tenant. It exercises interactive sign-in, access-token
acquisition, and sign-out. It does not call the API, so Easy Auth is not needed
for this test.

## Tenant and app setup

The MSAL authority is configured in `assets/msal_config.json` for the
workforce tenant. The Android app registration must use:

- Package name: `nl.fhict.entra_auth_demo`
- Debug signature hash: `zVNf9zLOQ0pLDZV1FNR6SSLLwhk=`
- Redirect URI: `msauth://nl.fhict.entra_auth_demo/zVNf9zLOQ0pLDZV1FNR6SSLLwhk%3D`

The local `android/secret.properties` supplies the raw signature hash to the
manifest. Android's manifest intent-filter path uses the raw trailing `=`;
MSAL receives the percent-encoded redirect URI above. Keep these values
consistent with the Android platform registration in Entra.

The client application also needs permission and consent for the API scope
used below. No client secret belongs in this Android app.

## Run on the emulator

From `auth_demo`, run:

```powershell
flutter run -d emulator-5554 `
  --dart-define="ENTRA_CLIENT_ID=cbc86918-d01b-4a59-ad8f-54f8a56f7bd3" `
  --dart-define="ENTRA_REDIRECT_URI=msauth://nl.fhict.entra_auth_demo/zVNf9zLOQ0pLDZV1FNR6SSLLwhk%3D" `
  --dart-define="ENTRA_SCOPES=api://805707a7-54f1-4e4c-94ec-5edfe715eb05/access_as_user"
```

If `flutter` is not on PATH, invoke your Flutter SDK's `bin\flutter.bat`
instead. Tap **Sign in with Entra**, complete the Microsoft sign-in in the
browser, then confirm the account, scope, and token expiry appear in the app.
Tap **Sign out** to verify MSAL clears the signed-in account. Enter the test
account credentials directly in the emulator; do not put them in the command,
source files, or logs.

The app only displays sanitized account/session information. It does not
display or send the access token. A successful sign-in proves the Android MSAL
flow and scope acquisition; API calls and Easy Auth are a separate step.
