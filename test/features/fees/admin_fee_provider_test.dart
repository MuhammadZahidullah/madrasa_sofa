import 'package:flutter_test/flutter_test.dart';
import 'package:madrasa_soffa/features/fees/domain/entities/fee_record.dart';
import 'package:madrasa_soffa/features/fees/presentation/providers/admin_fee_provider.dart';
import 'package:madrasa_soffa/features/students/domain/entities/student.dart';
import 'package:madrasa_soffa/models/fee.dart';

void main() {
  group('AdminFeeProvider Tests', () {
    late AdminFeeProvider provider;

    final testStudents = [
      Student(
        id: '1',
        name: 'Abdullah Khan',
        fatherName: 'Tariq Khan',
        classId: 'class_1',
        rollNumber: '101',
        isActive: true,
        createdAt: DateTime.now(),
      ),
      Student(
        id: '2',
        name: 'Bilal Ahmad',
        fatherName: 'Saeed Ahmad',
        classId: 'class_1',
        rollNumber: '102',
        isActive: true,
        createdAt: DateTime.now(),
      ),
      Student(
        id: '3',
        name: 'Hamza Farooq',
        fatherName: 'Farooq Azam',
        classId: 'class_2',
        rollNumber: '201',
        isActive: true,
        createdAt: DateTime.now(),
      ),
    ];

    final testLegacyFees = [
      Fee(
        id: 1,
        studentId: 1,
        amount: 500.0,
        date: '2026-05-10',
      ),
      Fee(
        id: 2,
        studentId: 1,
        amount: 500.0,
        date: '2026-06-10',
      ),
      Fee(
        id: 3,
        studentId: 2,
        amount: 300.0,
        date: '2026-05-10',
      ),
    ];

    setUp(() {
      provider = AdminFeeProvider();
    });

    test('initial state has default filter values and empty records', () {
      expect(provider.isLoading, isFalse);
      expect(provider.errorMessage, isNull);
      expect(provider.selectedClassId, isNull);
      expect(provider.selectedSection, 'all');
      expect(provider.searchQuery, '');
      expect(provider.statusFilter, 'all');
      expect(provider.selectedStudent, isNull);
      expect(provider.classSummary, isNull);
      expect(provider.filteredFeeRecords, isEmpty);
    });

    test('selectClassId updates selectedClassId and resets selectedStudent', () {
      provider.selectClassId('class_1');
      expect(provider.selectedClassId, 'class_1');

      provider.selectStudent(
        const StudentFeeRecord(
          studentId: '1',
          studentName: 'Abdullah',
          fatherName: 'Tariq',
          rollNumber: '101',
          classId: 'class_1',
          section: 'A',
          totalFee: 1000.0,
          paidAmount: 1000.0,
          remainingAmount: 0.0,
          status: StudentFeeStatus.paid,
        ),
      );
      expect(provider.selectedStudent, isNotNull);

      provider.selectClassId('class_2');
      expect(provider.selectedClassId, 'class_2');
      expect(provider.selectedStudent, isNull);
    });

    test('computeFees populates records and summaries with fee structure', () {
      provider.computeFees(
        classId: 'class_1',
        students: testStudents,
        legacyFees: testLegacyFees,
        classFeeStructure: {'class_1': 1000.0},
      );

      expect(provider.selectedClassId, 'class_1');
      expect(provider.filteredFeeRecords.length, 2); // Only class_1 students

      final student1 = provider.filteredFeeRecords.firstWhere((r) => r.studentId == '1');
      expect(student1.studentName, 'Abdullah Khan');
      expect(student1.totalFee, 1000.0);
      expect(student1.paidAmount, 1000.0); // 500 + 500
      expect(student1.remainingAmount, 0.0);
      expect(student1.status, StudentFeeStatus.paid);
      expect(student1.payments.length, 2);

      final student2 = provider.filteredFeeRecords.firstWhere((r) => r.studentId == '2');
      expect(student2.studentName, 'Bilal Ahmad');
      expect(student2.totalFee, 1000.0);
      expect(student2.paidAmount, 300.0);
      expect(student2.remainingAmount, 700.0);
      expect(student2.status, StudentFeeStatus.partial);
      expect(student2.payments.length, 1);

      final summary = provider.classSummary;
      expect(summary, isNotNull);
      expect(summary!.totalStudents, 2);
      expect(summary.totalFees, 2000.0);
      expect(summary.paidAmount, 1300.0);
      expect(summary.remainingAmount, 700.0);
      expect(summary.paidStudents, 1);
      expect(summary.outstandingStudents, 1);
    });

    test('computeFees handles missing fee structure safely (notSet status)', () {
      provider.computeFees(
        classId: 'class_1',
        students: testStudents,
        legacyFees: testLegacyFees,
        // No classFeeStructure supplied
      );

      expect(provider.filteredFeeRecords.length, 2);
      for (var r in provider.filteredFeeRecords) {
        expect(r.totalFee, isNull);
        expect(r.remainingAmount, 0.0);
        expect(r.status, StudentFeeStatus.notSet);
      }

      final summary = provider.classSummary!;
      expect(summary.totalStudents, 2);
      expect(summary.totalFees, 0.0);
      expect(summary.paidAmount, 1300.0);
      expect(summary.unassignedCount, 2);
    });

    test('searchQuery filters by name, roll number, and father name', () {
      provider.computeFees(
        classId: 'class_1',
        students: testStudents,
        legacyFees: testLegacyFees,
        classFeeStructure: {'class_1': 1000.0},
      );

      // Search by name
      provider.setSearchQuery('Abdullah');
      expect(provider.filteredFeeRecords.length, 1);
      expect(provider.filteredFeeRecords.first.studentName, 'Abdullah Khan');

      // Search by roll number
      provider.setSearchQuery('102');
      expect(provider.filteredFeeRecords.length, 1);
      expect(provider.filteredFeeRecords.first.studentName, 'Bilal Ahmad');

      // Search by father name
      provider.setSearchQuery('Tariq');
      expect(provider.filteredFeeRecords.length, 1);
      expect(provider.filteredFeeRecords.first.studentName, 'Abdullah Khan');

      // Search no match
      provider.setSearchQuery('NonExistent');
      expect(provider.filteredFeeRecords, isEmpty);

      // Clear search
      provider.setSearchQuery('');
      expect(provider.filteredFeeRecords.length, 2);
    });

    test('statusFilter filters by paid, partial, unpaid, notSet', () {
      provider.computeFees(
        classId: 'class_1',
        students: testStudents,
        legacyFees: testLegacyFees,
        classFeeStructure: {'class_1': 1000.0},
      );

      // Filter paid
      provider.setStatusFilter('paid');
      expect(provider.filteredFeeRecords.length, 1);
      expect(provider.filteredFeeRecords.first.studentId, '1');

      // Filter partial
      provider.setStatusFilter('partial');
      expect(provider.filteredFeeRecords.length, 1);
      expect(provider.filteredFeeRecords.first.studentId, '2');

      // Filter unpaid
      provider.setStatusFilter('unpaid');
      expect(provider.filteredFeeRecords, isEmpty);

      // Reset to all
      provider.setStatusFilter('all');
      expect(provider.filteredFeeRecords.length, 2);
    });
  });
}
