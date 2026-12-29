import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import '../data/models/models.dart';
import '../core/constants/app_constants.dart';

class ExportService {
  final _numberFormat = NumberFormat('#,###', 'en');

  String _fmt(double v) {
    // مقادیر در سیستم به هزار تومان هستند → برای چاپ ×۱۰۰۰
    final tomans = (v * 1000).round();
    return _numberFormat.format(tomans);
  }

  String _fmtRaw(double v) => _numberFormat.format(v.round());

  // ───────────────────────── PDF ─────────────────────────
  Future<Uint8List> generatePdf({
    required MonthModel month,
    required List<UnitChargeModel> charges,
    required List<ExpenseModel> expenses,
    required ComplexModel complex,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        textDirection: pw.TextDirection.rtl,
        build: (context) => [
          // Header
          pw.Center(
            child: pw.Text(
              'هیئت مدیره ${complex.name}',
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.SizedBox(height: 4),
          pw.Center(
            child: pw.Text(
              'صورت حساب شارژ مجتمع - ${month.title}',
              style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.SizedBox(height: 4),
          pw.Center(
            child: pw.Text(
              'شماره کارت ${complex.bankCardNumber ?? AppConstants.bankCardNumber}',
              style: const pw.TextStyle(fontSize: 10),
            ),
          ),
          pw.SizedBox(height: 12),

          // Units table
          pw.Table(
            border: pw.TableBorder.all(width: 0.5),
            columnWidths: {
              0: const pw.FlexColumnWidth(0.7),
              1: const pw.FlexColumnWidth(1.5),
              2: const pw.FlexColumnWidth(1.5),
              3: const pw.FlexColumnWidth(1.2),
              4: const pw.FlexColumnWidth(1.2),
              5: const pw.FlexColumnWidth(1.3),
              6: const pw.FlexColumnWidth(1.4),
            },
            children: [
              // Header row
              pw.TableRow(
                decoration: const pw.BoxDecoration(color: PdfColors.grey300),
                children: [
                  _cell('واحد', bold: true),
                  _cell('مستاجر', bold: true),
                  _cell('مالک', bold: true),
                  _cell('شارژ ثابت', bold: true),
                  _cell('شارژ متغیر', bold: true),
                  _cell('بدهی قبلی', bold: true),
                  _cell('سهم هر واحد', bold: true),
                ],
              ),
              ...charges.map((c) {
                return pw.TableRow(
                  children: [
                    _cell('${c.unitNumber}'),
                    _cell(c.tenantName ?? ''),
                    _cell(c.ownerName ?? ''),
                    _cell(_fmt(c.fixedCharge)),
                    _cell(_fmt(c.variableCharge)),
                    _cell(_fmt(c.previousDebt)),
                    _cell(_fmt(c.totalShare), bold: true),
                  ],
                );
              }),
            ],
          ),

          pw.SizedBox(height: 16),
          pw.Text(
            'کلیه مبالغ به تومان می‌باشد',
            style: const pw.TextStyle(fontSize: 10),
          ),
          pw.SizedBox(height: 8),
          pw.Text(
            'شارژ متغیر شامل قبوض آب و برق و گاز و تعمیر/نگهداری مشاعات می‌باشد',
            style: const pw.TextStyle(fontSize: 9),
          ),

          if (expenses.isNotEmpty) ...[
            pw.SizedBox(height: 16),
            pw.Text('هزینه‌های ماه:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 6),
            ...expenses.map((e) => pw.Padding(
                  padding: const pw.EdgeInsets.only(bottom: 2),
                  child: pw.Text('• ${e.title}: ${_fmtRaw(e.amount * 1000)} تومان'),
                )),
          ],

          pw.SizedBox(height: 20),
          pw.Text(
            'مانده صندوق: ${_fmt(month.currentFundBalance)} تومان',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
        ],
      ),
    );

    return pdf.save();
  }

  pw.Widget _cell(String text, {bool bold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(4),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 9,
          fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
        textAlign: pw.TextAlign.center,
      ),
    );
  }

  Future<void> sharePdf({
    required MonthModel month,
    required List<UnitChargeModel> charges,
    required List<ExpenseModel> expenses,
    required ComplexModel complex,
  }) async {
    final bytes = await generatePdf(
      month: month,
      charges: charges,
      expenses: expenses,
      complex: complex,
    );

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/charge_${month.id}.pdf');
    await file.writeAsBytes(bytes);

    await Share.shareXFiles(
      [XFile(file.path)],
      text: 'صورت حساب شارژ ${month.title} - ${complex.name}',
    );
  }

  Future<void> printPdf({
    required MonthModel month,
    required List<UnitChargeModel> charges,
    required List<ExpenseModel> expenses,
    required ComplexModel complex,
  }) async {
    final bytes = await generatePdf(
      month: month,
      charges: charges,
      expenses: expenses,
      complex: complex,
    );
    await Printing.layoutPdf(onLayout: (_) async => bytes);
  }

  // ───────────────────────── JPG (from widget) ─────────────────────────
  /// Capture a GlobalKey (RepaintBoundary) as PNG/JPG and share
  Future<void> shareAsImage(GlobalKey key, {String fileName = 'charge'}) async {
    try {
      final boundary = key.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;

      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;

      final pngBytes = byteData.buffer.asUint8List();

      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/$fileName.png');
      await file.writeAsBytes(pngBytes);

      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'صورت حساب شارژ',
      );
    } catch (e) {
      debugPrint('Error sharing image: $e');
      rethrow;
    }
  }
}
