import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:madrasa_soffa/features/fees/data/models/fee_payment_model.dart';
import 'package:madrasa_soffa/features/fees/domain/entities/fee_payment.dart';
import 'package:madrasa_soffa/features/fees/domain/entities/fee_record.dart';

// ignore: subtype_of_sealed_class
class _FakeDocumentSnapshot implements DocumentSnapshot<Map<String, dynamic>> {
  @override
  final String id;
  final Map<String, dynamic>? _data;

  _FakeDocumentSnapshot({
    required this.id,
    Map<String, dynamic>? data,
  }) : _data = data;

  @override
  Map<String, dynamic>? data() => _data;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  final sampleCreatedAt = DateTime(2026, 5, 10, 14, 30);

  group('FeePayment and FeePaymentModel', () {
    test('preserves legacy constructor without categoryId or billingMonth', () {
      final payment = FeePayment(
        id: 'pay_1',
        studentId: 'stu_1',
        classId: 'cls_1',
        amount: 1500,
        date: '2026-05-10',
        createdAt: sampleCreatedAt,
        recordedBy: 'admin_1',
        institutionId: 'inst_1',
      );

      expect(payment.categoryId, isNull);
      expect(payment.billingMonth, isNull);

      final updated = payment.copyWith(
        categoryId: 'cat_monthly',
        billingMonth: '2026-05',
      );
      expect(updated.categoryId, 'cat_monthly');
      expect(updated.billingMonth, '2026-05');
      expect(updated.amount, 1500);
    });

    test('fromEntity and toFirestore include categoryId and billingMonth when set', () {
      final entity = FeePayment(
        id: 'pay_2',
        studentId: 'stu_1',
        classId: 'cls_1',
        amount: 2000,
        date: '2026-05-10',
        createdAt: sampleCreatedAt,
        recordedBy: 'admin_1',
        institutionId: 'inst_1',
        categoryId: ' cat_books ',
        billingMonth: ' 2026-05 ',
      );

      final model = FeePaymentModel.fromEntity(entity);
      expect(model.categoryId, ' cat_books ');
      expect(model.billingMonth, ' 2026-05 ');

      final map = model.toFirestore();
      expect(map['studentId'], 'stu_1');
      expect(map['classId'], 'cls_1');
      expect(map['amount'], 2000.0);
      expect(map['date'], '2026-05-10');
      expect(map['createdAt'], isA<Timestamp>());
      expect(map['recordedBy'], 'admin_1');
      expect(map['institutionId'], 'inst_1');
      expect(map['categoryId'], 'cat_books');
      expect(map['billingMonth'], '2026-05');
    });

    test('toFirestore omits categoryId and billingMonth when null or blank', () {
      final legacyModel = FeePaymentModel(
        id: 'pay_legacy',
        studentId: 'stu_1',
        classId: 'cls_1',
        amount: 1200,
        date: '2026-05-01',
        createdAt: sampleCreatedAt,
        institutionId: 'inst_1',
      );

      final legacyMap = legacyModel.toFirestore();
      expect(legacyMap.containsKey('categoryId'), isFalse);
      expect(legacyMap.containsKey('billingMonth'), isFalse);

      final blankModel = FeePaymentModel(
        id: 'pay_blank',
        studentId: 'stu_1',
        classId: 'cls_1',
        amount: 1200,
        date: '2026-05-01',
        createdAt: sampleCreatedAt,
        categoryId: '   ',
        billingMonth: '',
      );

      final blankMap = blankModel.toFirestore();
      expect(blankMap.containsKey('categoryId'), isFalse);
      expect(blankMap.containsKey('billingMonth'), isFalse);
    });

    test('fromFirestore deserializes categoryId and billingMonth when present', () {
      final doc = _FakeDocumentSnapshot(
        id: 'pay_3',
        data: {
          'studentId': 'stu_2',
          'classId': 'cls_2',
          'amount': 500,
          'date': '2026-05-15',
          'createdAt': Timestamp.fromDate(sampleCreatedAt),
          'recordedBy': 'admin_1',
          'institutionId': 'inst_1',
          'categoryId': 'cat_exam',
          'billingMonth': '2026-05',
        },
      );

      final model = FeePaymentModel.fromFirestore(doc);
      expect(model.id, 'pay_3');
      expect(model.studentId, 'stu_2');
      expect(model.classId, 'cls_2');
      expect(model.amount, 500.0);
      expect(model.date, '2026-05-15');
      expect(model.createdAt, sampleCreatedAt);
      expect(model.recordedBy, 'admin_1');
      expect(model.institutionId, 'inst_1');
      expect(model.categoryId, 'cat_exam');
      expect(model.billingMonth, '2026-05');
    });

    test('fromFirestore handles legacy documents without categoryId or billingMonth', () {
      final doc = _FakeDocumentSnapshot(
        id: 'pay_legacy_doc',
        data: {
          'studentId': 'stu_2',
          'classId': 'cls_2',
          'amount': 1500,
          'date': '2026-04-05',
          'createdAt': Timestamp.fromDate(sampleCreatedAt),
          'institutionId': 'inst_1',
        },
      );

      final model = FeePaymentModel.fromFirestore(doc);
      expect(model.id, 'pay_legacy_doc');
      expect(model.amount, 1500.0);
      expect(model.categoryId, isNull);
      expect(model.billingMonth, isNull);
    });

    test('fromFirestore normalizes blank categoryId and billingMonth to null', () {
      final doc = _FakeDocumentSnapshot(
        id: 'pay_blank_doc',
        data: {
          'studentId': 'stu_2',
          'classId': 'cls_2',
          'amount': 1500,
          'date': '2026-04-05',
          'createdAt': Timestamp.fromDate(sampleCreatedAt),
          'categoryId': '  ',
          'billingMonth': '',
        },
      );

      final model = FeePaymentModel.fromFirestore(doc);
      expect(model.categoryId, isNull);
      expect(model.billingMonth, isNull);
    });
  });

  group('CategoryFeeBalance and StudentFeeRecord', () {
    test('StudentFeeRecord defaults categoryBalances to empty for legacy callers', () {
      const record = StudentFeeRecord(
        studentId: 'stu_1',
        studentName: 'Ahmad',
        fatherName: 'Ali',
        rollNumber: '101',
        classId: 'cls_1',
        totalFee: 1500,
        paidAmount: 500,
        remainingAmount: 1000,
        status: StudentFeeStatus.partial,
      );

      expect(record.categoryBalances, isEmpty);
    });

    test('StudentFeeRecord stores CategoryFeeBalance breakdown', () {
      const monthlyBalance = CategoryFeeBalance(
        categoryId: 'cat_monthly',
        categoryName: 'Monthly Tuition',
        isRecurring: true,
        baseFee: 1500,
        effectiveFee: 1200,
        paidAmount: 1200,
        remainingAmount: 0,
        status: StudentFeeStatus.paid,
      );
      const booksBalance = CategoryFeeBalance(
        categoryId: 'cat_books',
        categoryName: 'Books',
        isRecurring: false,
        baseFee: 800,
        effectiveFee: 800,
        paidAmount: 300,
        remainingAmount: 500,
        status: StudentFeeStatus.partial,
      );

      const record = StudentFeeRecord(
        studentId: 'stu_1',
        studentName: 'Ahmad',
        fatherName: 'Ali',
        rollNumber: '101',
        classId: 'cls_1',
        totalFee: 2000,
        paidAmount: 1500,
        remainingAmount: 500,
        status: StudentFeeStatus.partial,
        categoryBalances: [monthlyBalance, booksBalance],
      );

      expect(record.categoryBalances, hasLength(2));
      expect(record.categoryBalances.first.categoryId, 'cat_monthly');
      expect(record.categoryBalances.first.isRecurring, isTrue);
      expect(record.categoryBalances.first.effectiveFee, 1200);
      expect(record.categoryBalances.first.status, StudentFeeStatus.paid);
      expect(record.categoryBalances.last.categoryId, 'cat_books');
      expect(record.categoryBalances.last.isRecurring, isFalse);
      expect(record.categoryBalances.last.remainingAmount, 500);
    });
  });
}
