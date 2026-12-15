import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:madrasa_soffa/core/pdf/report_pdf_kit.dart';
import 'package:madrasa_soffa/l10n/app_localizations.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../subjects/domain/entities/subject.dart';
import '../../domain/entities/student_book_progress_report.dart';

/// Builds the book/lesson progress PDF for one student. Progress is a current
/// snapshot, so the report is dated "as of" its generation time.
class StudentBookProgressReportPdf {
  /// ASCII-only file name; does not include the student's name.
  static String fileName(StudentBookProgressReport report) {
    final d = report.asOf;
    final date =
        '${d.year}${d.month.toString().padLeft(2, '0')}${d.day.toString().padLeft(2, '0')}';
    final roll =
        report.student.rollNumber.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '');
    final rollPart = roll.isEmpty ? '' : '_$roll';
    return 'book_progress_report${rollPart}_$date.pdf';
  }

  static String subjectName(Subject subject, String languageCode) {
    String pick(String preferred) =>
        preferred.trim().isNotEmpty ? preferred : subject.nameEn;
    switch (languageCode) {
      case 'ur':
        return pick(subject.nameUr);
      case 'ar':
        return pick(subject.nameAr);
      default:
        return subject.nameEn.trim().isNotEmpty
            ? subject.nameEn
            : (subject.nameUr.trim().isNotEmpty
                ? subject.nameUr
                : subject.nameAr);
    }
  }

  static Future<Uint8List> build({
    required StudentBookProgressReport report,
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
    final dateFormat = DateFormat('d MMM yyyy', languageCode);
    final s = report.student;

    final doc = pw.Document(
      title: l10n.studentBookProgressReport,
      creator: report.institution.name,
    );

    doc.addPage(
      pw.MultiPage(
        pageTheme: kit.pageTheme(),
        header: (context) =>
            kit.header(report.institution, l10n.studentBookProgressReport),
        footer: kit.footer,
        build: (context) => [
          kit.infoTable([
            [l10n.studentName, s.name],
            [l10n.fatherName, s.fatherName],
            [l10n.rollNumber, s.rollNumber],
            [l10n.classLabel, report.className],
            [l10n.reportAsOf, asOfFormat.format(report.asOf)],
          ]),
          pw.SizedBox(height: 4),
          kit.text(
            l10n.progressSnapshotNote,
            style: const pw.TextStyle(fontSize: 8, color: ReportPdfKit.muted),
          ),
          if (report.limitedToTeacherBooks)
            kit.text(
              l10n.reportTeacherBooksOnly,
              style: const pw.TextStyle(fontSize: 8, color: ReportPdfKit.muted),
            ),
          pw.SizedBox(height: 14),
          kit.sectionTitle(l10n.bookProgress),
          pw.SizedBox(height: 6),
          if (report.items.isEmpty)
            pw.Padding(
              padding: const pw.EdgeInsets.symmetric(vertical: 12),
              child: kit.text(
                l10n.noLessonsRecorded,
                style: const pw.TextStyle(color: ReportPdfKit.muted),
              ),
            )
          else ...[
            _summary(kit, l10n, report),
            pw.SizedBox(height: 14),
            kit.sectionTitle(l10n.bookWiseProgress),
            pw.SizedBox(height: 6),
            _booksTable(kit, l10n, report, languageCode, dateFormat),
          ],
        ],
      ),
    );

    return doc.save();
  }

  static pw.Widget _summary(
    ReportPdfKit kit,
    AppLocalizations l10n,
    StudentBookProgressReport report,
  ) {
    final items = <List<String>>[
      [l10n.books, '${report.items.length}'],
      [l10n.completedLessons, '${report.totalCompletedLessons}'],
      [l10n.remainingLessons, '${report.totalRemainingLessons}'],
      [l10n.totalLessons, '${report.totalLessons}'],
      [l10n.averageProgress, kit.percent(report.averageProgressPercentage)],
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
          for (final i in items) kit.cell(i[1], center: true, fontSize: 11),
        ]),
      ],
    );
  }

  static pw.Widget _booksTable(
    ReportPdfKit kit,
    AppLocalizations l10n,
    StudentBookProgressReport report,
    String languageCode,
    DateFormat dateFormat,
  ) {
    pw.Widget head(String v, {bool center = true}) =>
        kit.cell(v, bold: true, fill: ReportPdfKit.headerFill, center: center, fontSize: 9);
    return pw.Table(
      border: pw.TableBorder.all(color: ReportPdfKit.border, width: 0.6),
      columnWidths: const {
        0: pw.FixedColumnWidth(24),
        1: pw.FlexColumnWidth(3),
        2: pw.FlexColumnWidth(1.4),
        3: pw.FlexColumnWidth(1.4),
        4: pw.FlexColumnWidth(1.4),
        5: pw.FlexColumnWidth(1.4),
        6: pw.FlexColumnWidth(2),
      },
      children: [
        pw.TableRow(
          repeat: true,
          children: [
            head('#'),
            head(l10n.reportBook, center: false),
            head(l10n.completedLessons),
            head(l10n.totalLessons),
            head(l10n.remainingLessons),
            head(l10n.reportProgress),
            head(l10n.lastUpdated),
          ],
        ),
        for (var i = 0; i < report.items.length; i++)
          () {
            final item = report.items[i];
            return pw.TableRow(
              children: [
                kit.cell('${i + 1}', center: true),
                kit.cell(subjectName(item.subject, languageCode)),
                kit.cell('${item.completedLessons}', center: true),
                kit.cell('${item.totalLessons}', center: true),
                kit.cell('${item.remainingLessons}', center: true),
                kit.cell(kit.percent(item.progressPercentage),
                    center: true, bold: true, color: ReportPdfKit.primary),
                kit.cell(dateFormat.format(item.updatedAt), center: true, fontSize: 9),
              ],
            );
          }(),
      ],
    );
  }
}
