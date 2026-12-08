import 'package:flutter_test/flutter_test.dart';
import 'package:madrasa_soffa/features/results/domain/results_domain.dart';

void main() {
  group('MarksCalculator Validation Tests', () {
    test('validates valid marks without throwing', () {
      expect(
        () => MarksCalculator.validate(obtainedMarks: 85, totalMarks: 100),
        returnsNormally,
      );
      expect(
        () => MarksCalculator.validate(obtainedMarks: 0, totalMarks: 100),
        returnsNormally,
      );
      expect(
        () => MarksCalculator.validate(obtainedMarks: 100, totalMarks: 100),
        returnsNormally,
      );
      expect(
        () => MarksCalculator.validate(obtainedMarks: 0, totalMarks: 50, isAbsent: true),
        returnsNormally,
      );
    });

    test('isValid returns true for valid marks and false for invalid marks', () {
      expect(MarksCalculator.isValid(obtainedMarks: 75, totalMarks: 100), isTrue);
      expect(MarksCalculator.isValid(obtainedMarks: -1, totalMarks: 100), isFalse);
      expect(MarksCalculator.isValid(obtainedMarks: 101, totalMarks: 100), isFalse);
      expect(MarksCalculator.isValid(obtainedMarks: 50, totalMarks: 0), isFalse);
      expect(MarksCalculator.isValid(obtainedMarks: 50, totalMarks: -10), isFalse);
    });

    test('throws ArgumentError when totalMarks <= 0 (avoids division by zero)', () {
      expect(
        () => MarksCalculator.validate(obtainedMarks: 50, totalMarks: 0),
        throwsA(isA<ArgumentError>().having((e) => e.name, 'name', 'totalMarks')),
      );

      expect(
        () => MarksCalculator.validate(obtainedMarks: 50, totalMarks: -50),
        throwsA(isA<ArgumentError>().having((e) => e.name, 'name', 'totalMarks')),
      );

      expect(
        () => MarksCalculator.calculatePercentage(obtainedMarks: 50, totalMarks: 0),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('throws ArgumentError when obtainedMarks is negative', () {
      expect(
        () => MarksCalculator.validate(obtainedMarks: -0.5, totalMarks: 100),
        throwsA(isA<ArgumentError>().having((e) => e.name, 'name', 'obtainedMarks')),
      );

      expect(
        () => MarksCalculator.calculatePercentage(obtainedMarks: -10, totalMarks: 100),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('throws ArgumentError when obtainedMarks exceeds totalMarks', () {
      expect(
        () => MarksCalculator.validate(obtainedMarks: 100.5, totalMarks: 100),
        throwsA(isA<ArgumentError>().having((e) => e.name, 'name', 'obtainedMarks')),
      );

      expect(
        () => MarksCalculator.calculatePercentage(obtainedMarks: 55, totalMarks: 50),
        throwsA(isA<ArgumentError>()),
      );
    });
  });

  group('MarksCalculator Percentage Calculation Tests', () {
    test('calculates full marks percentage correctly', () {
      expect(MarksCalculator.calculatePercentage(obtainedMarks: 100, totalMarks: 100), 100.0);
      expect(MarksCalculator.calculatePercentage(obtainedMarks: 75, totalMarks: 75), 100.0);
    });

    test('calculates zero marks percentage correctly', () {
      expect(MarksCalculator.calculatePercentage(obtainedMarks: 0, totalMarks: 100), 0.0);
      expect(MarksCalculator.calculatePercentage(obtainedMarks: 0, totalMarks: 50), 0.0);
    });

    test('calculates fractional and decimal percentages rounded to 2 decimal places', () {
      // 1/3 * 100 = 33.333333... -> 33.33
      expect(MarksCalculator.calculatePercentage(obtainedMarks: 25, totalMarks: 75), 33.33);
      // 2/3 * 100 = 66.666666... -> 66.67
      expect(MarksCalculator.calculatePercentage(obtainedMarks: 50, totalMarks: 75), 66.67);
      expect(MarksCalculator.calculatePercentage(obtainedMarks: 88.5, totalMarks: 100), 88.5);
    });

    test('returns 0.0 percentage when student is absent', () {
      expect(
        MarksCalculator.calculatePercentage(obtainedMarks: 85, totalMarks: 100, isAbsent: true),
        0.0,
      );
      expect(
        MarksCalculator.calculatePercentage(obtainedMarks: 0, totalMarks: 100, isAbsent: true),
        0.0,
      );
    });
  });

  group('MarksCalculator Pass/Fail Tests', () {
    test('passing marks boundary evaluations', () {
      // Exactly at passing marks (40/100) -> pass
      expect(MarksCalculator.isPassing(obtainedMarks: 40.0, passingMarks: 40.0), isTrue);
      // Above passing marks (40.1/100) -> pass
      expect(MarksCalculator.isPassing(obtainedMarks: 40.1, passingMarks: 40.0), isTrue);
      // Below passing marks (39.9/100) -> fail
      expect(MarksCalculator.isPassing(obtainedMarks: 39.9, passingMarks: 40.0), isFalse);
      // Zero marks -> fail
      expect(MarksCalculator.isPassing(obtainedMarks: 0.0, passingMarks: 40.0), isFalse);
    });

    test('custom passing threshold evaluations', () {
      expect(MarksCalculator.isPassing(obtainedMarks: 50.0, passingMarks: 50.0), isTrue);
      expect(MarksCalculator.isPassing(obtainedMarks: 49.0, passingMarks: 50.0), isFalse);
      expect(MarksCalculator.isPassing(obtainedMarks: 20.0, passingMarks: 20.0), isTrue);
    });

    test('absent student is always marked as not passed (failed)', () {
      expect(
        MarksCalculator.isPassing(obtainedMarks: 100.0, passingMarks: 40.0, isAbsent: true),
        isFalse,
      );
      expect(
        MarksCalculator.isPassing(obtainedMarks: 40.0, passingMarks: 40.0, isAbsent: true),
        isFalse,
      );
      expect(
        MarksCalculator.isPassing(obtainedMarks: 0.0, passingMarks: 40.0, isAbsent: true),
        isFalse,
      );
    });
  });

  group('MarksCalculator Grade Calculation Tests', () {
    test('calculates correct grades for standard thresholds', () {
      // A+ (>= 90%)
      expect(MarksCalculator.calculateGrade(obtainedMarks: 100, totalMarks: 100), 'A+');
      expect(MarksCalculator.calculateGrade(obtainedMarks: 90, totalMarks: 100), 'A+');

      // A (80% - 89.99%)
      expect(MarksCalculator.calculateGrade(obtainedMarks: 89.99, totalMarks: 100), 'A');
      expect(MarksCalculator.calculateGrade(obtainedMarks: 80, totalMarks: 100), 'A');

      // B (70% - 79.99%)
      expect(MarksCalculator.calculateGrade(obtainedMarks: 79.99, totalMarks: 100), 'B');
      expect(MarksCalculator.calculateGrade(obtainedMarks: 70, totalMarks: 100), 'B');

      // C (60% - 69.99%)
      expect(MarksCalculator.calculateGrade(obtainedMarks: 69.99, totalMarks: 100), 'C');
      expect(MarksCalculator.calculateGrade(obtainedMarks: 60, totalMarks: 100), 'C');

      // D (50% - 59.99%)
      expect(MarksCalculator.calculateGrade(obtainedMarks: 59.99, totalMarks: 100), 'D');
      expect(MarksCalculator.calculateGrade(obtainedMarks: 50, totalMarks: 100), 'D');

      // Below 50% but above/at passingMarks (40) -> F (by tier)
      expect(MarksCalculator.calculateGrade(obtainedMarks: 45, totalMarks: 100, passingMarks: 40), 'F');

      // Below passingMarks (e.g. 39.9) -> F
      expect(MarksCalculator.calculateGrade(obtainedMarks: 39.9, totalMarks: 100, passingMarks: 40), 'F');
      expect(MarksCalculator.calculateGrade(obtainedMarks: 0, totalMarks: 100, passingMarks: 40), 'F');
    });

    test('non-100 totalMarks scale grades properly', () {
      // 45 / 50 = 90% -> A+
      expect(MarksCalculator.calculateGrade(obtainedMarks: 45, totalMarks: 50), 'A+');
      // 40 / 50 = 80% -> A
      expect(MarksCalculator.calculateGrade(obtainedMarks: 40, totalMarks: 50), 'A');
      // 35 / 50 = 70% -> B
      expect(MarksCalculator.calculateGrade(obtainedMarks: 35, totalMarks: 50), 'B');
      // 19 / 50 = 38% (below passing 20/50 = 40%) -> F
      expect(MarksCalculator.calculateGrade(obtainedMarks: 19, totalMarks: 50, passingMarks: 20), 'F');
    });

    test('absent student receives Absent grade', () {
      expect(
        MarksCalculator.calculateGrade(obtainedMarks: 95, totalMarks: 100, isAbsent: true),
        'Absent',
      );
      expect(
        MarksCalculator.calculateGrade(obtainedMarks: 0, totalMarks: 100, isAbsent: true),
        'Absent',
      );
    });

    test('supports custom grading scales', () {
      const customScale = GradingScale(
        tiers: [
          GradeTier(grade: 'ممتاز', titleEn: 'Mumtaz', titleUr: 'ممتاز', titleAr: 'ممتاز', minPercentage: 80.0),
          GradeTier(grade: 'جيد جداً', titleEn: 'Jayyid Jiddan', titleUr: 'جید جداً', titleAr: 'جيد جداً', minPercentage: 65.0),
          GradeTier(grade: 'جيد', titleEn: 'Jayyid', titleUr: 'جید', titleAr: 'جيد', minPercentage: 50.0),
          GradeTier(grade: 'مقبول', titleEn: 'Maqbool', titleUr: 'مقبول', titleAr: 'مقبول', minPercentage: 40.0),
        ],
        failGrade: 'راسب',
        absentGrade: 'غائب',
      );

      expect(
        MarksCalculator.calculateGrade(
          obtainedMarks: 85,
          totalMarks: 100,
          scale: customScale,
        ),
        'ممتاز',
      );

      expect(
        MarksCalculator.calculateGrade(
          obtainedMarks: 72,
          totalMarks: 100,
          scale: customScale,
        ),
        'جيد جداً',
      );

      expect(
        MarksCalculator.calculateGrade(
          obtainedMarks: 42,
          totalMarks: 100,
          scale: customScale,
        ),
        'مقبول',
      );

      expect(
        MarksCalculator.calculateGrade(
          obtainedMarks: 35,
          totalMarks: 100,
          passingMarks: 40,
          scale: customScale,
        ),
        'راسب',
      );

      expect(
        MarksCalculator.calculateGrade(
          obtainedMarks: 0,
          totalMarks: 100,
          isAbsent: true,
          scale: customScale,
        ),
        'غائب',
      );
    });
  });

  group('MarksCalculator Full Evaluation Tests', () {
    test('evaluates passing student with full marks', () {
      final eval = MarksCalculator.evaluate(obtainedMarks: 100, totalMarks: 100);
      expect(eval.percentage, 100.0);
      expect(eval.grade, 'A+');
      expect(eval.isPassed, isTrue);
      expect(eval.isAbsent, isFalse);
      expect(eval.tier?.titleEn, 'Outstanding');
      expect(eval.tier?.titleUr, 'ممتاز ترین');
    });

    test('evaluates student with boundary passing marks', () {
      final eval = MarksCalculator.evaluate(
        obtainedMarks: 40,
        totalMarks: 100,
        passingMarks: 40,
      );
      expect(eval.percentage, 40.0);
      expect(eval.grade, 'F'); // Below D tier (50%), but passed mark threshold
      expect(eval.isPassed, isTrue);
      expect(eval.isAbsent, isFalse);
    });

    test('evaluates failing student', () {
      final eval = MarksCalculator.evaluate(
        obtainedMarks: 35,
        totalMarks: 100,
        passingMarks: 40,
      );
      expect(eval.percentage, 35.0);
      expect(eval.grade, 'F');
      expect(eval.isPassed, isFalse);
      expect(eval.isAbsent, isFalse);
      expect(eval.tier, isNull);
    });

    test('evaluates absent student', () {
      final eval = MarksCalculator.evaluate(
        obtainedMarks: 0,
        totalMarks: 100,
        isAbsent: true,
      );
      expect(eval.percentage, 0.0);
      expect(eval.grade, 'Absent');
      expect(eval.isPassed, isFalse);
      expect(eval.isAbsent, isTrue);
      expect(eval.tier, isNull);
    });
  });
}
