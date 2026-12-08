/// Represents a single grade tier within a [GradingScale].
class GradeTier {
  /// The letter or qualitative symbol, e.g. "A+", "A", "B", "C", "D".
  final String grade;

  /// English descriptive title, e.g. "Outstanding".
  final String titleEn;

  /// Urdu descriptive title, e.g. "ممتاز ترین".
  final String titleUr;

  /// Arabic descriptive title, e.g. "ممتاز مرتفع".
  final String titleAr;

  /// The minimum percentage required to achieve this tier (inclusive).
  final double minPercentage;

  const GradeTier({
    required this.grade,
    required this.titleEn,
    required this.titleUr,
    required this.titleAr,
    required this.minPercentage,
  });
}

/// Fully configurable grading scale with documented defaults.
///
/// Default Grading Scale:
/// - A+ (>= 90%): Outstanding / ممتاز ترین / ممتاز مرتفع
/// - A  (>= 80%): Excellent / ممتاز / ممتاز
/// - B  (>= 70%): Very Good / جید جداً / جيد جداً
/// - C  (>= 60%): Good / جید / جيد
/// - D  (>= 50%): Satisfactory / مقبول / مقبول
/// - F  (< 50% or below passingMarks): Fail / راسب / راسب
/// - Absent: Absent / غائب / غائب
class GradingScale {
  final List<GradeTier> tiers;
  final String failGrade;
  final String absentGrade;

  const GradingScale({
    required this.tiers,
    this.failGrade = 'F',
    this.absentGrade = 'Absent',
  });

  /// Standard configurable default grading scale.
  static const GradingScale defaultScale = GradingScale(
    tiers: [
      GradeTier(
        grade: 'A+',
        titleEn: 'Outstanding',
        titleUr: 'ممتاز ترین',
        titleAr: 'ممتاز مرتفع',
        minPercentage: 90.0,
      ),
      GradeTier(
        grade: 'A',
        titleEn: 'Excellent',
        titleUr: 'ممتاز',
        titleAr: 'ممتاز',
        minPercentage: 80.0,
      ),
      GradeTier(
        grade: 'B',
        titleEn: 'Very Good',
        titleUr: 'جید جداً',
        titleAr: 'جيد جداً',
        minPercentage: 70.0,
      ),
      GradeTier(
        grade: 'C',
        titleEn: 'Good',
        titleUr: 'جید',
        titleAr: 'جيد',
        minPercentage: 60.0,
      ),
      GradeTier(
        grade: 'D',
        titleEn: 'Satisfactory',
        titleUr: 'مقبول',
        titleAr: 'مقبول',
        minPercentage: 50.0,
      ),
    ],
    failGrade: 'F',
    absentGrade: 'Absent',
  );
}

/// Encapsulates the complete evaluation of a student's marks.
class MarkEvaluation {
  final double percentage;
  final String grade;
  final bool isPassed;
  final bool isAbsent;
  final GradeTier? tier;

  const MarkEvaluation({
    required this.percentage,
    required this.grade,
    required this.isPassed,
    required this.isAbsent,
    this.tier,
  });

  @override
  String toString() {
    return 'MarkEvaluation(percentage: $percentage, grade: $grade, isPassed: $isPassed, isAbsent: $isAbsent)';
  }
}

/// Pure domain calculation service for student marks and exam results.
class MarksCalculator {
  const MarksCalculator._();

  /// Validates mark values. Throws [ArgumentError] if constraints are violated.
  ///
  /// Constraints:
  /// - [totalMarks] must be strictly greater than 0.
  /// - [obtainedMarks] must be greater than or equal to 0.
  /// - [obtainedMarks] must not exceed [totalMarks].
  static void validate({
    required double obtainedMarks,
    required double totalMarks,
    bool isAbsent = false,
  }) {
    if (totalMarks <= 0) {
      throw ArgumentError.value(
        totalMarks,
        'totalMarks',
        'Total marks must be greater than zero.',
      );
    }
    if (obtainedMarks < 0) {
      throw ArgumentError.value(
        obtainedMarks,
        'obtainedMarks',
        'Obtained marks cannot be negative.',
      );
    }
    if (obtainedMarks > totalMarks) {
      throw ArgumentError.value(
        obtainedMarks,
        'obtainedMarks',
        'Obtained marks ($obtainedMarks) cannot exceed total marks ($totalMarks).',
      );
    }
  }

  /// Returns true if marks are mathematically valid, without throwing exceptions.
  static bool isValid({
    required double obtainedMarks,
    required double totalMarks,
    bool isAbsent = false,
  }) {
    if (totalMarks <= 0) return false;
    if (obtainedMarks < 0) return false;
    if (obtainedMarks > totalMarks) return false;
    return true;
  }

  /// Calculates percentage: (obtainedMarks / totalMarks) * 100.
  ///
  /// - Returns `0.0` if [isAbsent] is true.
  /// - Avoids division by zero by validating [totalMarks] > 0.
  /// - Returns a double rounded to two decimal places.
  static double calculatePercentage({
    required double obtainedMarks,
    required double totalMarks,
    bool isAbsent = false,
  }) {
    if (isAbsent) {
      return 0.0;
    }
    validate(
      obtainedMarks: obtainedMarks,
      totalMarks: totalMarks,
      isAbsent: isAbsent,
    );
    final raw = (obtainedMarks / totalMarks) * 100.0;
    return double.parse(raw.toStringAsFixed(2));
  }

  /// Determines whether a mark meets or exceeds the required passing marks.
  ///
  /// - An absent student is always marked as not passed (returns `false`).
  /// - If [passingMarks] is not provided, defaults to 40% of [totalMarks] (or 40.0 if totalMarks not provided).
  /// - Returns `true` if [obtainedMarks] >= effective passing marks.
  static bool isPassing({
    required double obtainedMarks,
    double? passingMarks,
    double? totalMarks,
    bool isAbsent = false,
  }) {
    if (isAbsent) return false;
    final effectivePassingMarks = passingMarks ?? ((totalMarks ?? 100.0) * 0.40);
    return obtainedMarks >= effectivePassingMarks;
  }

  /// Calculates the letter or qualitative grade.
  ///
  /// - If [isAbsent] is true, returns [GradingScale.absentGrade] (default "Absent").
  /// - If [passingMarks] is not provided, defaults to 40% of [totalMarks].
  /// - If [obtainedMarks] < effective passing marks, returns [GradingScale.failGrade] (default "F").
  /// - Otherwise, evaluates percentage against [GradingScale.tiers] ordered by descending [minPercentage].
  static String calculateGrade({
    required double obtainedMarks,
    required double totalMarks,
    double? passingMarks,
    bool isAbsent = false,
    GradingScale scale = GradingScale.defaultScale,
  }) {
    if (isAbsent) {
      return scale.absentGrade;
    }

    validate(
      obtainedMarks: obtainedMarks,
      totalMarks: totalMarks,
      isAbsent: isAbsent,
    );

    final effectivePassingMarks = passingMarks ?? (totalMarks * 0.40);

    if (obtainedMarks < effectivePassingMarks) {
      return scale.failGrade;
    }

    final percentage = calculatePercentage(
      obtainedMarks: obtainedMarks,
      totalMarks: totalMarks,
      isAbsent: isAbsent,
    );

    for (final tier in scale.tiers) {
      if (percentage >= tier.minPercentage) {
        return tier.grade;
      }
    }

    return scale.failGrade;
  }

  /// Evaluates marks comprehensively, returning a complete [MarkEvaluation].
  static MarkEvaluation evaluate({
    required double obtainedMarks,
    required double totalMarks,
    double? passingMarks,
    bool isAbsent = false,
    GradingScale scale = GradingScale.defaultScale,
  }) {
    if (isAbsent) {
      return MarkEvaluation(
        percentage: 0.0,
        grade: scale.absentGrade,
        isPassed: false,
        isAbsent: true,
        tier: null,
      );
    }

    validate(
      obtainedMarks: obtainedMarks,
      totalMarks: totalMarks,
      isAbsent: isAbsent,
    );

    final effectivePassingMarks = passingMarks ?? (totalMarks * 0.40);

    final percentage = calculatePercentage(
      obtainedMarks: obtainedMarks,
      totalMarks: totalMarks,
    );

    final passed = isPassing(
      obtainedMarks: obtainedMarks,
      passingMarks: effectivePassingMarks,
    );

    if (!passed) {
      return MarkEvaluation(
        percentage: percentage,
        grade: scale.failGrade,
        isPassed: false,
        isAbsent: false,
        tier: null,
      );
    }

    GradeTier? matchedTier;
    String grade = scale.failGrade;

    for (final tier in scale.tiers) {
      if (percentage >= tier.minPercentage) {
        matchedTier = tier;
        grade = tier.grade;
        break;
      }
    }

    return MarkEvaluation(
      percentage: percentage,
      grade: grade,
      isPassed: passed,
      isAbsent: false,
      tier: matchedTier,
    );
  }
}

