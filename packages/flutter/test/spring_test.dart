import 'package:flutter_test/flutter_test.dart';
import 'package:aliquid/aliquid.dart';

void main() {
  group('stepSpring', () {
    test('critically damped spring converges to target and stops', () {
      final s = GlassSpring(0.0, 0.0);
      var moving = true;
      for (var i = 0; i < 300 && moving; i++) {
        moving = stepSpring(s, 1.0, const SpringConfig(18.0, 1.0), 1 / 60);
      }
      expect(moving, isFalse);
      expect(s.x, equals(1.0));
      expect(s.v, equals(0.0));
    });

    test('underdamped spring overshoots before settling', () {
      final s = GlassSpring(0.0, 0.0);
      var maxVal = 0.0;
      for (var i = 0; i < 300; i++) {
        stepSpring(s, 1.0, GlassSprings.hoverX, 1 / 60);
        if (s.x > maxVal) maxVal = s.x;
      }
      expect(maxVal, greaterThan(1.05));
      expect(s.x, closeTo(1.0, 0.01));
    });
  });

  group('rubberBand', () {
    test('follows 1:1 near zero and stays strictly below limit', () {
      expect(rubberBand(0, 10), equals(0));
      expect(rubberBand(1000, 10), lessThan(10));
      expect(rubberBand(-1000, 10), greaterThan(-10));
      expect(rubberBand(5, 0), equals(0));
    });
  });

  group('GlassCohesionConstants', () {
    test('clamps softness between reachMin and reachMax', () {
      expect(GlassCohesionConstants.softness(0.5), equals(2.0));
      expect(GlassCohesionConstants.softness(100), equals(6.0));
    });
  });
}
