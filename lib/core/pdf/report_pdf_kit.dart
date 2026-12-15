import 'package:flutter/services.dart' show rootBundle;
import 'package:madrasa_soffa/l10n/app_localizations.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../features/institutions/domain/entities/institution.dart';

/// Arabic-script font used for Urdu and Arabic text in PDF reports.
/// Noto Naskh Arabic (SIL OFL 1.1, see assets/fonts/OFL.txt) contains the
/// Arabic Presentation Forms the `pdf` package's shaper emits, including the
/// Urdu-specific letters.
class ReportPdfFonts {
  final pw.Font arabicRegular;
  final pw.Font arabicBold;

  const ReportPdfFonts({
    required this.arabicRegular,
    required this.arabicBold,
  });

  static const regularAsset = 'assets/fonts/NotoNaskhArabic-Regular.ttf';
  static const boldAsset = 'assets/fonts/NotoNaskhArabic-Bold.ttf';

  static Future<ReportPdfFonts> load() async {
    final regular = await rootBundle.load(regularAsset);
    final bold = await rootBundle.load(boldAsset);
    return ReportPdfFonts(
      arabicRegular: pw.Font.ttf(regular),
      arabicBold: pw.Font.ttf(bold),
    );
  }
}

/// Shared layout helpers for the app's localized PDF reports (English, Urdu,
/// Arabic): theme with per-glyph font fallback, bidi-aware text, institution
/// header, tables and footer.
class ReportPdfKit {
  static const primary = PdfColor.fromInt(0xFF005C40);
  static const border = PdfColor.fromInt(0xFFD0D7DE);
  static const muted = PdfColor.fromInt(0xFF5B6770);
  static const headerFill = PdfColor.fromInt(0xFFE8F3EF);

  static final _arabicScript = RegExp(
    '[؀-ۿݐ-ݿࢠ-ࣿﭐ-﷿ﹰ-﻿]',
  );

  static bool isRtl(String languageCode) =>
      languageCode == 'ur' || languageCode == 'ar';

  final AppLocalizations l10n;
  final String languageCode;
  final ReportPdfFonts fonts;
  final bool rtl;

  ReportPdfKit({
    required this.l10n,
    required this.languageCode,
    required this.fonts,
  }) : rtl = isRtl(languageCode);

  /// A4 page theme. Latin-script text uses the PDF standard Helvetica; any
  /// glyph a primary font lacks (Arabic script in English mode, Latin letters
  /// or % in RTL mode) falls back to the other font, per glyph.
  pw.PageTheme pageTheme() {
    final helvetica = pw.Font.helvetica();
    final helveticaBold = pw.Font.helveticaBold();
    final theme = rtl
        ? pw.ThemeData.withFont(
            base: fonts.arabicRegular,
            bold: fonts.arabicBold,
            fontFallback: [helvetica, helveticaBold],
          )
        : pw.ThemeData.withFont(
            base: helvetica,
            bold: helveticaBold,
            fontFallback: [fonts.arabicRegular, fonts.arabicBold],
          );
    return pw.PageTheme(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      theme: theme,
      textDirection: rtl ? pw.TextDirection.rtl : pw.TextDirection.ltr,
    );
  }

  /// Text whose own direction follows its content: anything containing
  /// Arabic script is laid out RTL (so it is shaped and reordered even inside
  /// the English PDF); other text is LTR. Alignment follows the document
  /// language unless [align] is given.
  pw.Widget text(String value, {pw.TextStyle? style, pw.TextAlign? align}) {
    final textRtl = _arabicScript.hasMatch(value);
    return pw.Text(
      value,
      style: style,
      textDirection: textRtl ? pw.TextDirection.rtl : pw.TextDirection.ltr,
      textAlign: align ?? (rtl ? pw.TextAlign.right : pw.TextAlign.left),
    );
  }

  pw.Widget header(Institution inst, String title) {
    final contact = <String>[
      if (inst.code.trim().isNotEmpty) '${l10n.institutionCode}: ${inst.code}',
      if ((inst.phone ?? '').trim().isNotEmpty) '${l10n.phone}: ${inst.phone}',
      if ((inst.contactEmail ?? '').trim().isNotEmpty)
        '${l10n.email}: ${inst.contactEmail}',
    ];
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 12),
      padding: const pw.EdgeInsets.only(bottom: 8),
      decoration: const pw.BoxDecoration(
        border: pw.Border(bottom: pw.BorderSide(color: primary, width: 1.5)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          text(
            inst.name,
            align: pw.TextAlign.center,
            style: pw.TextStyle(
              fontSize: 18,
              fontWeight: pw.FontWeight.bold,
              color: primary,
            ),
          ),
          // One line per contact item keeps mixed-script lines simple.
          for (final line in contact)
            pw.Padding(
              padding: const pw.EdgeInsets.only(top: 2),
              child: text(
                line,
                align: pw.TextAlign.center,
                style: const pw.TextStyle(fontSize: 9, color: muted),
              ),
            ),
          pw.SizedBox(height: 6),
          text(
            title,
            align: pw.TextAlign.center,
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
          ),
        ],
      ),
    );
  }

  pw.Widget footer(pw.Context context) => pw.Container(
        alignment: pw.Alignment.center,
        margin: const pw.EdgeInsets.only(top: 8),
        child: text(
          l10n.reportPageOf(context.pageNumber, context.pagesCount),
          style: const pw.TextStyle(fontSize: 9, color: muted),
          align: pw.TextAlign.center,
        ),
      );

  pw.Widget sectionTitle(String value) => text(
        value,
        style: pw.TextStyle(
          fontSize: 12,
          fontWeight: pw.FontWeight.bold,
          color: primary,
        ),
      );

  /// Two-column label/value table (labels shaded).
  pw.Widget infoTable(List<List<String>> rows) => pw.Table(
        border: pw.TableBorder.all(color: border, width: 0.6),
        columnWidths: const {
          0: pw.FlexColumnWidth(1),
          1: pw.FlexColumnWidth(2.4),
        },
        children: [
          for (final row in rows)
            pw.TableRow(
              children: [
                cell(row[0], bold: true, fill: headerFill),
                cell(row[1]),
              ],
            ),
        ],
      );

  String percent(double? value) =>
      value == null ? l10n.notApplicable : '${value.toStringAsFixed(1)}%';

  pw.Widget cell(
    String value, {
    bool bold = false,
    PdfColor? fill,
    PdfColor? color,
    bool center = false,
    double fontSize = 10,
  }) {
    return pw.Container(
      color: fill,
      padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      alignment: center ? pw.Alignment.center : null,
      child: text(
        value,
        align: center ? pw.TextAlign.center : null,
        style: pw.TextStyle(
          fontSize: fontSize,
          fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
          color: color,
        ),
      ),
    );
  }
}
