import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:msu_tcto_navar_flutter/services/route_location_matcher.dart';

void main() {
  const distance = Distance(roundResult: false);
  const origin = LatLng(5, 119);
  final corner = distance.offset(origin, 100, 0);
  final end = distance.offset(corner, 100, 90);
  final now = DateTime(2026, 10, 16);
  RouteLocationMatch read(RouteLocationMatcher matcher, LatLng gps,
          {double accuracy = 5, DateTime? timestamp, int expected = 0}) =>
      matcher.match(gps, accuracy, timestamp ?? now,
          now: now, expectedSegment: expected);

  test('Nearby GPS snaps onto pathway, not directly toward destination', () {
    final matcher = RouteLocationMatcher([origin, corner, end]);
    final pathPoint = distance.offset(origin, 50, 0);
    final result = read(matcher, distance.offset(pathPoint, 6, 90));
    expect(result.snapped, isTrue);
    expect(distance(result.position, pathPoint), lessThan(.1));
    expect(result.alongMeters, closeTo(50, .1));
    expect(result.offRoute, isFalse);
  });
  test('Repeated stationary fixes never advance the marker', () {
    final matcher = RouteLocationMatcher([origin, corner, end]);
    final gps = distance.offset(origin, 40, 0);
    final first = read(matcher, gps);
    for (var i = 0; i < 20; i++) {
      expect(read(matcher, gps).alongMeters, first.alongMeters);
    }
  });
  test('Animation samples the route around the corner without cutting across',
      () {
    final matcher = RouteLocationMatcher([origin, corner, end]);
    expect(matcher.pointAt(90).longitude, closeTo(origin.longitude, .000001));
    expect(matcher.pointAt(110).latitude, closeTo(corner.latitude, .000001));
    expect(distance(matcher.pointAt(100), corner), lessThan(.1));
    expect(distance(matcher.pointAt(250), end), lessThan(.1));
  });
  test('Distant accurate GPS remains actual position and reports off route',
      () {
    final matcher = RouteLocationMatcher([origin, corner, end]);
    final gps = distance.offset(distance.offset(origin, 50, 0), 40, 270);
    final result = read(matcher, gps);
    expect(result.snapped, isFalse);
    expect(result.offRoute, isTrue);
    expect(result.position, gps);
  });
  test('Poor, stale, and invalid accuracy never force pathway snapping', () {
    final matcher = RouteLocationMatcher([origin, corner, end]);
    for (final accuracy in [30.0, 0.0, -1.0, double.nan]) {
      final result = read(matcher, origin, accuracy: accuracy);
      expect(result.snapped, isFalse);
      expect(result.offRoute, isFalse);
      expect(result.reliable, isFalse);
    }
    expect(
        read(matcher, origin,
                timestamp: now.subtract(const Duration(seconds: 16)))
            .reliable,
        isFalse);
  });
  test('Current route leg wins ambiguous projections on overlapping paths', () {
    final matcher = RouteLocationMatcher([origin, corner, origin]);
    final gps = distance.offset(origin, 40, 0);
    expect(read(matcher, gps, expected: 1).alongMeters, closeTo(160, .1));
  });
  test('Empty and duplicate route points are safe', () {
    expect(read(RouteLocationMatcher([]), origin).snapped, isFalse);
    final matcher = RouteLocationMatcher([origin, origin, corner]);
    expect(read(matcher, origin).snapped, isTrue);
    expect(matcher.pointAt(0), origin);
  });
}
