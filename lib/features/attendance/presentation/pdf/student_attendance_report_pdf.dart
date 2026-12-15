import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:madrasa_soffa/core/pdf/report_pdf_kit.dart';
import 'package:madrasa_soffa/l10n/app_localizations.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../domain/entities/attendance.dart';
import '../../domain/entities/student_attendance_report.dart';

/// Fonts for the attendance PDF (shared with other reports).
typedef StudentAttendanceReportFonts = ReportPdfFonts;

/// Builds the attendance-only PDF for one student.
class StudentAttendanceReportPdf {
  static bool isRtl(String languageCode) => ReportPdfKit.isRtl(languageCode);

  /// ASCII-only file name; does not include the student's name.
  static String fileName(StudentAttendanceReport report) {
    String key(DateTime d) =>
        '${d.year}${d.month.toString().padLeft(2, '0')}${d.day.toString().padLeft(2, '0')}';
    final roll =
        report.student.rollNumber.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '');
    final rollPart = roll.isEmpty ? '' : '_$roll';
    return 'attendance_report$rollPart'
        '_${key(report.startDate)}_${key(report.endDate)}.pdf';
  }

  static String statusLabel(AttendanceStatus? status, AppLocalizations l10n) {
    switch (status) {
      case AttendanceStatus.present:
        return l10n.present;
      case AttendanceStatus.absent:
        return l10n.absent;
      case AttendanceStatus.leave:
        return l10n.leave;
      case null:
        return l10n.notMarked;
    }
  }

  static Future<Uint8List> build({
    required StudentAttendanceReport report,
    required AppLocalizations l10n,
    required String languageCode,
    required StudentAttendanceReportFonts fonts,
  }) {
    final kit = ReportPdfKit(
      l10n: l10n,
      languageCode: languageCode,
      fonts: fonts,
    );
    final dateFormat = DateFormat('d MMM yyyy', languageCode);
    final dayFormat = DateFormat.EEEE(languageCode);
    final generatedFormat = DateFormat('d MMM yyyy, HH:mm', languageCode);
    final s = report.student;
    final st = report.stats;

    final doc = pw.Document(
      title: l10n.studentAttendanceReport,
      creator: report.institution.name,
    );

    doc.addPage(
      pw.MultiPage(
        pageTheme: kit.pageTheme(),
        header: (context) =>
            kit.header(report.institution, l10n.studentAttendanceReport),
        footer: kit.footer,
        build: (context) => [
          kit.infoTable([
            [l10n.studentName, s.name],
            [l10n.fatherName, s.fatherName],
            [l10n.rollNumber, s.rollNumber],
            [l10n.classLabel, report.className],
            [
              l10n.reportingPeriod,
              l10n.reportPeriodRange(
                dateFormat.format(report.startDate),
                dateFormat.format(report.endDate),
              ),
            ],
          ]),
          pw.SizedBox(height: 4),
          kit.text(
            l10n.reportGeneratedOn(generatedFormat.format(report.generatedAt)),
            style: const pw.TextStyle(fontSize: 8, color: ReportPdfKit.muted),
          ),
          pw.SizedBox(height: 14),
          kit.sectionTitle(l10n.attendanceSummary),
          pw.SizedBox(height: 6),
          _summary(kit, [
            [l10n.workingDays, '${st.totalWorkingDays}'],
            [l10n.present, '${st.presentCount}'],
            [l10n.absent, '${st.absentCount}'],
            [l10n.leave, '${st.leaveCount}'],
            [l10n.notMarked, '${st.notMarkedCount}'],
            [l10n.attendanceRate, kit.percent(st.attendancePercentage)],
            [l10n.recordingCompleteness, kit.percent(st.recordingCompleteness)],
          ]),
          pw.SizedBox(height: 14),
          kit.sectionTitle(l10n.dailyAttendanceRecords),
          pw.SizedBox(height: 6),
          if (report.dailyEntries.isEmpty)
            pw.Padding(
              padding: const pw.EdgeInsets.symmetric(vertical: 12),
              child: kit.text(
                l10n.noAttendanceInPeriod,
                style: const pw.TextStyle(color: ReportPdfKit.muted),
              ),
            )
          else
            _dailyTable(kit, report, l10n, dateFormat, dayFormat),
        ],
      ),
    );

    return doc.save();
  }

  static pw.Widget _summary(ReportPdfKit kit, List<List<String>> items) {
    return pw.Table(
      border: pw.TableBorder.all(color: ReportPdfKit.border, width: 0.6),
      children: [
        pw.TableRow(
          children: [
            for (final i in items)
              kit.cell(i[0],
                  bold: true,
                  fill: ReportPdfKit.headerFill,
                  center: true,
                  fontSize: 8.5),
          ],
        ),
        pw.TableRow(
          children: [
            for (final i in items) kit.cell(i[1], center: true, fontSize: 11),
          ],
        ),
      ],
    );
  }

  static pw.Widget _dailyTable(
    ReportPdfKit kit,
    StudentAttendanceReport report,
    AppLocalizations l10n,
    DateFormat dateFormat,
    DateFormat dayFormat,
  ) {
    final entries = report.dailyEntries;
    return pw.Table(
      border: pw.TableBorder.all(color: ReportPdfKit.border, width: 0.6),
      columnWidths: const {
        0: pw.FixedColumnWidth(32),
        1: pw.FlexColumnWidth(2),
        2: pw.FlexColumnWidth(2),
        3: pw.FlexColumnWidth(2),
      },
      children: [
        pw.TableRow(
          repeat: true,
          children: [
            kit.cell('#',
                bold: true, fill: ReportPdfKit.headerFill, center: true),
            kit.cell(l10n.reportDate,
                bold: true, fill: ReportPdfKit.headerFill),
            kit.cell(l10n.reportDay, bold: true, fill: ReportPdfKit.headerFill),
            kit.cell(l10n.status, bold: true, fill: ReportPdfKit.headerFill),
          ],
        ),
        for (var i = 0; i < entries.length; i++)
          pw.TableRow(
            children: [
              kit.cell('${i + 1}', center: true),
              kit.cell(dateFormat.format(entries[i].date)),
              kit.cell(dayFormat.format(entries[i].date)),
              kit.cell(
                statusLabel(entries[i].status, l10n),
                bold: true,
                color: _statusColor(entries[i].status),
              ),
            ],
          ),
      ],
    );
  }

  static PdfColor _statusColor(AttendanceStatus? status) {
    switch (status) {
      case AttendanceStatus.present:
        return const PdfColor.fromInt(0xFF1B7F4B);
      case AttendanceStatus.absent:
        return const PdfColor.fromInt(0xFFC62828);
      case AttendanceStatus.leave:
        return const PdfColor.fromInt(0xFFB26A00);
      case null:
        return ReportPdfKit.muted;
    }
  }
}
