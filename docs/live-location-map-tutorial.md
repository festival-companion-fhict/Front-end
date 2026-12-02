# Tutorial: live location on the festival map

This guide explains how to replace the fixed “you are here” marker with the
phone's current location on the existing festival-map image. It covers
foreground tracking only; it does not add background tracking or share a
visitor's location.

The foreground tracking flow described below is now implemented. On the map,
tap **VOLG MIJN LOCATIE** and grant permission to start; tap
**STOP LOCATIEVOLGEN** to stop. The marker appears only when a GPS update maps
inside the calibrated image. Automated tests verify the coordinate transform
and map screen, but actual GPS and permission prompts still need testing on a
device (or with a simulated location).

## How the current map works

`FestivalKaart` draws `assets/images/Festival kaart naam.png` at 1337 × 1176
and places stages, facilities, crew, and the current fixed user marker on top.
The map is zoomed and panned by `InteractiveViewer` in `MapScreen`.

The GPS coordinate cannot be drawn directly on the image. First, calibrate the
image by matching real-world coordinates to image positions. This is the most
important step: if the map artwork is stylized, rotated, or not to scale, a
simple latitude/longitude conversion will only be approximate.

## 1. Calibrate the image

The latest calibration supplies these image corners and settings:

| Image corner | Latitude | Longitude |
|---|---:|---:|
| Top-left | 52.438504 | 5.733663 |
| Top-right | 52.448215 | 5.756959 |
| Bottom-right | 52.435721 | 5.770969 |
| Bottom-left | 52.426011 | 5.747672 |

The map is rotated relative to north, so a simple north-up latitude/longitude
formula would misplace points. The current fitted transform is:

```dart
import 'package:flutter/material.dart';

Offset latLonNaarKaart(double lat, double lon) {
  const bLat = 52.4385909075603;
  const bLon = 5.756181012893264;
  const metersPerLongitudeDegree = 67870.2714194008;
  const cosRotation = 0.8255098304247614;
  const sinRotation = 0.56438773894556;
  const metersPerPixel = 1.4325752072451463;

  final east = (lon - bLon) * metersPerLongitudeDegree + 38;
  final north = (lat - bLat) * 111320 + 32;

  return Offset(
    850 + (cosRotation * east + sinRotation * north) / metersPerPixel,
    600 + (sinRotation * east - cosRotation * north) / metersPerPixel,
  );
}
```

This transform maps the supplied four corners to the image corners. Its
approximate ground dimensions are 1,915 × 1,685 m, or about 1.43 m per image
pixel. The stage centers below are additional GPS/image control-point pairs.
Their image positions are the centers of the current stage rectangles in code:

| Landmark | Latitude | Longitude | Image x | Image y |
|---|---:|---:|---:|---:|
| RED STAGE | 52.440207 | 5.757956 | 1025 | 540 |
| BLUE STAGE | 52.439713 | 5.750826 | 723.5 | 383 |
| UV STAGE | 52.440341 | 5.752743 | 827 | 383 |
| PURPLE STAGE | 52.440993 | 5.755822 | 976.5 | 435 |
| MAGENTA STAGE | 52.438839 | 5.752394 | 748 | 475 |

These stage pairs can be used along with the corners to fit the transform.
Their pixel positions come from the current artwork's stage hitboxes, so check
that each hitbox center corresponds to the real-world stage center. A check
with the current transform puts RED, BLUE, PURPLE, and MAGENTA within about
5 pixels of their code centers; UV is about 9 pixels off vertically. Confirm
that UV's GPS and image center are correct. These are not independent accuracy
checks if they were used to tune the transform. Validate the final overlay at
additional landmarks not used for calibration. Do not assume the fixed
marker's current position is a verified calibration point.

## 2. Add location support

From the project root, add the Flutter location plugin:

```powershell
flutter pub add geolocator
```

On Windows, Flutter may report that building with plugins requires symlink
support. If that happens, enable Windows Developer Mode, then run
`flutter pub get` again.

Request only foreground/while-in-use location. Do not add background-location
permissions for this feature.

### Android

In `android/app/src/main/AndroidManifest.xml`, add these permissions before
`<application>`:

```xml
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
```

The app already declares `INTERNET`; leave that permission as it is. Do not add
`ACCESS_BACKGROUND_LOCATION`.

### iOS

In `ios/Runner/Info.plist`, add a clear explanation for the system permission
prompt inside the top-level `<dict>`:

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>Your location is shown on the festival map while you use the map.</string>
```

Do not add an “Always” location usage description for foreground-only tracking.

## 3. Replace the fixed marker with a live map point

In `lib/widgets/festival_kaart.dart`, update the widget to accept a map pixel
point from its parent.

### Before: current constructor and fixed position

The current constructor has no location parameter:

```dart
class FestivalKaart extends StatelessWidget {
  const FestivalKaart({
    super.key,
    this.filter = 'STAGES',
    this.selected = '',
    this.onSelect,
  });

  final String filter;
  final String selected;
  final ValueChanged<String>? onSelect;

  static const _jij = Offset(915, 640);
```

The fixed marker is drawn later in the map's `Stack`:

```dart
// Je bent hier
Positioned(
  left: _jij.dx * sx - 7,
  top: _jij.dy * sy - 7,
  child: Container(
    width: 14,
    height: 14,
    alignment: Alignment.center,
    decoration: const BoxDecoration(
      color: Color(0x55FF2134),
      shape: BoxShape.circle,
    ),
    child: Container(
      width: 7,
      height: 7,
      decoration: BoxDecoration(
        color: DQ.red,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 1.5),
      ),
    ),
  ),
),
```

### After: accept and draw the live map point

Add `userMapPoint` to the constructor and fields, then remove the `_jij`
constant:

```dart
class FestivalKaart extends StatelessWidget {
  const FestivalKaart({
    super.key,
    this.filter = 'STAGES',
    this.selected = '',
    this.onSelect,
    this.userMapPoint,
  });

  final String filter;
  final String selected;
  final ValueChanged<String>? onSelect;
  final Offset? userMapPoint;
```

Replace the old `Positioned` marker with this. Keep the existing marker
styling inside `child`:

```dart
if (userMapPoint case final point?)
  Positioned(
    left: point.dx * sx - 7,
    top: point.dy * sy - 7,
    child: Container(
      width: 14,
      height: 14,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: Color(0x55FF2134),
        shape: BoxShape.circle,
      ),
      child: Container(
        width: 7,
        height: 7,
        decoration: BoxDecoration(
          color: DQ.red,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 1.5),
        ),
      ),
    ),
  ),
```

The image scaling (`sx`, `sy`) stays unchanged. Because the marker remains
inside the map's `Stack`, it zooms and pans with the map. A null point means
“location not available”, so the marker is hidden instead of shown at a
misleading fixed position.

Finally, in `lib/screens/map_screen.dart`, pass the map point into the widget.
Step 4 adds `_userMapPoint` to the state and updates it from GPS:

```dart
child: FestivalKaart(
  filter: _filter,
  selected: _selected,
  onSelect: (stage) => setState(() => _selected = stage),
  userMapPoint: _userMapPoint,
),
```

## 4. Request permission and listen for position updates

In `MapScreen`, keep the latest map point in state and subscribe to the
location stream when the visitor chooses to enable location. Import:

```dart
import 'dart:async';
import 'package:geolocator/geolocator.dart';
```

Add state similar to:

```dart
StreamSubscription<Position>? _locationSubscription;
Offset? _userMapPoint;
String? _locationMessage;
```

Implement a start method that follows this order:

1. Check `Geolocator.isLocationServiceEnabled()`.
2. Check permission with `Geolocator.checkPermission()`.
3. If permission is denied, call `Geolocator.requestPermission()`.
4. If permission remains denied or is permanently denied, show an
   understandable message and provide a way to open app settings for the
   permanently denied case.
5. Cancel any previous subscription, then listen for updates:

```dart
_locationSubscription = Geolocator.getPositionStream(
  locationSettings: const LocationSettings(
    accuracy: LocationAccuracy.high,
    distanceFilter: 5,
  ),
).listen(
  (position) {
    final point = geoToMapPoint(position.latitude, position.longitude);
    if (!mounted) return;
    setState(() {
      _userMapPoint = point;
      _locationMessage = point == null
          ? 'You are outside the mapped festival area.'
          : null;
    });
  },
  onError: (Object error, StackTrace stackTrace) {
    if (!mounted) return;
    setState(() => _locationMessage = 'Unable to read your location.');
    // Log the error using the project's chosen logging approach.
  },
);
```

Call the conversion from step 1 with real calibrated coordinates. Show a
button or other clear control to enable location; don't silently request it
when the map opens. Also show a visible status for service-off, permission
denied, and outside-map cases.

In `dispose()`, cancel the stream subscription and keep the existing
`_kaartZoom.dispose()` call:

```dart
@override
void dispose() {
  _locationSubscription?.cancel();
  _kaartZoom.dispose();
  super.dispose();
}
```

Pass `_userMapPoint` into `FestivalKaart` from `MapScreen`.

## 5. Test it

1. Run `flutter pub get` if needed, then `flutter analyze`.
2. Test on a physical Android or iOS phone and grant location only while using
   the app. A simulator/emulator with a configured simulated location is also
   useful for checking the marker moves.
3. Stand at the calibration landmarks and compare the marker to the map.
4. Test permission denied, permission permanently denied, location services
   turned off, and a position outside the festival area.
5. Confirm the marker remains aligned while zooming and panning.

GPS accuracy varies, especially in dense crowds and near structures. Consider
showing the reported accuracy (from `Position.accuracy`) and avoid suggesting
the marker is exact. On Flutter web, browser location requires user permission
and a secure context (HTTPS, or localhost during development); test that
separately from Android and iOS.
