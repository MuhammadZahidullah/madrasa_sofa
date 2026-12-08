import 'package:flutter_test/flutter_test.dart';
import 'package:madrasa_soffa/features/fees/domain/entities/fee_record.dart';
import 'package:madrasa_soffa/features/fees/domain/services/fee_calculator.dart';

void main() {
  group('FeeCalculator - calculateRemaining', () {
    test('returns 0.0 when totalFee is null', () {
      final remaining = FeeCalculator.calculateRemaining(null, 500.0);
      expect(remaining, 0.0);
    });

    test('returns 0.0 when totalFee is 0 or negative', () {
      expect(FeeCalculator.calculateRemaining(0.0, 100.0), 0.0);
      expect(FeeCalculator.calculateRemaining(-100.0, 50.0), 0.0);
    });

    test('calculates correct remaining when paidAmount is less than totalFee', () {
      final remaining = FeeCalculator.calculateRemaining(1000.0, 400.0);
      expect(remaining, 600.0);
    });

    test('returns 0.0 when paidAmount equals totalFee', () {
      final remaining = FeeCalculator.calculateRemaining(1000.0, 1000.0);
      expect(remaining, 0.0);
    });

    test('never returns negative when paidAmount exceeds totalFee (overpayment safety)', () {
      final remaining = FeeCalculator.calculateRemaining(1000.0, 1500.0);
      expect(remaining, 0.0);
    });

    test('handles negative paidAmount safely by clamping to 0.0 paid', () {
      final remaining = FeeCalculator.calculateRemaining(1000.0, -200.0);
      expect(remaining, 1000.0);
    });
  });

  group('FeeCalculator - determineStatus', () {
    test('returns notSet when totalFee is null', () {
      expect(FeeCalculator.determineStatus(null, 0.0), StudentFeeStatus.notSet);
      expect(FeeCalculator.determineStatus(null, 500.0), StudentFeeStatus.notSet);
    });

    test('returns paid when totalFee is 0.0', () {
      expect(FeeCalculator.determineStatus(0.0, 0.0), StudentFeeStatus.paid);
    });

    test('returns unpaid when paidAmount is zero or negative', () {
      expect(FeeCalculator.determineStatus(1000.0, 0.0), StudentFeeStatus.unpaid);
      expect(FeeCalculator.determineStatus(1000.0, -50.0), StudentFeeStatus.unpaid);
    });

    test('returns partial when paidAmount is between 0 and totalFee', () {
      expect(FeeCalculator.determineStatus(1000.0, 250.0), StudentFeeStatus.partial);
      expect(FeeCalculator.determineStatus(1000.0, 999.0), StudentFeeStatus.partial);
    });

    test('returns paid when paidAmount is equal to or greater than totalFee', () {
      expect(FeeCalculator.determineStatus(1000.0, 1000.0), StudentFeeStatus.paid);
      expect(FeeCalculator.determineStatus(1000.0, 1200.0), StudentFeeStatus.paid);
    });
  });

  group('FeeCalculator - calculateClassSummary', () {
    test('returns zero summary for empty student list', () {
      final summary = FeeCalculator.calculateClassSummary(
        classId: 'class_1',
        records: [],
      );

      expect(summary.classId, 'class_1');
      expect(summary.totalStudents, 0);
      expect(summary.totalFees, 0.0);
      expect(summary.paidAmount, 0.0);
      expect(summary.remainingAmount, 0.0);
      expect(summary.paidStudents, 0);
      expect(summary.outstandingStudents, 0);
      expect(summary.unassignedCount, 0);
    });

    test('aggregates mixed statuses and handles notSet total fees correctly', () {
      final records = [
        const StudentFeeRecord(
          studentId: 's1',
          studentName: 'Student 1',
          fatherName: 'Father 1',
          rollNumber: '001',
          classId: 'class_1',
          section: 'A',
          totalFee: 1000.0,
          paidAmount: 1000.0,
          remainingAmount: 0.0,
          status: StudentFeeStatus.paid,
        ),
        const StudentFeeRecord(
          studentId: 's2',
          studentName: 'Student 2',
          fatherName: 'Father 2',
          rollNumber: '002',
          classId: 'class_1',
          section: 'A',
          totalFee: 1000.0,
          paidAmount: 400.0,
          remainingAmount: 600.0,
          status: StudentFeeStatus.partial,
        ),
        const StudentFeeRecord(
          studentId: 's3',
          studentName: 'Student 3',
          fatherName: 'Father 3',
          rollNumber: '003',
          classId: 'class_1',
          section: 'A',
          totalFee: 1000.0,
          paidAmount: 0.0,
          remainingAmount: 1000.0,
          status: StudentFeeStatus.unpaid,
        ),
        const StudentFeeRecord(
          studentId: 's4',
          studentName: 'Student 4',
          fatherName: 'Father 4',
          rollNumber: '004',
          classId: 'class_1',
          section: 'B',
          totalFee: null, // Fee not set in schema
          paidAmount: 0.0,
          remainingAmount: 0.0,
          status: StudentFeeStatus.notSet,
        ),
      ];

      final summary = FeeCalculator.calculateClassSummary(
        classId: 'class_1',
        records: records,
      );

      expect(summary.totalStudents, 4);
      expect(summary.totalFees, 3000.0); // Only s1, s2, s3 have total fees
      expect(summary.paidAmount, 1400.0); // 1000 + 400
      expect(summary.remainingAmount, 1600.0); // 600 + 1000
      expect(summary.paidStudents, 1);
      expect(summary.outstandingStudents, 2); // s2 (partial) + s3 (unpaid)
      expect(summary.unassignedCount, 1); // s4
    });
  });
}
