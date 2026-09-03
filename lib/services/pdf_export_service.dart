import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:salon_app/model/all_invoice_model.dart';
import 'package:share_plus/share_plus.dart';

class PdfExportService {
  static Future<void> generateAndDownloadPdf(List<InvoiceModel> invoices) async {
    final pdf = pw.Document();

    final double totalRev = invoices.fold(0.0, (sum, i) => sum + i.total);
    final double totalPaid = invoices.fold(0.0, (sum, i) => sum + i.amountPaid);
    final double totalDue = invoices.fold(0.0, (sum, i) => sum + i.amountDue);

    final String generatedDate =
        '${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}';

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            // Header
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'BEAUTYLEAP SALON',
                      style: pw.TextStyle(
                        fontSize: 20,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.purple800,
                      ),
                    ),
                    pw.Text(
                      'Official Revenue & Invoice Document',
                      style: const pw.TextStyle(
                        fontSize: 11,
                        color: PdfColors.grey700,
                      ),
                    ),
                  ],
                ),
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: pw.BoxDecoration(
                    color: PdfColors.grey200,
                    borderRadius: pw.BorderRadius.circular(6),
                  ),
                  child: pw.Text(
                    'Date: $generatedDate',
                    style: pw.TextStyle(
                      fontSize: 10,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.grey800,
                    ),
                  ),
                ),
              ],
            ),

            pw.SizedBox(height: 16),
            pw.Divider(thickness: 1, color: PdfColors.purple300),
            pw.SizedBox(height: 12),

            // Summary Table Box
            pw.Container(
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                color: PdfColors.purple50,
                borderRadius: pw.BorderRadius.circular(8),
                border: pw.Border.all(color: PdfColors.purple200),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
                children: [
                  _pdfSummaryTile('Invoices', '${invoices.length}'),
                  _pdfSummaryTile('Total Revenue', 'INR ${totalRev.toStringAsFixed(0)}'),
                  _pdfSummaryTile('Total Paid', 'INR ${totalPaid.toStringAsFixed(0)}'),
                  _pdfSummaryTile('Total Due', 'INR ${totalDue.toStringAsFixed(0)}'),
                ],
              ),
            ),

            pw.SizedBox(height: 20),

            // Invoices Table
            pw.Text(
              'INVOICE RECORDS',
              style: pw.TextStyle(
                fontSize: 12,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.grey800,
              ),
            ),
            pw.SizedBox(height: 8),

            pw.TableHelper.fromTextArray(
              headers: ['Invoice #', 'Client Name', 'Date', 'Status', 'Amount'],
              headerStyle: pw.TextStyle(
                fontSize: 10,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white,
              ),
              headerDecoration: const pw.BoxDecoration(
                color: PdfColors.purple700,
              ),
              cellStyle: const pw.TextStyle(fontSize: 9),
              cellAlignment: pw.Alignment.centerLeft,
              data: invoices.map((inv) {
                return [
                  '#${inv.invoiceNumber}',
                  inv.client.name.isNotEmpty ? inv.client.name : 'Client',
                  inv.displayDate,
                  inv.displayStatus,
                  'INR ${inv.total.toStringAsFixed(0)}',
                ];
              }).toList(),
            ),

            pw.SizedBox(height: 30),
            pw.Divider(thickness: 0.5, color: PdfColors.grey400),
            pw.SizedBox(height: 8),

            // Footer
            pw.Center(
              child: pw.Text(
                'Thank you for using BeautyLeap Salon App! • Computer Generated PDF Report',
                style: const pw.TextStyle(
                  fontSize: 9,
                  color: PdfColors.grey600,
                ),
              ),
            ),
          ];
        },
      ),
    );

    try {
      final bytes = await pdf.save();

      // Save PDF file locally in storage
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/BeautyLeap_Revenue_Report_${DateTime.now().millisecondsSinceEpoch}.pdf');
      await file.writeAsBytes(bytes);

      // Trigger native share/download modal
      await Printing.sharePdf(
        bytes: bytes,
        filename: 'BeautyLeap_Revenue_Report.pdf',
      );
    } catch (e) {
      // Fallback share if Printing.sharePdf is intercepted
      final bytes = await pdf.save();
      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/BeautyLeap_Revenue_Report.pdf');
      await file.writeAsBytes(bytes);
      await Share.shareXFiles([XFile(file.path)], text: 'BeautyLeap Revenue Report PDF');
    }
  }

  static pw.Widget _pdfSummaryTile(String title, String val) {
    return pw.Column(
      children: [
        pw.Text(title, style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
        pw.SizedBox(height: 3),
        pw.Text(val, style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: PdfColors.purple900)),
      ],
    );
  }
}
