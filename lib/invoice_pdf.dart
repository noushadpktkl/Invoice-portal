import 'dart:typed_data';
import 'dart:html' as html; // Only for Web download
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import 'invoice_model.dart';



class InvoicePdfGenerator {
  /// Generate the PDF and return Uint8List (bytes)
  static Future<Uint8List> generateOnly(InvoiceModel invoice) async {
    final pdf = pw.Document();

    // Load rupee image
    final rupeeImage = pw.MemoryImage(
      await rootBundle.load('assets/₹.png') // Replace with dummy.png if special char issue
          .then((data) => data.buffer.asUint8List()),
    );

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            // Top: LOGO + Invoice ID
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text("LOGO", style: pw.TextStyle(fontSize: 14)),
                pw.Text("NO. ${invoice.id}", style: pw.TextStyle(fontSize: 14)),
              ],
            ),
            pw.SizedBox(height: 20),

            // Title
            pw.Text('INVOICE',
                style: pw.TextStyle(
                    fontSize: 28, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 20),

            // Date
            pw.Row(
              children: [
                pw.Text("Date: ",
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                pw.Text(DateTime.now().toString().split(' ')[0]),
              ],
            ),
            pw.SizedBox(height: 20),

            // Billed To & From
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text("Billed To:",
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    pw.Text(invoice.name),
                    pw.Text(invoice.address),
                    pw.Text(invoice.phone),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text("From:",
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    pw.Text("Spine Codes"),
                    pw.Text("Malappuram"),
                  ],
                ),
              ],
            ),
            pw.SizedBox(height: 30),

            // Table Header
            pw.Container(
              padding: const pw.EdgeInsets.symmetric(vertical: 8),
              color: PdfColors.grey300,
              child: pw.Row(
                children: [
                  pw.Expanded(flex: 4, child: pw.Text("Description")),
                  pw.Expanded(flex: 2, child: pw.Text("Qty")),
                  pw.Expanded(flex: 2, child: pw.Text("Price")),
                  pw.Expanded(flex: 2, child: pw.Text("Amount")),
                ],
              ),
            ),
            pw.SizedBox(height: 8),

            // Table Row
            pw.Row(
              children: [
                pw.Expanded(flex: 4, child: pw.Text(invoice.plan ?? "-")),
                pw.Expanded(flex: 2, child: pw.Text("1")),
                pw.Expanded(
                  flex: 2,
                  child: pw.Row(
                    children: [
                      pw.Image(rupeeImage, width: 10, height: 10),
                      pw.SizedBox(width: 2),
                      pw.Text("${invoice.amount}"),
                    ],
                  ),
                ),
                pw.Expanded(
                  flex: 2,
                  child: pw.Row(
                    children: [
                      pw.Image(rupeeImage, width: 10, height: 10),
                      pw.SizedBox(width: 2),
                      pw.Text("${invoice.amount}"),
                    ],
                  ),
                ),
              ],
            ),

            pw.Divider(),
            pw.SizedBox(height: 15),

            // GST & Total
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.end,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    // GST
                    pw.Row(
                      mainAxisSize: pw.MainAxisSize.min,
                      children: [
                        pw.Text("GST (18%): "),
                        pw.Image(rupeeImage, width: 10, height: 10),
                        pw.SizedBox(width: 2),
                        pw.Text("${invoice.gst}"),
                      ],
                    ),
                    pw.SizedBox(height: 5),

                    // Total
                    pw.Row(
                      mainAxisSize: pw.MainAxisSize.min,
                      children: [
                        pw.Text("Total: "),
                        pw.Image(rupeeImage, width: 10, height: 10),
                        pw.SizedBox(width: 2),
                        pw.Text("${invoice.totalAmount}",
                            style: pw.TextStyle(
                                fontWeight: pw.FontWeight.bold, fontSize: 14)),
                      ],
                    ),
                  ],
                ),
              ],
            ),
            pw.SizedBox(height: 20),

            // Footer
            pw.Text("Payment Method: Cash",
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 10),
            pw.Text("Note: Thank you for choosing us!"),
          ],
        ),
      ),
    );

    return pdf.save(); // Return bytes only
  }

  /// Generate PDF and save/view it
  static Future<void> generateAndSave(InvoiceModel invoice) async {
    final pdfBytes = await generateOnly(invoice);

    if (kIsWeb) {
      final blob = html.Blob([pdfBytes], 'application/pdf');
      final url = html.Url.createObjectUrlFromBlob(blob);
      final anchor = html.AnchorElement(href: url)
        ..setAttribute('download', 'invoice_${invoice.id}.pdf')
        ..click();
      html.Url.revokeObjectUrl(url);
    } else {
      await Printing.layoutPdf(onLayout: (format) async => pdfBytes);
    }
  }
}

/*
  static Future<void> generateAndSave(InvoiceModel invoice) async {
    final pdfBytes = await generateOnly(invoice);

    if (kIsWeb) {
      final blob = html.Blob([pdfBytes], 'application/pdf');
      final url = html.Url.createObjectUrlFromBlob(blob);
      final anchor = html.AnchorElement(href: url)
        ..setAttribute('download', 'invoice_${invoice.id}.pdf')
        ..click();

      // Wait for download to trigger
      await Future.delayed(const Duration(milliseconds: 300));

      html.Url.revokeObjectUrl(url);
    } else {
      await Printing.layoutPdf(onLayout: (format) async => pdfBytes);
    }
  }
  */


