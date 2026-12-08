import 'package:flutter_test/flutter_test.dart';
import 'package:madrasa_soffa/features/books/domain/services/book_progress_calculator.dart';

void main() {
  group('BookProgressCalculator Tests', () {
    test('calculateProgressPercentage returns 0.0 when totalLessons is 0 (zero division safety)', () {
      final result = BookProgressCalculator.calculateProgressPercentage(0, 0);
      expect(result, 0.0);

      final resultWithCompleted = BookProgressCalculator.calculateProgressPercentage(5, 0);
      expect(resultWithCompleted, 0.0);
    });

    test('calculateProgressPercentage returns 0.0 when completedLessons is 0 or negative', () {
      final zeroCompleted = BookProgressCalculator.calculateProgressPercentage(0, 20);
      expect(zeroCompleted, 0.0);

      final negativeCompleted = BookProgressCalculator.calculateProgressPercentage(-5, 20);
      expect(negativeCompleted, 0.0);
    });

    test('calculateProgressPercentage calculates valid percentages correctly', () {
      expect(BookProgressCalculator.calculateProgressPercentage(10, 20), 50.0);
      expect(BookProgressCalculator.calculateProgressPercentage(15, 20), 75.0);
      expect(BookProgressCalculator.calculateProgressPercentage(20, 20), 100.0);
      expect(BookProgressCalculator.calculateProgressPercentage(1, 3), 33.3);
    });

    test('calculateProgressPercentage clamps to 100.0 if completed exceeds total', () {
      final clamped = BookProgressCalculator.calculateProgressPercentage(25, 20);
      expect(clamped, 100.0);
    });

    test('calculateRemainingLessons calculates remaining lessons safely', () {
      expect(BookProgressCalculator.calculateRemainingLessons(5, 20), 15);
      expect(BookProgressCalculator.calculateRemainingLessons(20, 20), 0);
      expect(BookProgressCalculator.calculateRemainingLessons(25, 20), 0);
      expect(BookProgressCalculator.calculateRemainingLessons(0, 0), 0);
      expect(BookProgressCalculator.calculateRemainingLessons(5, 0), 0);
    });

    test('isBehind identifies students behind threshold correctly', () {
      expect(BookProgressCalculator.isBehind(49.9), isTrue);
      expect(BookProgressCalculator.isBehind(0.0), isTrue);
      expect(BookProgressCalculator.isBehind(50.0), isFalse);
      expect(BookProgressCalculator.isBehind(75.0), isFalse);
      expect(BookProgressCalculator.isBehind(100.0), isFalse);
    });

    test('calculateAverage calculates average across percentages safely', () {
      expect(BookProgressCalculator.calculateAverage([]), 0.0);
      expect(BookProgressCalculator.calculateAverage([50.0, 75.0, 100.0]), 75.0);
      expect(BookProgressCalculator.calculateAverage([0.0, 100.0]), 50.0);
    });
  });
}
