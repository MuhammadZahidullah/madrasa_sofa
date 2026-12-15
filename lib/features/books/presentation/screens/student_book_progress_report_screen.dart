import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';
import 'package:madrasa_soffa/core/pdf/report_pdf_kit.dart';
import 'package:madrasa_soffa/core/theme/app_theme.dart';
import 'package:madrasa_soffa/l10n/app_localizations.dart';

import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../students/domain/entities/student.dart';
import '../../domain/entities/student_book_progress_report.dart';
import '../pdf/student_book_progress_report_pdf.dart';
import '../providers/student_book_progress_report_provider.dart';

/// Book/lesson progress PDF for a single student, with preview and native
/// sharing. Progress is a current snapshot, labelled "as of" the report time.
class StudentBookProgressReportScreen extends StatefulWidget {
  final Student student;
  final String className;

  const StudentBookProgressReportScreen({
    super.key,
    required this.student,
    required this.className,
  });

  @override
  State<StudentBookProgressReportScreen> createState() =>
      _StudentBookProgressReportScreenState();
}

class _StudentBookProgressReportScreenState
    extends State<StudentBookProgressReportScreen> {
  Future<Uint8List>? _pdfFuture;
  Uint8List? _pdfBytes;
  StudentBookProgressReport? _pdfForReport;
  String? _pdfForLanguage;
  ReportPdfFonts? _fonts;
  bool _isSharing = false;
  bool _hasRequested = false;

  @override
  void initState() {
    super.initState();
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
    context.read<StudentBookProgressReportProvider>().loadReport(
          student: widget.student,
          className: widget.className,
        );
  }

  Future<Uint8List> _ensurePdf(
    StudentBookProgressReport report,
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
      _fonts ??= await ReportPdfFonts.load();
      final bytes = await StudentBookProgressReportPdf.build(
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

  Future<void> _share(StudentBookProgressReport report) async {
    final bytes = _pdfBytes;
    if (bytes == null || _isSharing) return;
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _isSharing = true);
    try {
      await Printing.sharePdf(
        bytes: bytes,
        filename: StudentBookProgressReportPdf.fileName(report),
        subject: l10n.studentBookProgressReport,
      );
    } catch (e) {
      debugPrint('[StudentBookProgressReportScreen] share failed: $e');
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

  String _errorText(
    StudentBookProgressReportError error,
    AppLocalizations l10n,
  ) {
    switch (error) {
      case StudentBookProgressReportError.noClass:
        return l10n.studentHasNoClassForProgressReport;
      case StudentBookProgressReportError.notAuthorized:
        return l10n.accessDenied;
      case StudentBookProgressReportError.noAssignedBooks:
        return l10n.noAssignedBooksForStudentClass;
      case StudentBookProgressReportError.institutionUnavailable:
        return l10n.institutionDetailsUnavailable;
      case StudentBookProgressReportError.loadFailed:
        return l10n.bookProgressReportLoadError;
    }
  }

  bool _canRetry(StudentBookProgressReportError error) =>
      error == StudentBookProgressReportError.loadFailed ||
      error == StudentBookProgressReportError.institutionUnavailable;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final languageCode = Localizations.localeOf(context).languageCode;
    final appUser = context.watch<AuthProvider>().appUser;
    final canAccess = appUser != null && (appUser.isAdmin || appUser.isTeacher);
    final provider = context.watch<StudentBookProgressReportProvider>();
    // The provider is app-wide: only accept a report for this student.
    final candidate = provider.report;
    final report = (canAccess &&
            _hasRequested &&
            candidate != null &&
            candidate.student.id == widget.student.id)
        ? candidate
        : null;
    final asOfFormat = DateFormat('d MMM yyyy, HH:mm', languageCode);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.studentBookProgressReport,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          if (canAccess)
            IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: l10n.retry,
              onPressed: provider.isLoading ? null : _load,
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
                        if (report != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            '${l10n.reportAsOf}: ${asOfFormat.format(report.asOf)}',
                            style: TextStyle(
                              fontSize: 13,
                              color: Theme.of(context).brightness ==
                                      Brightness.dark
                                  ? Colors.grey[400]
                                  : Colors.grey[700],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Expanded(child: _body(provider, report, l10n, languageCode)),
                ],
              ),
      ),
    );
  }

  Widget _body(
    StudentBookProgressReportProvider provider,
    StudentBookProgressReport? report,
    AppLocalizations l10n,
    String languageCode,
  ) {
    if (provider.isLoading ||
        !_hasRequested ||
        (report == null && provider.error == null)) {
      return const Center(
        child: CircularProgressIndicator(color: AppTheme.primaryColor),
      );
    }
    final error = provider.error;
    if (error != null || report == null) {
      final e = error ?? StudentBookProgressReportError.loadFailed;
      return _message(
        Icons.error_outline,
        _errorText(e, l10n),
        onRetry: _canRetry(e) ? _load : null,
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
      pdfFileName: StudentBookProgressReportPdf.fileName(report),
      loadingWidget: const Center(
        child: CircularProgressIndicator(color: AppTheme.primaryColor),
      ),
      onError: (context, error) {
        debugPrint('[StudentBookProgressReportScreen] PDF error: $error');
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
