import 'dart:typed_data';

import 'package:barcode/barcode.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../home/data/models/quote.dart';

class QuotePdfService {
  static const double taxRate = 0.14;

  static const String _contactEmail = 'mohamed.elnaqip2020@gmail.com';
  static const String _phone1 = '01050353394';
  static const String _phone2 = '01115065189';
  static const String _facebookUrl =
      'https://www.facebook.com/profile.php?id=100065203015452';
  static const String _commercialRegNo = 'Commercial Registration No. 108307';
  static const String _taxRegNo = 'Tax Registration No. 709-652-824';

  /// بيانات التواصل بصيغة vCard - لما اليوزر يعمل سكان للباركود،
  /// هيظهرله اقتراح حفظ جهة اتصال جديدة فيها كل البيانات دي على طول.
  static String get _vCardData => '''
BEGIN:VCARD
VERSION:3.0
N:AL-RAHMA CO.
ORG:AL-RAHMA CO.
TEL;TYPE=CELL:$_phone1
TEL;TYPE=CELL:$_phone2
EMAIL:$_contactEmail
URL:$_facebookUrl
END:VCARD''';

  static Future<Uint8List> generate(QuoteModel quote) async {
    final logoBytes = await rootBundle.load('assets/images/appLogo.png');
    final logoImage = pw.MemoryImage(logoBytes.buffer.asUint8List());

    final subtotal = quote.totalPrice;
    final tax = subtotal * taxRate;
    final grandTotal = subtotal + tax;

    final doc = pw.Document();

    doc.addPage(
      pw.MultiPage(
        pageTheme: pw.PageTheme(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(32),
          buildBackground: (context) => pw.FullPage(
            ignoreMargins: true,
            child: pw.Center(
              child: pw.Opacity(
                opacity: 0.06,
                child: pw.Column(
                  mainAxisAlignment: pw.MainAxisAlignment.center,
                  children: [
                    pw.Image(logoImage, width: 200, height: 200),
                    pw.SizedBox(height: 12),
                    pw.Text(
                      'AL-RAHMA CO.',
                      style: pw.TextStyle(fontSize: 42, fontWeight: pw.FontWeight.bold, color: PdfColors.blue800),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        footer: (context) => pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text(
            'Page ${context.pageNumber} / ${context.pagesCount}',
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
          ),
        ),
        build: (context) => [
          _buildHeader(logoImage),
          pw.SizedBox(height: 24),
          _buildClientInfo(quote),
          pw.SizedBox(height: 16),
          pw.Text(
            'Dear Sir, Regarding to your inquiry, we kindly would like to submit you the following offer:',
            style: const pw.TextStyle(fontSize: 11,color: PdfColors.grey900),
          ),
          pw.SizedBox(height: 10),
          _buildItemsTable(quote),
          pw.SizedBox(height: 12),
          pw.Align(alignment: pw.Alignment.centerRight, child: _buildSummary(subtotal, tax, grandTotal)),
          pw.SizedBox(height: 16),
          pw.Text(
            'The company is subject to the advance payment system',
            style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold ,color: PdfColors.grey900 ),
          ),
          pw.SizedBox(height: 12),
          _buildPaymentTable(),
          pw.SizedBox(height: 16),
          _buildThankYouNote(),
          pw.SizedBox(height: 16),
          _buildOfficialFooter(),
        ],
      ),
    );

    return doc.save();
  }

  static pw.Widget _buildHeader(pw.MemoryImage logo) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.end,
      children: [
        pw.Text('AL-RAHMA CO.', style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold,color: PdfColors.blue800)),
        pw.SizedBox(width: 10),
        pw.Image(logo, width: 50, height: 50),
      ],
    );
  }

  static pw.Widget _buildClientInfo(QuoteModel quote) {
    final dateStr =
        '${quote.date.year}-${quote.date.month.toString().padLeft(2, '0')}-${quote.date.day.toString().padLeft(2, '0')}';

    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey400)),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('Client:', style: const pw.TextStyle(color: PdfColors.grey700, fontSize: 10)),
                  pw.Text(quote.clientName, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12)),
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('Date:', style: const pw.TextStyle(color: PdfColors.grey700, fontSize: 10)),
                  pw.Text(dateStr, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12)),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 10),
          pw.Text('Subject:', style: const pw.TextStyle(color: PdfColors.grey700, fontSize: 10)),
          pw.Text(quote.subject, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12)),
        ],
      ),
    );
  }

  static pw.Widget _buildItemsTable(QuoteModel quote) {
    final data = quote.items.asMap().entries.map((entry) {
      final item = entry.value;
      return [
        (entry.key + 1).toString(),
        item.description,
        item.quantity.toString(),
        item.unitPrice.toStringAsFixed(2),
        item.totalPrice.toStringAsFixed(2),
      ];
    }).toList();

    return pw.TableHelper.fromTextArray(
      headers: const ['Sr', 'Description', 'Qty', 'Unit Price', 'Total'],
      data: data,
      headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white, fontSize: 10),
      headerDecoration: const pw.BoxDecoration(color: PdfColors.blueGrey800),
      cellStyle: const pw.TextStyle(fontSize: 10),
      cellAlignments: {
        0: pw.Alignment.center,
        1: pw.Alignment.centerLeft,
        2: pw.Alignment.center,
        3: pw.Alignment.centerRight,
        4: pw.Alignment.centerRight,
      },
      columnWidths: {
        0: const pw.FixedColumnWidth(28),
        1: const pw.FlexColumnWidth(4),
        2: const pw.FixedColumnWidth(35),
        3: const pw.FixedColumnWidth(65),
        4: const pw.FixedColumnWidth(65),
      },
      border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
    );
  }

  static pw.Widget _buildSummary(double subtotal, double tax, double grandTotal) {
    return pw.SizedBox(
      width: 220,
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          _summaryRow('Subtotal', subtotal),
          _summaryRow('Tax (14%)', tax),
          pw.Divider(),
          _summaryRow('Grand Total', grandTotal, isBold: true),
        ],
      ),
    );
  }

  static pw.Widget _summaryRow(String label, double value, {bool isBold = false}) {
    final style = pw.TextStyle(fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal, fontSize: isBold ? 14 : 11);
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 3),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label, style: style),
          pw.Text('\$${value.toStringAsFixed(2)}', style: style),
        ],
      ),
    );
  }

  static pw.Widget _buildPaymentTable() {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
      children: [
        pw.TableRow(children: [
          pw.Padding(
            padding: const pw.EdgeInsets.all(8),
            child: pw.RichText(
              text: pw.TextSpan(children: [
                pw.TextSpan(text: 'Payment : ', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
                const pw.TextSpan(text: '50% Down payment 50% Payment upon delivery', style: pw.TextStyle(fontSize: 10)),
              ]),
            ),
          ),
        ]),
        pw.TableRow(children: [
          pw.Padding(
            padding: const pw.EdgeInsets.all(8),
            child: pw.RichText(
              text: pw.TextSpan(children: [
                pw.TextSpan(text: 'Delivery time : ', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
                const pw.TextSpan(text: '12-14 Weeks', style: pw.TextStyle(fontSize: 10)),
              ]),
            ),
          ),
        ]),
      ],
    );
  }

  static pw.Widget _buildThankYouNote() {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Divider(color: PdfColors.grey400),
        pw.SizedBox(height: 6),
        pw.Text(
          'We hope our offer meets your requirements, Thank and remain with best regards.',
          style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey800),
        ),
      ],
    );
  }

  static pw.Widget _buildOfficialFooter() {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: [
        pw.Row(
          children: [
            pw.Text(_commercialRegNo, style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey900)),
            pw.SizedBox(width: 12),
            pw.Text(_taxRegNo, style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey900)),
          ],
        ),
        pw.SizedBox(height: 12),
        pw.Container(
          padding: const pw.EdgeInsets.all(12),
          decoration: pw.BoxDecoration(
            color: PdfColors.blueGrey50,
            borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
          ),
          child: pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'CONTACT US',
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12, color: PdfColors.blue800),
                    ),
                    pw.SizedBox(height: 6),
                    pw.Text('Email: $_contactEmail', style: const pw.TextStyle(fontSize: 9)),
                    pw.SizedBox(height: 3),
                    pw.Text('Phone: $_phone1 - $_phone2', style: const pw.TextStyle(fontSize: 9)),
                    pw.SizedBox(height: 3),
                  ],
                ),
              ),
              pw.SizedBox(width: 14),
              pw.Column(
                children: [
                  pw.BarcodeWidget(
                    barcode: Barcode.qrCode(),
                    data: _vCardData,
                    width: 55,
                    height: 55,
                  ),
                  pw.SizedBox(height: 4),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}