class BookProgressCalculator {
  /// Progress Percentage = (Completed Lessons / Total Lessons) × 100
  /// Handles zero lessons safely without division by zero.
  /// Does not invent progress values. Clamped between 0.0 and 100.0.
  static double calculateProgressPercentage(int completedLessons, int totalLessons) {
    if (totalLessons <= 0) {
      return 0.0;
    }
    if (completedLessons <= 0) {
      return 0.0;
    }
    final percentage = (completedLessons / totalLessons) * 100.0;
    if (percentage > 100.0) {
      return 100.0;
    }
    return double.parse(percentage.toStringAsFixed(1));
  }

  /// Remaining Lessons = max(0, Total Lessons - Completed Lessons)
  static int calculateRemainingLessons(int completedLessons, int totalLessons) {
    if (totalLessons <= 0) return 0;
    final remaining = totalLessons - completedLessons;
    return remaining < 0 ? 0 : remaining;
  }

  /// Determines if a progress percentage is considered "behind".
  /// Default threshold is 50.0% completion.
  static bool isBehind(double progressPercentage, {double threshold = 50.0}) {
    return progressPercentage < threshold;
  }

  /// Calculates average progress across multiple percentages safely.
  static double calculateAverage(List<double> percentages) {
    if (percentages.isEmpty) return 0.0;
    final sum = percentages.fold<double>(0.0, (prev, curr) => prev + curr);
    final avg = sum / percentages.length;
    return double.parse(avg.toStringAsFixed(1));
  }
}
