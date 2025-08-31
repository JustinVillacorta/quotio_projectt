import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:flutter/services.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../models/quote_model.dart';
import '../models/client_model.dart';
import '../models/template_model.dart';

/// PDF generation service that works on Spark plan (client-side)
class PDFService {
  /// Generate PDF from quote data
  static Future<Uint8List> generateQuotePDF({
    required ClientQuote quote,
    required ClientModel client,
    required TemplateModel template,
    pw.ImageProvider? logoImage,
  }) async {
    final pdf = pw.Document();

    // Load fonts if needed
    final font = await PdfGoogleFonts.nunitoRegular();
    final boldFont = await PdfGoogleFonts.nunitoBold();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            // Header with company info
            _buildHeader(template, boldFont),
            pw.SizedBox(height: 30),
            
            // Quote title and info
            _buildQuoteTitle(quote, boldFont),
            pw.SizedBox(height: 20),
            
            // Client information
            _buildClientInfo(client, font, boldFont),
            pw.SizedBox(height: 30),
            
            // Template items table
            _buildItemsTable(quote, template, font, boldFont),
            pw.SizedBox(height: 20),
            
            // Totals
            _buildTotals(quote, font, boldFont),
            pw.SizedBox(height: 30),
            
            // Footer
            pw.Spacer(),
            _buildFooter(font),
          ];
        },
      ),
    );

    return pdf.save();
  }

  /// Save PDF to Firebase Storage and return download URL
  static Future<String> savePDFToStorage({
    required Uint8List pdfData,
    required String organizationId,
    required String quoteId,
    required String fileName,
  }) async {
    try {
      final storageRef = FirebaseStorage.instance
          .ref()
          .child('organizations')
          .child(organizationId)
          .child('quotes')
          .child(quoteId)
          .child('pdf')
          .child(fileName);

      final uploadTask = storageRef.putData(
        pdfData,
        SettableMetadata(
          contentType: 'application/pdf',
          customMetadata: {
            'generated': DateTime.now().toIso8601String(),
            'quoteId': quoteId,
          },
        ),
      );

      final snapshot = await uploadTask;
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      throw Exception('Failed to save PDF: $e');
    }
  }

  /// Download PDF for local viewing/printing
  static Future<void> downloadPDF({
    required Uint8List pdfData,
    required String fileName,
  }) async {
    await Printing.sharePdf(
      bytes: pdfData,
      filename: fileName,
    );
  }

  /// Print PDF directly
  static Future<void> printPDF({
    required Uint8List pdfData,
    required String jobName,
  }) async {
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdfData,
      name: jobName,
    );
  }

  // Helper methods for building PDF sections
  static pw.Widget _buildHeader(
    TemplateModel template,
    pw.Font boldFont,
  ) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(
          'QUOTE',
          style: pw.TextStyle(font: boldFont, fontSize: 24),
        ),
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.Text(
              template.name,
              style: pw.TextStyle(font: boldFont, fontSize: 18),
            ),
            pw.Text(
              template.description,
              style: pw.TextStyle(fontSize: 12),
            ),
          ],
        ),
      ],
    );
  }

  static pw.Widget _buildQuoteTitle(ClientQuote quote, pw.Font boldFont) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(
          'Quote Details',
          style: pw.TextStyle(font: boldFont, fontSize: 16),
        ),
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.Text(
              'Quote ID: ${quote.id}',
              style: pw.TextStyle(font: boldFont, fontSize: 14),
            ),
            pw.Text(
              'Date: ${quote.createdAt.toString().split(' ')[0]}',
              style: pw.TextStyle(fontSize: 12),
            ),
            pw.Text(
              'Status: ${quote.status.name.toUpperCase()}',
              style: pw.TextStyle(fontSize: 12),
            ),
          ],
        ),
      ],
    );
  }

  static pw.Widget _buildClientInfo(
    ClientModel client,
    pw.Font font,
    pw.Font boldFont,
  ) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'Client Information:',
          style: pw.TextStyle(font: boldFont, fontSize: 14),
        ),
        pw.SizedBox(height: 5),
        pw.Text(client.contactName, 
               style: pw.TextStyle(font: boldFont)),
        if (client.companyName.isNotEmpty)
          pw.Text(client.companyName),
        pw.Text(client.address.street),
        pw.Text(
          '${client.address.city}, ${client.address.state} ${client.address.zipCode}',
        ),
        if (client.address.country.isNotEmpty)
          pw.Text(client.address.country),
        if (client.email.isNotEmpty)
          pw.Text('Email: ${client.email}'),
        if (client.phone.isNotEmpty)
          pw.Text('Phone: ${client.phone}'),
      ],
    );
  }

  static pw.Widget _buildItemsTable(
    ClientQuote quote,
    TemplateModel template,
    pw.Font font,
    pw.Font boldFont,
  ) {
    return pw.Table(
      border: pw.TableBorder.all(),
      columnWidths: {
        0: const pw.FlexColumnWidth(3),
        1: const pw.FlexColumnWidth(1),
        2: const pw.FlexColumnWidth(1),
      },
      children: [
        // Header
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.grey300),
          children: [
            pw.Padding(
              padding: const pw.EdgeInsets.all(8),
              child: pw.Text(
                'Service/Item',
                style: pw.TextStyle(font: boldFont),
              ),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(8),
              child: pw.Text(
                'Tier',
                style: pw.TextStyle(font: boldFont),
              ),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(8),
              child: pw.Text(
                'Price',
                style: pw.TextStyle(font: boldFont),
              ),
            ),
          ],
        ),
        // Template items based on selected tier
        ...template.items.map(
          (item) => pw.TableRow(
            children: [
              pw.Padding(
                padding: const pw.EdgeInsets.all(8),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(item.name, style: pw.TextStyle(font: boldFont)),
                    if (item.description.isNotEmpty)
                      pw.Text(item.description, style: pw.TextStyle(fontSize: 10)),
                  ],
                ),
              ),
              pw.Padding(
                padding: const pw.EdgeInsets.all(8),
                child: pw.Text(quote.selectedTier.name.toUpperCase()),
              ),
              pw.Padding(
                padding: const pw.EdgeInsets.all(8),
                child: pw.Text('\$${_getTierPrice(item, quote.selectedTier).toStringAsFixed(2)}'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  static double _getTierPrice(TemplateItem item, PricingTier tier) {
    switch (tier) {
      case PricingTier.tier1:
        return item.tier1Price;
      case PricingTier.tier2:
        return item.tier2Price;
      case PricingTier.tier3:
        return item.tier3Price;
      case PricingTier.tier4:
        return item.tier4Price;
    }
  }

  static pw.Widget _buildTotals(
    ClientQuote quote,
    pw.Font font,
    pw.Font boldFont,
  ) {
    return pw.Align(
      alignment: pw.Alignment.centerRight,
      child: pw.Container(
        width: 200,
        child: pw.Column(
          children: [
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('Subtotal:'),
                pw.Text('\$${quote.subtotal.toStringAsFixed(2)}'),
              ],
            ),
            if (quote.discount > 0) ...[
              pw.SizedBox(height: 5),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Discount:'),
                  pw.Text('-\$${quote.discount.toStringAsFixed(2)}'),
                ],
              ),
            ],
            if (quote.tax > 0) ...[
              pw.SizedBox(height: 5),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Tax:'),
                  pw.Text('\$${quote.tax.toStringAsFixed(2)}'),
                ],
              ),
            ],
            pw.Divider(),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'Total:',
                  style: pw.TextStyle(font: boldFont, fontSize: 16),
                ),
                pw.Text(
                  '\$${quote.total.toStringAsFixed(2)}',
                  style: pw.TextStyle(font: boldFont, fontSize: 16),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static pw.Widget _buildFooter(pw.Font font) {
    return pw.Center(
      child: pw.Text(
        'Thank you for your business!',
        style: pw.TextStyle(font: font, fontSize: 12),
      ),
    );
  }
}
