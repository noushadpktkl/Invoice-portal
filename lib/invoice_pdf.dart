import 'dart:typed_data';
import 'dart:html' as html; // Only for Web download
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import 'invoice_model.dart';
import 'numberConversion.dart';





class InvoicePdfGenerator {
  static Future<Uint8List> generateOnly(InvoiceModel invoice) async {
    final pdf = pw.Document();

    // String getFormattedDate() {
    //   if (invoice.addedTime == null) return "";
    //
    //   final DateTime dateTime = invoice.addedTime!.toDate();
    //   final months = [
    //     'January', 'February', 'March', 'April', 'May', 'June',
    //     'July', 'August', 'September', 'October', 'November', 'December'
    //   ];
    //   return "${months[dateTime.month - 1]} ${dateTime.year}";
    // }
    String getFormattedDate() {
      if (invoice.addedTime == null) return "";

      final DateTime dateTime = invoice.addedTime!.toDate();
      final day = dateTime.day.toString().padLeft(2, '0');
      final month = dateTime.month.toString().padLeft(2, '0');
      final year = dateTime.year.toString();

      return "$day/$month/$year";
    }

    // Define colors
    final darkTeal = invoice.appColor != null
        ? PdfColor.fromInt(invoice.appColor!.value)
        : PdfColor.fromHex('#006666');
    final tealColor = PdfColor.fromInt(
      darkTeal.toInt() & 0x00FFFFFF | 0x55000000,
    );

    final gradient = pw.LinearGradient(
      colors: [PdfColors.grey, tealColor],
      begin: pw.Alignment.topLeft,
      end: pw.Alignment.bottomRight,
    );
    final paymentMethords= pw.MemoryImage(
      await rootBundle.load('assets/paymentMethords.jpg').then((data) => data.buffer.asUint8List()),
    );



 final payPollster = pw.MemoryImage(
      await rootBundle.load('assets/Layer_1.png').then((data) => data.buffer.asUint8List()),
    );

final payVoteMithra = pw.MemoryImage(
      await rootBundle.load('assets/pay-vote mithra.png').then((data) => data.buffer.asUint8List()),
    );

final payVotePulse = pw.MemoryImage(
      await rootBundle.load('assets/pay-vote pulse.png').then((data) => data.buffer.asUint8List()),
    );

final payWin = pw.MemoryImage(
      await rootBundle.load('assets/pay-winward.png').then((data) => data.buffer.asUint8List()),
    );


    final selectedPayImage = invoice.app == 'Pollster'
        ? payPollster
        : invoice.app == 'Vote Pulse'
        ? payVotePulse
        : invoice.app == 'Vote Mitra'
        ? payVoteMithra
        : payWin;



 final bgPollster = pw.MemoryImage(
      await rootBundle.load('assets/bg-pollster.jpg').then((data) => data.buffer.asUint8List()),
    );

final bgVoteMithra = pw.MemoryImage(
      await rootBundle.load('assets/bgVoteMithra.jpg').then((data) => data.buffer.asUint8List()),
    );

final bgVotePulse = pw.MemoryImage(
      await rootBundle.load('assets/bg-votePulse.jpg').then((data) => data.buffer.asUint8List()),
    );

final bgWin = pw.MemoryImage(
      await rootBundle.load('assets/BgwinWrd.jpg').then((data) => data.buffer.asUint8List()),
    );


    final bgImage = invoice.app == 'Pollster'
        ? bgPollster
        : invoice.app == 'Vote Pulse'
        ? bgVotePulse
        : invoice.app == 'Vote Mitra'
        ? bgVoteMithra
        : bgWin;


    final amountText = convertNumberToWords(invoice.totalAmount ?? 0.0);




    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(0),
        build: (context) =>pw.Container(
          decoration: pw.BoxDecoration(
            image: pw.DecorationImage(
              image: bgImage,
              fit: pw.BoxFit.fill,
            )
          ),
          child:  pw.Stack(
              children: [
          // 🔹 Background image layer
          pw.Positioned.fill(
          child: pw.Image(bgImage, fit: pw.BoxFit.fill),
        ),
        pw.Padding(
            padding: const pw.EdgeInsets.all(35),
              child:  pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    // Header with date and page number
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Padding(padding: pw.EdgeInsets.only(left: 8),
                        child:  pw.Text(
                          getFormattedDate(),
                          style: pw.TextStyle(
                            fontSize: 10,
                            color: tealColor,
                          ),
                        ),
                        ),

                        pw.Text(
                          "SPINECODES | ${invoice.id}",
                          style: pw.TextStyle(
                            fontSize: 10,
                            color: tealColor,
                          ),
                        ),
                      ],
                    ),
                    pw.SizedBox(height: 30),

                    // Title
                    pw.Center(
                      child: pw.Text(
                        'PROFORMA INVOICE',
                        style: pw.TextStyle(
                          fontSize: 28,
                          fontWeight: pw.FontWeight.bold,
                          color: tealColor,
                        ),
                      ),
                    ),
                    pw.SizedBox(height: 15),

                    // Subtitle
                    pw.Center(
                      child: pw.Text(
                        'The tables below detail the cost associated with plans of this application.',
                        style: const pw.TextStyle(fontSize: 12),
                        textAlign: pw.TextAlign.center,
                      ),
                    ),
                    pw.SizedBox(height: 40),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(
                              "SPINECODES SOLUTIONS LLP",
                              style: pw.TextStyle(
                                fontSize: 11,
                                color: PdfColors.black,
                              ),
                            ),
                            pw.SizedBox(height: 5),
                            pw.Text(
                              "2nd Floor, V.K Trade Centre\n"
                                  "Tirur Road,Down Hill\n"
                                  "Malappuram 676519\n"
                                  "Kerala-India\n"
                                  "GST NO: 32AEEFS4939J1ZS",
                              style: const pw.TextStyle(fontSize: 10),
                            ),
                          ]
                        ),

                        pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,

                            children: [
                            pw.Text(
                              'BILL TO',
                              style: pw.TextStyle(
                                fontSize: 11,
                               // fontWeight: pw.FontWeight.bold,
                                color: PdfColors.black,
                              ),
                            ),
                              pw.SizedBox(height: 5),
                            pw.Text(
                              invoice.name ?? "",
                              style: const pw.TextStyle(fontSize: 10),
                            ),
                              pw.ConstrainedBox(
                                constraints: const pw.BoxConstraints(
                                  minWidth: 100,
                                  maxWidth: 200, // will only expand up to this width if needed
                                ),
                                child: pw.Text(
                                  invoice.address ?? "",
                                  style: const pw.TextStyle(fontSize: 10),
                                  softWrap: true, // allows text wrapping within max width
                                ),
                              ),

                              pw.Text(
                              invoice.phone ?? "",
                              style: const pw.TextStyle(fontSize: 10),
                            ),

                          ]
                        ),

                      ]
                    ),

                    // Plan Title


                    pw.SizedBox(height: 20),


                    // Table Header
                    pw.Container(
                      padding: const pw.EdgeInsets.all(0),
                      decoration: pw.BoxDecoration(
                        border: pw.Border.all(color: PdfColors.black, width: 0.8),
                        color: darkTeal,
                      ),
                      child: pw.Row(
                        children: [
                          pw.Expanded(
                            flex: 1,
                            child: pw.Container(
                              padding: const pw.EdgeInsets.all(5),
                              decoration: pw.BoxDecoration(
                                border: pw.Border(
                                  right: pw.BorderSide(width: 0.8, color: PdfColors.black),
                                ),
                              ),
                              child: pw.Text(
                                "SL NO",
                                style: pw.TextStyle(
                                  color: PdfColors.white,
                                  fontWeight: pw.FontWeight.bold,
                                  fontSize: 10,
                                ),
                                textAlign: pw.TextAlign.center,
                              ),
                            ),
                          ),
                          pw.Expanded(
                            flex: 3,
                            child: pw.Container(
                              padding: const pw.EdgeInsets.all(5),
                              decoration: pw.BoxDecoration(
                                border: pw.Border(
                                  right: pw.BorderSide(width: 0.8, color: PdfColors.black),
                                ),
                              ),
                              child: pw.Text(
                                "DESCRIPTION",
                                style: pw.TextStyle(
                                  color: PdfColors.white,
                                  fontWeight: pw.FontWeight.bold,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ),
                          pw.Expanded(
                            flex: 2,
                            child: pw.Container(
                              padding: const pw.EdgeInsets.all(5),
                              decoration: pw.BoxDecoration(
                                border: pw.Border(
                                  right: pw.BorderSide(width: 0.8, color: PdfColors.black),
                                ),
                              ),
                              child: pw.Text(
                                "MRP",
                                style: pw.TextStyle(
                                  color: PdfColors.white,
                                  fontWeight: pw.FontWeight.bold,
                                  fontSize: 10,
                                ),
                                textAlign: pw.TextAlign.center,
                              ),
                            ),
                          ),
                          pw.Expanded(
                            flex: 2,
                            child: pw.Container(
                              padding: const pw.EdgeInsets.all(5),
                              decoration: pw.BoxDecoration(
                                border: pw.Border(
                                  right: pw.BorderSide(width: 0.8, color: PdfColors.black),
                                ),
                              ),
                              child: pw.Text(
                                "DISCOUNT RATE",
                                style: pw.TextStyle(
                                  color: PdfColors.white,
                                  fontWeight: pw.FontWeight.bold,
                                  fontSize: 10,
                                ),
                                textAlign: pw.TextAlign.center,
                              ),
                            ),
                          ),
                          pw.Expanded(
                            flex: 1,
                            child: pw.Container(
                              padding: const pw.EdgeInsets.all(5),
                              decoration: pw.BoxDecoration(
                                border: pw.Border(
                                  right: pw.BorderSide(width: 0.8, color: PdfColors.black),
                                ),
                              ),
                              child: pw.Text(
                                "QTY",
                                style: pw.TextStyle(
                                  color: PdfColors.white,
                                  fontWeight: pw.FontWeight.bold,
                                  fontSize: 10,
                                ),
                                textAlign: pw.TextAlign.center,
                              ),
                            ),
                          ),
                          pw.Expanded(
                            flex: 2,
                            child: pw.Container(
                              padding: const pw.EdgeInsets.all(5),
                              child: pw.Text(
                                "AMOUNT",
                                style: pw.TextStyle(
                                  color: PdfColors.white,
                                  fontWeight: pw.FontWeight.bold,
                                  fontSize: 10,
                                ),
                                textAlign: pw.TextAlign.right,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),


                    // Table Row
                    pw.Container(
                      decoration: pw.BoxDecoration(
                        border: pw.Border.all(width: 0.8, color: PdfColors.black),
                      ),
                      child: pw.Row(
                        children: [
                          pw.Expanded(
                            flex: 1,
                            child: pw.Container(
                              padding: const pw.EdgeInsets.all(5),
                              decoration: pw.BoxDecoration(
                                border: pw.Border(right: pw.BorderSide(width: 0.8, color: PdfColors.black)),
                              ),
                              child: pw.Text(
                                "1",
                                style: const pw.TextStyle(fontSize: 10),
                                textAlign: pw.TextAlign.center,
                              ),
                            ),
                          ),
                          pw.Expanded(
                            flex: 3,
                            child: pw.Container(
                              padding: const pw.EdgeInsets.all(5),
                              decoration: pw.BoxDecoration(
                                border: pw.Border(right: pw.BorderSide(width: 0.8, color: PdfColors.black)),
                              ),
                              child: pw.Text(
                                invoice.plan ?? "",
                                style: const pw.TextStyle(fontSize: 10),
                              ),
                            ),
                          ),
                          pw.Expanded(
                            flex: 2,
                            child: pw.Container(
                              padding: const pw.EdgeInsets.all(5),
                              decoration: pw.BoxDecoration(
                                border: pw.Border(right: pw.BorderSide(width: 0.8, color: PdfColors.black)),
                              ),
                              child: pw.Text(
                                "${invoice.originalAmount?.toStringAsFixed(2)}",
                                style: const pw.TextStyle(fontSize: 10),
                                textAlign: pw.TextAlign.center,
                              ),
                            ),
                          ),
                          pw.Expanded(
                            flex: 2,
                            child: pw.Container(
                              padding: const pw.EdgeInsets.all(5),
                              decoration: pw.BoxDecoration(
                                border: pw.Border(right: pw.BorderSide(width: 0.8, color: PdfColors.black)),
                              ),
                              child: pw.Text(
                                "${invoice.amount?.toStringAsFixed(2)}",
                                style: const pw.TextStyle(fontSize: 10),
                                textAlign: pw.TextAlign.center,
                              ),
                            ),
                          ),
                          pw.Expanded(
                            flex: 1,
                            child: pw.Container(
                              padding: const pw.EdgeInsets.all(5),
                              decoration: pw.BoxDecoration(
                                border: pw.Border(right: pw.BorderSide(width: 0.8, color: PdfColors.black)),
                              ),
                              child: pw.Text(
                                "${invoice.quantity}",
                                style: const pw.TextStyle(fontSize: 10),
                                textAlign: pw.TextAlign.center,
                              ),
                            ),
                          ),
                          pw.Expanded(
                            flex: 2,
                            child: pw.Container(
                              padding: const pw.EdgeInsets.all(5),
                              child: pw.Text(
                                "${invoice.netAmount?.toStringAsFixed(2)}",
                                style: const pw.TextStyle(fontSize: 10),
                                textAlign: pw.TextAlign.right,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),


                    // Subtotal Row
                   /* pw.Container(
                      padding: const pw.EdgeInsets.symmetric(vertical: 0, horizontal: 12),
                      decoration: pw.BoxDecoration(
                        border: pw.Border.all(width: 0.8, color: PdfColors.black),
                      ),
                      child: pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.end,
                        children: [
                          pw.Expanded(
                              flex: 10,
                              child: pw.Container(
                                padding: const pw.EdgeInsets.symmetric(vertical: 8,horizontal: 10),

                                decoration: pw.BoxDecoration(
                                  border: pw.Border(
                                    right: pw.BorderSide(width: 0.8, color: PdfColors.black),
                                  ),
                                ),
                                child: pw.Text(
                                  "SUB TOTAL",
                                  style: pw.TextStyle(
                                    fontSize: 10,
                                    fontWeight: pw.FontWeight.bold,
                                  ),
                                  textAlign: pw.TextAlign.right,
                                ),
                              )
                          ),
                          pw.Expanded(
                            flex: 2,
                            child: pw.Text(
                              "${invoice.discountAmount?.toStringAsFixed(2)}",
                              style: const pw.TextStyle(fontSize: 10),
                              textAlign: pw.TextAlign.right,
                            ),
                          ),
                        ],
                      ),
                    ),
*/
                    // CGST Row
                    pw.Container(
                      padding: const pw.EdgeInsets.symmetric(vertical: 0, horizontal: 12),
                      decoration: pw.BoxDecoration(
                        border: pw.Border.all(width: 0.8, color: PdfColors.black),
                      ),
                      child: pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.end,
                        children: [
                          pw.Expanded(
                              flex: 10,
                              child: pw.Container(
                                padding: const pw.EdgeInsets.symmetric(vertical: 8,horizontal: 10),

                                decoration: pw.BoxDecoration(
                                  border: pw.Border(
                                    right: pw.BorderSide(width: 0.8, color: PdfColors.black),
                                  ),
                                ),
                                child: pw.Text(
                                  "CGST (9%)",
                                  style: pw.TextStyle(
                                    fontSize: 10,
                                    fontWeight: pw.FontWeight.bold,
                                  ),
                                  textAlign: pw.TextAlign.right,
                                ),
                              )
                          ),
                          pw.Expanded(
                            flex: 2,
                            child: pw.Text(
                              (invoice.gst! / 2).toStringAsFixed(2),
                              style: const pw.TextStyle(fontSize: 10),
                              textAlign: pw.TextAlign.right,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // SGST Row
                    pw.Container(
                      padding: const pw.EdgeInsets.symmetric(vertical: 0, horizontal: 12),
                      decoration: pw.BoxDecoration(
                        border: pw.Border.all(width: 0.8, color: PdfColors.black),
                      ),
                      child: pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.end,
                        children: [
                          pw.Expanded(
                              flex: 10,
                              child:pw.Container(
                                padding: const pw.EdgeInsets.symmetric(vertical: 8,horizontal: 10),

                                decoration: pw.BoxDecoration(
                                  border: pw.Border(
                                    right: pw.BorderSide(width: 0.8, color: PdfColors.black),
                                  ),
                                ),
                                child:  pw.Text(
                                  "SGST (9%)",
                                  style: pw.TextStyle(
                                    fontSize: 10,
                                    fontWeight: pw.FontWeight.bold,
                                  ),
                                  textAlign: pw.TextAlign.right,
                                ),
                              )

                          ),
                          pw.Expanded(
                            flex: 2,
                            child: pw.Text(
                              (invoice.gst! / 2).toStringAsFixed(2),
                              style: const pw.TextStyle(fontSize: 10),
                              textAlign: pw.TextAlign.right,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Total Row
                    pw.Container(
                      padding: const pw.EdgeInsets.all(12),
                      decoration: pw.BoxDecoration(
                        color: darkTeal,

                        border: pw.Border.all(width: 0.8, color: PdfColors.black),
                      ),
                      child: pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text(
                            "NET PAYABLE",
                            style: pw.TextStyle(
                              color: PdfColors.white,
                              fontWeight: pw.FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          pw.Text(
                            "${invoice.totalAmount?.toStringAsFixed(2)}",
                            style: pw.TextStyle(
                              color: PdfColors.white,
                              fontWeight: pw.FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    pw.SizedBox(height: 5),

                    pw.Align(
                      alignment: pw.Alignment.topLeft,
                      child:  pw.Text(
                        amountText,
                        style: pw.TextStyle(
                          color: PdfColors.black,
                          fontStyle: pw.FontStyle.italic, // italic text
                          fontSize: 8,
                        ),
                      ),
                    ),

                    pw.SizedBox(height: 30),

                    // QR Code and Payment Section
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.center,
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [

                        pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.center,
                            children: [
                              // QR Code Section
                              pw.Container(
                                width: 180,
                                height: 200,
                                decoration: pw.BoxDecoration(
                                  gradient: gradient,
                                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(10)),
                                ),
                                child: pw.Padding(
                                  padding: const pw.EdgeInsets.all(1),
                                  child: pw.Container(
                                    decoration: pw.BoxDecoration(
                                      color: PdfColors.white,
                                      borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
                                    ),
                                    padding: const pw.EdgeInsets.all(15),
                                    child: pw.Column(
                                      mainAxisAlignment: pw.MainAxisAlignment.center,
                                      children: [
                                        // 🔹 Dynamic QR Code for this invoice
                                        pw.Container(
                                          width: 120,
                                          height: 120,
                                          child: pw.BarcodeWidget(
                                            barcode: pw.Barcode.qrCode(),
                                            data:
                                            "upi://pay?pa=spinecodes1@fbl&pn=Positron&cu=INR&am=${invoice.totalAmount?.toStringAsFixed(2) ?? '0.00'}&tn=${invoice.phone}",
                                            width: 120,
                                            height: 120,
                                          ),
                                        ),
                                        pw.SizedBox(height: 10),
                                        pw.Text(
                                          "Scan QR",
                                          style: pw.TextStyle(
                                            fontSize: 9,
                                            fontWeight: pw.FontWeight.bold,
                                          ),
                                        ),
                                        /*  pw.Row(
                                  children: [
                                    pw.Text(
                                      "spinecodes1@fbl",
                                      style: pw.TextStyle(
                                        fontSize: 9,
                                        fontWeight: pw.FontWeight.bold,
                                      ),
                                    ),
                                    pw.SizedBox(width: 5),
                                    pw.Container(
                                        padding: const pw.EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: pw.BoxDecoration(
                                          color: darkTeal,
                                          borderRadius: const pw.BorderRadius.all(pw.Radius.circular(3)),
                                        ),
                                        child: pw.Row(
                                            children: [
                                              pw.Text(
                                                "Copy UPI ID",
                                                style: const pw.TextStyle(fontSize: 8,color: PdfColors.white),
                                                textAlign: pw.TextAlign.center,
                                              ),
                                            ]
                                        )
                                    ),

                                  ]
                              ),
*/
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              pw.SizedBox(height: 6),

                              pw.Text(
                                "Scan & Pay using any UPI App",
                                style: pw.TextStyle(
                                  color: PdfColors.blue500,
                                  fontWeight: pw.FontWeight.bold,
                                  fontSize: 11,
                                ),
                              ),
                              pw.SizedBox(height: 6),
                              pw.Image(paymentMethords, width: 165, height: 165),

                            ]
                        ),


                        pw.SizedBox(width: 20),


                        pw.Container(
                          width: 180,
                          height: 200,
                          decoration: pw.BoxDecoration(
                            gradient: gradient, // Outer gradient background
                            borderRadius: const pw.BorderRadius.all(pw.Radius.circular(10)),
                          ),
                          child: pw.Padding(
                            padding: const pw.EdgeInsets.all(1),
                            child: pw.Container(
                              decoration: pw.BoxDecoration(
                                color: PdfColors.white,
                                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
                              ),
                              padding: const pw.EdgeInsets.all(15),
                              child: pw.Column(
                                mainAxisAlignment: pw.MainAxisAlignment.center,
                                children: [
                                  /* pw.Container(
                            width: 60,
                            height: 60,
                            decoration: pw.BoxDecoration(
                              border: pw.Border.all(color: tealColor, width: 2),
                              borderRadius: const pw.BorderRadius.all(pw.Radius.circular(10)),
                            ),
                            child: pw.Center(
                              child: pw.Text(
                                "PAY",
                                style: pw.TextStyle(
                                  fontSize: 16,
                                  fontWeight: pw.FontWeight.bold,
                                  color: tealColor,
                                ),
                              ),
                            ),
                          ),*/

                                  pw.Image(
                                    selectedPayImage,
                                    width: 55,
                                    height: 55,
                                  ),


                                  pw.SizedBox(height: 15),
                                  pw.Text(
                                    "Click & Pay using any UPI",
                                    style: const pw.TextStyle(fontSize: 9,color: PdfColors.grey),
                                    textAlign: pw.TextAlign.center,
                                  ),
                                  pw.SizedBox(height: 15),

                                 /* pw.UrlLink(
                                    destination:
                                    "https://upiredirect-as7oypep4q-uc.a.run.app/pay?amount=${invoice.totalAmount?.toStringAsFixed(2) ?? '0.00'}&phone_number=${invoice.phone}&invoice_number=${invoice.id}",
                                    child: */pw.Container(
                                      padding: const pw.EdgeInsets.symmetric(
                                        horizontal: 30,
                                        vertical: 12,
                                      ),
                                      decoration: pw.BoxDecoration(
                                        color: darkTeal,
                                        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(7)),
                                      ),
                                      child: pw.Text(
                                        "Pay Now",
                                        style: pw.TextStyle(
                                          color: PdfColors.white,
                                          fontWeight: pw.FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                 /* ),*/
                                ],
                              ),
                            ),
                          ),
                        ),

                        // Pay Now Section

                      ],
                    ),


                  ],
                )),

        ]),
        ) ,
      ),
    );

    return pdf.save(); // Return bytes only
  }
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



/*class InvoicePdfGenerator {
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
}*/
