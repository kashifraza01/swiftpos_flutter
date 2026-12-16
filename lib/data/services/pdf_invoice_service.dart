import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/pos_invoice.dart';

class PdfInvoiceService {
  static Future<void> previewAndPrintInvoice(PosInvoice invoice) async {
    final doc = pw.Document();
    final fmt = NumberFormat('#,##0');

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a5,
        margin: const pw.EdgeInsets.all(24),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'SWIFTPOS ENTERPRISE',
                        style: pw.TextStyle(
                          fontSize: 17,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.indigo900,
                        ),
                      ),
                      pw.Text(
                        'Terminal: POS-01 • Cashier: ${invoice.cashierName}',
                        style: const pw.TextStyle(
                          fontSize: 8.5,
                          color: PdfColors.grey700,
                        ),
                      ),
                    ],
                  ),
                  pw.Container(
                    padding: const pw.EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: pw.BoxDecoration(
                      color: PdfColors.green50,
                      borderRadius: pw.BorderRadius.circular(4),
                      border: pw.Border.all(color: PdfColors.green700),
                    ),
                    child: pw.Text(
                      'PAID • ${invoice.paymentMethod.toUpperCase()}',
                      style: pw.TextStyle(
                        fontSize: 8.5,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.green800,
                      ),
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 12),
              pw.Divider(color: PdfColors.grey300),
              pw.SizedBox(height: 4),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'Invoice #: ${invoice.invoiceNumber}',
                    style: pw.TextStyle(
                      fontSize: 9.5,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Text(
                    DateFormat('dd MMM yyyy • hh:mm a')
                        .format(invoice.createdAt),
                    style: const pw.TextStyle(
                      fontSize: 8.5,
                      color: PdfColors.grey700,
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 3),
              pw.Text(
                'Customer: ${invoice.customerName}',
                style: const pw.TextStyle(
                  fontSize: 9,
                  color: PdfColors.grey800,
                ),
              ),
              pw.SizedBox(height: 12),
              pw.TableHelper.fromTextArray(
                headerStyle: pw.TextStyle(
                  fontSize: 8.5,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.white,
                ),
                headerDecoration: const pw.BoxDecoration(
                  color: PdfColors.blueGrey900,
                ),
                cellStyle: const pw.TextStyle(fontSize: 8.5),
                cellPadding: const pw.EdgeInsets.all(5),
                headers: ['Item / SKU', 'Qty', 'Price', 'Total'],
                data: invoice.items.map((item) {
                  return [
                    '${item.name} (${item.sku})',
                    '${item.quantity}',
                    'Rs. ${fmt.format(item.unitPrice)}',
                    'Rs. ${fmt.format(item.lineTotal)}',
                  ];
                }).toList(),
              ),
              pw.SizedBox(height: 12),
              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.SizedBox(
                  width: 190,
                  child: pw.Column(
                    children: [
                      _summaryLine(
                        'Subtotal',
                        'Rs. ${fmt.format(invoice.subtotal)}',
                      ),
                      if (invoice.discountAmount > 0)
                        _summaryLine(
                          'Discount (${invoice.discountPercent.toInt()}%)',
                          '- Rs. ${fmt.format(invoice.discountAmount)}',
                        ),
                      _summaryLine(
                        'GST (${invoice.taxPercent.toInt()}%)',
                        '+ Rs. ${fmt.format(invoice.taxAmount)}',
                      ),
                      pw.Divider(color: PdfColors.grey400),
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text(
                            'GRAND TOTAL',
                            style: pw.TextStyle(
                              fontSize: 10.5,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                          pw.Text(
                            'Rs. ${fmt.format(invoice.grandTotal)}',
                            style: pw.TextStyle(
                              fontSize: 11.5,
                              fontWeight: pw.FontWeight.bold,
                              color: PdfColors.indigo900,
                            ),
                          ),
                        ],
                      ),
                      if (invoice.paymentMethod == 'Cash' &&
                          invoice.cashReceived > 0) ...[
                        pw.SizedBox(height: 4),
                        _summaryLine(
                          'Cash Tendered',
                          'Rs. ${fmt.format(invoice.cashReceived)}',
                        ),
                        _summaryLine(
                          'Change Returned',
                          'Rs. ${fmt.format(invoice.changeDue)}',
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              pw.Spacer(),
              pw.Center(
                child: pw.Text(
                  'Computer-generated GST Invoice • Thank you for your business!',
                  style: const pw.TextStyle(
                    fontSize: 8.5,
                    color: PdfColors.grey600,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => doc.save(),
      name: '${invoice.invoiceNumber}.pdf',
    );
  }

  static pw.Widget _summaryLine(String label, String val) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 1.5),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            label,
            style: const pw.TextStyle(fontSize: 8.5, color: PdfColors.grey700),
          ),
          pw.Text(val, style: const pw.TextStyle(fontSize: 8.5)),
        ],
      ),
    );
  }
}
