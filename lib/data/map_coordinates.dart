import 'package:flutter/material.dart';

const double festivalMapWidth = 1337;
const double festivalMapHeight = 1176;

Offset? latLonNaarKaart(double lat, double lon) {
  const bLat = 52.4385909075603;
  const bLon = 5.756181012893264;
  const metersPerLongitudeDegree = 67870.2714194008;
  const cosRotation = 0.8255098304247614;
  const sinRotation = 0.56438773894556;
  const metersPerPixel = 1.4325752072451463;

  final east = (lon - bLon) * metersPerLongitudeDegree + 38;
  final north = (lat - bLat) * 111320 + 32;
  final x = 850 + (cosRotation * east + sinRotation * north) / metersPerPixel;
  final y = 600 + (sinRotation * east - cosRotation * north) / metersPerPixel;
  const boundaryTolerance = 0.1;

  if (!x.isFinite ||
      !y.isFinite ||
      x < -boundaryTolerance ||
      x > festivalMapWidth + boundaryTolerance ||
      y < -boundaryTolerance ||
      y > festivalMapHeight + boundaryTolerance) {
    return null;
  }

  return Offset(
    x.clamp(0, festivalMapWidth).toDouble(),
    y.clamp(0, festivalMapHeight).toDouble(),
  );
}
