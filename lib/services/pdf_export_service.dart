import 'dart:io';
import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pharmacy_stock_alert/models/medicine.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';

/// PDF export service with branding support.
class PdfExportService {
  PdfExportService._();
  static final instance = PdfExportService._();

  /// Generates a stock report PDF and returns the saved file.
  /// [medicines] - list of medicines to include
  /// [pharmacyName],[pharmacyAddress],[pharmacyPhone] - branding details
  /// [logoBytes] - optional PNG/JPEG bytes for logo
  Future<File> generateStockReport(
      List<Medicine> medicines,
      String pharmacyName,
      String pharmacyAddress,
      String pharmacyPhone,
      Uint8List? logoBytes) async {
    final pdf = pw.Document();
    final now = DateTime.now();
    final dateText = DateFormat('dd MMM yyyy').format(now);
    final timestamp = DateFormat('yyyy-MM-dd_HH-mm').format(now);

    // counts
    final total = medicines.length;
    final lowStock =
        medicines.where((m) => m.currentStock <= m.reorderThreshold).length;
    final expiringSoon = medicines.where((m) => m.isExpiringSoon).length;
    final expired = medicines.where((m) => m.isExpired).length;

    // header builder
    pw.Widget buildHeader() {
      final logoWidget = (logoBytes != null)
          ? pw.Image(pw.MemoryImage(logoBytes),
              width: 60, height: 60, fit: pw.BoxFit.contain)
          : null;

      return pw.Column(children: [
        pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
          if (logoWidget != null) logoWidget,
          pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.end, children: [
            pw.Text(pharmacyName,
                style:
                    pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 4),
            pw.Text(pharmacyAddress, style: const pw.TextStyle(fontSize: 10)),
          ]),
        ]),
        pw.SizedBox(height: 8),
        pw.Divider(color: PdfColors.blue300),
        pw.SizedBox(height: 8),
        pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
          pw.Text('PharmaStock Report',
              style:
                  pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
          pw.Text(dateText, style: const pw.TextStyle(fontSize: 10)),
        ]),
        pw.SizedBox(height: 8),
        pw.Container(
          padding: const pw.EdgeInsets.all(8),
          decoration:
              pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey300)),
          child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
              children: [
                pw.Column(children: [pw.Text('Total'), pw.Text('$total')]),
                pw.Column(
                    children: [pw.Text('Low stock'), pw.Text('$lowStock')]),
                pw.Column(children: [
                  pw.Text('Expiring soon'),
                  pw.Text('$expiringSoon')
                ]),
                pw.Column(children: [pw.Text('Expired'), pw.Text('$expired')]),
              ]),
        ),
        pw.SizedBox(height: 12),
      ]);
    }

    // table rows
    List<List<String>> tableData = [];
    for (var i = 0; i < medicines.length; i++) {
      final m = medicines[i];
      final expiry = m.expiryDate.toLocal();
      final expiryText = DateFormat('dd MMM yyyy').format(expiry);
      final status = m.isExpired
          ? 'Expired'
          : m.isExpiringSoon
              ? 'Expiring Soon'
              : m.currentStock <= m.reorderThreshold
                  ? 'Low Stock'
                  : 'OK';
      tableData.add([
        '${i + 1}',
        m.name,
        m.sku,
        '${m.currentStock}',
        '${m.reorderThreshold}',
        expiryText,
        status,
      ]);
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) {
          return [
            buildHeader(),
            if (medicines.isEmpty)
              pw.Padding(
                padding: const pw.EdgeInsets.symmetric(vertical: 48),
                child: pw.Center(
                    child: pw.Text('No medicines found',
                        style: const pw.TextStyle(fontSize: 14))),
              )
            else
              pw.Table(
                border:
                    pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
                defaultVerticalAlignment: pw.TableCellVerticalAlignment.middle,
                columnWidths: {
                  0: const pw.FixedColumnWidth(24),
                  1: const pw.FlexColumnWidth(2),
                  2: const pw.FlexColumnWidth(1.2),
                  3: const pw.FixedColumnWidth(52),
                  4: const pw.FixedColumnWidth(52),
                  5: const pw.FixedColumnWidth(76),
                  6: const pw.FixedColumnWidth(80),
                },
                children: [
                  pw.TableRow(
                    decoration:
                        const pw.BoxDecoration(color: PdfColors.grey300),
                    children: [
                      _buildHeaderCell('No'),
                      _buildHeaderCell('Medicine Name'),
                      _buildHeaderCell('SKU'),
                      _buildHeaderCell('Current Stock'),
                      _buildHeaderCell('Threshold'),
                      _buildHeaderCell('Expiry Date'),
                      _buildHeaderCell('Status'),
                    ],
                  ),
                  ...List.generate(medicines.length, (index) {
                    final m = medicines[index];
                    final expiryText = DateFormat('dd MMM yyyy')
                        .format(m.expiryDate.toLocal());
                    final status = m.isExpired
                        ? 'Expired'
                        : m.isExpiringSoon
                            ? 'Expiring Soon'
                            : m.currentStock <= m.reorderThreshold
                                ? 'Low Stock'
                                : 'OK';
                    final statusColor = m.isExpired
                        ? PdfColors.red
                        : m.isExpiringSoon
                            ? PdfColors.orange
                            : m.currentStock <= m.reorderThreshold
                                ? PdfColors.orange
                                : PdfColors.green;
                    final rowColor =
                        index.isOdd ? PdfColors.grey100 : PdfColors.white;
                    return pw.TableRow(
                      decoration: pw.BoxDecoration(color: rowColor),
                      children: [
                        _buildBodyCell('${index + 1}'),
                        _buildBodyCell(m.name),
                        _buildBodyCell(m.sku),
                        _buildBodyCell('${m.currentStock}'),
                        _buildBodyCell('${m.reorderThreshold}'),
                        _buildBodyCell(expiryText),
                        pw.Container(
                          padding: const pw.EdgeInsets.all(4),
                          child: pw.Text(status,
                              style: pw.TextStyle(
                                  color: statusColor,
                                  fontWeight: pw.FontWeight.bold)),
                        ),
                      ],
                    );
                  }),
                ],
              ),
            pw.SizedBox(height: 12),
            pw.Divider(),
            pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Generated by PharmaStock Alerts',
                      style: const pw.TextStyle(fontSize: 10)),
                  pw.Text(
                      'Phone: $pharmacyPhone  •  Generated on ${DateFormat('dd MMM yyyy HH:mm').format(now)}',
                      style: const pw.TextStyle(fontSize: 10)),
                ]),
          ];
        },
      ),
    );

    final bytes = await pdf.save();

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/pharma_stock_report_$timestamp.pdf');
    await file.writeAsBytes(bytes);
    return file;
  }

  pw.Widget _buildHeaderCell(String text) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(6),
      child: pw.Text(text,
          style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
    );
  }

  pw.Widget _buildBodyCell(String text) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(6),
      child: pw.Text(text, style: const pw.TextStyle(fontSize: 9)),
    );
  }
}
