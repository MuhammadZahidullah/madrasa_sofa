import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';
import 'package:madrasa_soffa/core/theme/app_theme.dart';
import 'package:madrasa_soffa/l10n/app_localizations.dart';

import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../students/domain/entities/student.dart';
import '../../domain/entities/student_attendance_report.dart';
import '../../domain/services/smart_attendance_calculator.dart';
import '../pdf/student_attendance_report_pdf.dart';
import '../providers/student_attendance_report_provider.dart';

/// Attendance-only PDF report for a single student, with preview and native
/// sharing. Reachable from the student directory for Admins and Teachers;
/// data access is enforced by Firestore rules on the class-scoped queries.
class StudentAttendanceReportScreen extends StatefulWidget {
  final Student student;
  final String className;

  const StudentAttendanceReportScreen({
    super.key,
    required this.student,
    required this.className,
  });

  @override
  State<StudentAttendanceReportScreen> createState() =>
      _StudentAttendanceReportScreenState();
}

class _StudentAttendanceReportScreenState
    extends State<StudentAttendanceReportScreen> {
  late DateTimeRange _period;
  Future<Uint8List>? _pdfFuture;
  Uint8List? _pdfBytes;
  StudentAttendanceReport? _pdfForReport;
  String? _pdfForLanguage;
  StudentAttendanceReportFonts? _fonts;
  bool _isSharing = false;
  bool _hasRequested = false;

  @override
  void initState() {
    super.initState();
    final today = SmartAttendanceCalculator.getPakistanTodayDate();
    _period = DateTimeRange(start: DateTime(today.year, today.month, 1), end: today);
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _load() {
    if (!mounted) return;
    setState(() {
      _hasRequested = true;
      _pdfFuture = null;
      _pdfBytes = null;
      _pdfForReport = null;
    });
    context.read<StudentAttendanceReportProvider>().loadReport(
          student: widget.student,
          className: widget.className,
          startDate: _period.start,
          endDate: _period.end,
        );
  }

  Future<void> _pickPeriod() async {
    final today = SmartAttendanceCalculator.getPakistanTodayDate();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: today,
      initialDateRange: _period,
    );
    if (picked == null || !mounted) return;
    _period = DateTimeRange(
      start: DateTime(picked.start.year, picked.start.month, picked.start.day),
      end: DateTime(picked.end.year, picked.end.month, picked.end.day),
    );
    _load();
  }

  /// Builds (once per report + language) the PDF bytes shared by the preview
  /// and the share action.
  Future<Uint8List> _ensurePdf(
    StudentAttendanceReport report,
    AppLocalizations l10n,
    String languageCode,
  ) {
    if (_pdfFuture != null &&
        identical(_pdfForReport, report) &&
        _pdfForLanguage == languageCode) {
      return _pdfFuture!;
    }
    _pdfForReport = report;
    _pdfForLanguage = languageCode;
    _pdfBytes = null;
    _pdfFuture = () async {
      _fonts ??= await StudentAttendanceReportFonts.load();
      final bytes = await StudentAttendanceReportPdf.build(
        report: report,
        l10n: l10n,
        languageCode: languageCode,
        fonts: _fonts!,
      );
      if (mounted && identical(_pdfForReport, report)) {
        setState(() => _pdfBytes = bytes);
      }
      return bytes;
    }();
    return _pdfFuture!;
  }

  Future<void> _share(StudentAttendanceReport report) async {
    final bytes = _pdfBytes;
    if (bytes == null || _isSharing) return;
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _isSharing = true);
    try {
      await Printing.sharePdf(
        bytes: bytes,
        filename: StudentAttendanceReportPdf.fileName(report),
        subject: l10n.studentAttendanceReport,
      );
    } catch (e) {
      debugPrint('[StudentAttendanceReportScreen] share failed: $e');
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.reportShareError),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSharing = false);
    }
  }

  String _errorText(StudentAttendanceReportError error, AppLocalizations l10n) {
    switch (error) {
      case StudentAttendanceReportError.noClass:
        return l10n.studentHasNoClassForReport;
      case StudentAttendanceReportError.institutionUnavailable:
        return l10n.institutionDetailsUnavailable;
      case StudentAttendanceReportError.loadFailed:
        return l10n.attendanceReportLoadError;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final languageCode = Localizations.localeOf(context).languageCode;
    final appUser = context.watch<AuthProvider>().appUser;
    final canAccess = appUser != null && (appUser.isAdmin || appUser.isTeacher);
    final provider = context.watch<StudentAttendanceReportProvider>();
    // The provider is app-wide: only accept a report for this student/period.
    final candidate = provider.report;
    final report = (canAccess &&
            candidate != null &&
            candidate.student.id == widget.student.id &&
            candidate.startDate == _period.start &&
            candidate.endDate == _period.end)
        ? candidate
        : null;
    final dateFormat = DateFormat('d MMM yyyy', languageCode);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.studentAttendanceReport,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          if (canAccess)
            IconButton(
              icon: const Icon(Icons.date_range_outlined),
              tooltip: l10n.changePeriod,
              onPressed: provider.isLoading ? null : _pickPeriod,
            ),
          if (canAccess)
            IconButton(
              icon: _isSharing
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.share_outlined),
              tooltip: l10n.shareReport,
              onPressed: (report != null && _pdfBytes != null && !_isSharing)
                  ? () => _share(report)
                  : null,
            ),
        ],
      ),
      body: SafeArea(
        child: !canAccess
            ? _message(Icons.lock_outline, l10n.accessDenied)
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.student.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${l10n.reportingPeriod}: ${l10n.reportPeriodRange(dateFormat.format(_period.start), dateFormat.format(_period.end))}',
                          style: TextStyle(
                            fontSize: 13,
                            color: Theme.of(context).brightness == Brightness.dark
                                ? Colors.grey[400]
                                : Colors.grey[700],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: _body(provider, report, l10n, languageCode),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _body(
    StudentAttendanceReportProvider provider,
    StudentAttendanceReport? report,
    AppLocalizations l10n,
    String languageCode,
  ) {
    if (provider.isLoading || !_hasRequested || (report == null && provider.error == null)) {
      return const Center(
        child: CircularProgressIndicator(color: AppTheme.primaryColor),
      );
    }
    final error = provider.error;
    if (error != null || report == null) {
      return _message(
        Icons.error_outline,
        _errorText(error ?? StudentAttendanceReportError.loadFailed, l10n),
        onRetry: error == StudentAttendanceReportError.noClass ? null : _load,
        retryLabel: l10n.retry,
        iconColor: Colors.redAccent,
      );
    }
    return PdfPreview(
      key: ValueKey(Object.hash(identityHashCode(report), languageCode)),
      build: (_) => _ensurePdf(report, l10n, languageCode),
      useActions: false,
      allowPrinting: false,
      allowSharing: false,
      canChangePageFormat: false,
      canChangeOrientation: false,
      canDebug: false,
      pdfFileName: StudentAttendanceReportPdf.fileName(report),
      loadingWidget: const Center(
        child: CircularProgressIndicator(color: AppTheme.primaryColor),
      ),
      onError: (context, error) {
        debugPrint('[StudentAttendanceReportScreen] PDF error: $error');
        return _message(
          Icons.picture_as_pdf_outlined,
          l10n.pdfGenerationError,
          iconColor: Colors.redAccent,
        );
      },
    );
  }

  Widget _message(
    IconData icon,
    String text, {
    VoidCallback? onRetry,
    String? retryLabel,
    Color? iconColor,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 54, color: iconColor ?? Colors.grey),
            const SizedBox(height: 16),
            Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
            if (onRetry != null && retryLabel != null) ...[
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: Text(retryLabel),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
