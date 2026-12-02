import 'package:defqon_app/data/map_coordinates.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('maps calibrated image corners to the image boundaries', () {
    final topLeft = latLonNaarKaart(52.438504, 5.733663);
    final topRight = latLonNaarKaart(52.448215, 5.756959);
    final bottomRight = latLonNaarKaart(52.435721, 5.770969);
    final bottomLeft = latLonNaarKaart(52.426011, 5.747672);

    expect(topLeft!.dx, closeTo(0, 0.1));
    expect(topLeft.dy, closeTo(0, 0.1));
    expect(topRight!.dx, closeTo(festivalMapWidth, 0.1));
    expect(topRight.dy, closeTo(0, 0.1));
    expect(bottomRight!.dx, closeTo(festivalMapWidth, 0.1));
    expect(bottomRight.dy, closeTo(festivalMapHeight, 0.1));
    expect(bottomLeft!.dx, closeTo(0, 0.1));
    expect(bottomLeft.dy, closeTo(festivalMapHeight, 0.1));
  });

  test('maps a known stage coordinate to its image center', () {
    final redStage = latLonNaarKaart(52.440207, 5.757956);

    expect(redStage!.dx, closeTo(1025, 1));
    expect(redStage.dy, closeTo(540, 1));
  });

  test('returns null for positions outside the calibrated map', () {
    expect(latLonNaarKaart(52.5, 5.8), isNull);
  });
}
