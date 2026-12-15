import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:madrasa_soffa/core/pdf/report_pdf_kit.dart';
import 'package:madrasa_soffa/l10n/app_localizations.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../domain/entities/fee_category.dart';
import '../../domain/entities/fee_record.dart';
import '../../domain/entities/student_fee_report.dart';
import '../providers/admin_fee_provider.dart';

/// Builds the fee PDF for one student and one billing month.
class StudentFeeReportPdf {
  /// ASCII-only file name; does not include the student's name.
  static String fileName(StudentFeeReport report) {
    final roll =
        report.student.rollNumber.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '');
    final rollPart = roll.isEmpty ? '' : '_$roll';
    return 'fee_report${rollPart}_${report.billingMonthKey}.pdf';
  }

  static String categoryName(FeeCategory category, String languageCode) {
    String pick(String preferred) =>
        preferred.trim().isNotEmpty ? preferred : category.nameEn;
    switch (languageCode) {
      case 'ur':
        return pick(category.nameUr);
      case 'ar':
        return pick(category.nameAr);
      default:
        return category.nameEn;
    }
  }

  static String amount(AppLocalizations l10n, double value) => l10n
      .currencyFormat(value % 1 == 0
          ? value.toInt().toString()
          : value.toStringAsFixed(2));

  static String statusLabel(AppLocalizations l10n, StudentFeeStatus status) {
    switch (status) {
      case StudentFeeStatus.paid:
        return l10n.paid;
      case StudentFeeStatus.partial:
        return l10n.partial;
      case StudentFeeStatus.unpaid:
        return l10n.unpaid;
      case StudentFeeStatus.notSet:
        return l10n.feeNotSet;
    }
  }

  static PdfColor _statusColor(StudentFeeStatus status) {
    switch (status) {
      case StudentFeeStatus.paid:
        return ReportPdfKit.primary;
      case StudentFeeStatus.partial:
        return const PdfColor.fromInt(0xFFB26A00);
      case StudentFeeStatus.unpaid:
        return const PdfColor.fromInt(0xFFC62828);
      case StudentFeeStatus.notSet:
        return ReportPdfKit.muted;
    }
  }

  static String _balanceName(
    StudentFeeReport report,
    CategoryFeeBalance balance,
    AppLocalizations l10n,
    String languageCode,
  ) {
    final category = report.categoriesById[balance.categoryId];
    if (category != null) return categoryName(category, languageCode);
    if (balance.categoryId == AdminFeeProvider.legacyMonthlyCategoryId) {
      return l10n.monthlyTuition;
    }
    return balance.categoryName;
  }

  static Future<Uint8List> build({
    required StudentFeeReport report,
    required AppLocalizations l10n,
    required String languageCode,
    required ReportPdfFonts fonts,
  }) {
    final kit = ReportPdfKit(
      l10n: l10n,
      languageCode: languageCode,
      fonts: fonts,
    );
    final asOfFormat = DateFormat('d MMM yyyy, HH:mm', languageCode);
    final monthFormat = DateFormat.yMMMM(languageCode);
    final s = report.student;
    final r = report.record;
    final note = const pw.TextStyle(fontSize: 8, color: ReportPdfKit.muted);

    final doc = pw.Document(
      title: l10n.studentFeeReport,
      creator: report.institution.name,
    );

    doc.addPage(
      pw.MultiPage(
        pageTheme: kit.pageTheme(),
        header: (context) =>
            kit.header(report.institution, l10n.studentFeeReport),
        footer: kit.footer,
        build: (context) => [
          kit.infoTable([
            [l10n.studentName, s.name],
            [l10n.fatherName, s.fatherName],
            [l10n.rollNumber, s.rollNumber],
            [l10n.classLabel, report.className],
            [
              l10n.reportBillingMonth,
              monthFormat
                  .format(DateTime(report.billingYear, report.billingMonth)),
            ],
            [l10n.reportAsOf, asOfFormat.format(report.asOf)],
          ]),
          pw.SizedBox(height: 4),
          kit.text(l10n.feeReportScopeNote, style: note),
          pw.SizedBox(height: 14),
          kit.sectionTitle(l10n.feeStatus),
          pw.SizedBox(height: 6),
          _summary(kit, l10n, r),
          pw.SizedBox(height: 14),
          kit.sectionTitle(l10n.feeCategory),
          pw.SizedBox(height: 6),
          if (r.categoryBalances.isEmpty)
            kit.text(l10n.feeReportNoFeeSetup,
                style: const pw.TextStyle(color: ReportPdfKit.muted))
          else
            _categoryTable(kit, l10n, report, languageCode),
          pw.SizedBox(height: 14),
          kit.sectionTitle(l10n.paymentHistory),
          pw.SizedBox(height: 6),
          if (report.monthPayments.isEmpty)
            kit.text(l10n.noPaymentsInBillingMonth,
                style: const pw.TextStyle(color: ReportPdfKit.muted))
          else
            _paymentsTable(kit, l10n, report, languageCode),
          if (r.hasUnclassifiedLegacyPayments) ...[
            pw.SizedBox(height: 4),
            kit.text(
              l10n.reportUnclassifiedPaymentsNote(
                r.unclassifiedLegacyPaymentCount,
                amount(l10n, r.unclassifiedLegacyPaidAmount),
              ),
              style: note,
            ),
          ],
        ],
      ),
    );

    return doc.save();
  }

  static pw.Widget _summary(
    ReportPdfKit kit,
    AppLocalizations l10n,
    StudentFeeRecord r,
  ) {
    final items = <List<String>>[
      [
        l10n.totalFees,
        r.totalFee == null ? l10n.feeNotSet : amount(l10n, r.totalFee!),
      ],
      [l10n.paidAmount, amount(l10n, r.paidAmount)],
      [l10n.remainingAmount, amount(l10n, r.remainingAmount)],
      [l10n.feeStatus, statusLabel(l10n, r.status)],
      [l10n.allTimePaid, amount(l10n, r.allTimePaidAmount)],
    ];
    return pw.Table(
      border: pw.TableBorder.all(color: ReportPdfKit.border, width: 0.6),
      children: [
        pw.TableRow(children: [
          for (final i in items)
            kit.cell(i[0],
                bold: true,
                fill: ReportPdfKit.headerFill,
                center: true,
                fontSize: 8.5),
        ]),
        pw.TableRow(children: [
          for (var k = 0; k < items.length; k++)
            kit.cell(
              items[k][1],
              center: true,
              fontSize: 10.5,
              bold: k == 3,
              color: k == 3 ? _statusColor(r.status) : null,
            ),
        ]),
      ],
    );
  }

  static pw.Widget _categoryTable(
    ReportPdfKit kit,
    AppLocalizations l10n,
    StudentFeeReport report,
    String languageCode,
  ) {
    pw.Widget head(String v, {bool center = true}) => kit.cell(v,
        bold: true, fill: ReportPdfKit.headerFill, center: center, fontSize: 8.5);
    String money(double? v) => v == null ? l10n.feeNotSet : amount(l10n, v);
    return pw.Table(
      border: pw.TableBorder.all(color: ReportPdfKit.border, width: 0.6),
      columnWidths: const {
        0: pw.FlexColumnWidth(2.4),
        1: pw.FlexColumnWidth(1.5),
        2: pw.FlexColumnWidth(1.4),
        3: pw.FlexColumnWidth(1.4),
        4: pw.FlexColumnWidth(1.4),
        5: pw.FlexColumnWidth(1.4),
        6: pw.FlexColumnWidth(1.2),
      },
      children: [
        pw.TableRow(
          repeat: true,
          children: [
            head(l10n.feeCategory, center: false),
            head(l10n.reportFeeType),
            head(l10n.reportClassFee),
            head(l10n.reportPayableFee),
            head(l10n.paidAmount),
            head(l10n.remainingAmount),
            head(l10n.feeStatus),
          ],
        ),
        for (final b in report.record.categoryBalances)
          pw.TableRow(
            children: [
              kit.cell(_balanceName(report, b, l10n, languageCode),
                  fontSize: 9),
              kit.cell(b.isRecurring ? l10n.recurringMonthly : l10n.oneTimeFee,
                  center: true, fontSize: 8.5),
              kit.cell(money(b.baseFee), center: true, fontSize: 9),
              kit.cell(money(b.effectiveFee), center: true, fontSize: 9),
              kit.cell(amount(l10n, b.paidAmount), center: true, fontSize: 9),
              kit.cell(amount(l10n, b.remainingAmount),
                  center: true, fontSize: 9),
              kit.cell(statusLabel(l10n, b.status),
                  center: true,
                  bold: true,
                  fontSize: 9,
                  color: _statusColor(b.status)),
            ],
          ),
      ],
    );
  }

  static pw.Widget _paymentsTable(
    ReportPdfKit kit,
    AppLocalizations l10n,
    StudentFeeReport report,
    String languageCode,
  ) {
    pw.Widget head(String v, {bool center = true}) => kit.cell(v,
        bold: true, fill: ReportPdfKit.headerFill, center: center, fontSize: 9);
    final dateFormat = DateFormat('d MMM yyyy', languageCode);
    String date(String raw) {
      final parsed = DateTime.tryParse(raw.trim());
      return parsed == null ? raw : dateFormat.format(parsed);
    }

    return pw.Table(
      border: pw.TableBorder.all(color: ReportPdfKit.border, width: 0.6),
      columnWidths: const {
        0: pw.FixedColumnWidth(24),
        1: pw.FlexColumnWidth(2),
        2: pw.FlexColumnWidth(3),
        3: pw.FlexColumnWidth(1.6),
      },
      children: [
        pw.TableRow(
          repeat: true,
          children: [
            head('#'),
            head(l10n.paymentDate),
            head(l10n.feeCategory, center: false),
            head(l10n.amount),
          ],
        ),
        for (var i = 0; i < report.monthPayments.length; i++)
          () {
            final p = report.monthPayments[i];
            final category = report.categoriesById[p.categoryId?.trim()];
            return pw.TableRow(
              children: [
                kit.cell('${i + 1}', center: true),
                kit.cell(date(p.date), center: true),
                kit.cell(category == null
                    ? '-'
                    : categoryName(category, languageCode)),
                kit.cell(amount(l10n, p.amount), center: true),
              ],
            );
          }(),
      ],
    );
  }
}
