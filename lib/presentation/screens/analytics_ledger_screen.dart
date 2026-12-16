import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/pos_theme.dart';
import '../../data/services/pdf_invoice_service.dart';
import '../../logic/cubits/pos_cubit.dart';
import '../../logic/cubits/pos_state.dart';
import '../widgets/sales_chart_painter.dart';

class AnalyticsLedgerScreen extends StatelessWidget {
  const AnalyticsLedgerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat('#,##0');

    return BlocBuilder<PosCubit, PosState>(
      builder: (context, state) {
        final avgOrder = state.invoices.isEmpty
            ? 0.0
            : state.totalRevenue / state.invoices.length;

        // Build 7-day sales trend combining baseline + live recorded sales
        final chartBars = [
          14500.0,
          19200.0,
          16800.0,
          24100.0,
          21500.0,
          28900.0,
          18000.0 + state.totalRevenue,
        ];
        final dayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Today'];

        return Scaffold(
          appBar: AppBar(title: const Text('Sales Analytics & Invoices')),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 820),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // KPI Metrics Row
                    Row(
                      children: [
                        _kpiCard(
                          'Live Session Sales',
                          'Rs. ${fmt.format(state.totalRevenue)}',
                          Icons.payments_outlined,
                          PosTheme.emerald,
                        ),
                        const SizedBox(width: 12),
                        _kpiCard(
                          'Invoices Issued',
                          '${state.invoices.length}',
                          Icons.receipt_long_outlined,
                          PosTheme.indigo,
                        ),
                        const SizedBox(width: 12),
                        _kpiCard(
                          'Avg Ticket Size',
                          'Rs. ${fmt.format(avgOrder)}',
                          Icons.trending_up_rounded,
                          PosTheme.amber,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // CustomPainter Revenue Chart Card
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              '7-Day Store Revenue Trend',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Updates dynamically as new POS invoices close',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            const SizedBox(height: 14),
                            WeeklySalesBarChart(
                              dailyTotals: chartBars,
                              labels: dayLabels,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    const Text(
                      'Issued Tax Invoices (Tap to Export PDF)',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (state.invoices.isEmpty)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(28),
                          child: Column(
                            children: [
                              Icon(
                                Icons.receipt_outlined,
                                size: 40,
                                color: Colors.grey.shade400,
                              ),
                              const SizedBox(height: 8),
                              const Text('No invoices recorded yet.'),
                              Text(
                                'Complete a checkout in the Register tab to generate a PDF receipt.',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      ...state.invoices.map((inv) {
                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: PosTheme.indigo.withValues(
                                alpha: 0.12,
                              ),
                              child: const Icon(
                                Icons.picture_as_pdf_rounded,
                                color: PosTheme.indigo,
                                size: 20,
                              ),
                            ),
                            title: Text(
                              '${inv.invoiceNumber} • Rs. ${fmt.format(inv.grandTotal)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              '${inv.items.length} items • ${inv.paymentMethod} • ${DateFormat('MMM d, hh:mm a').format(inv.createdAt)}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            trailing: FilledButton.tonal(
                              onPressed: () =>
                                  PdfInvoiceService.previewAndPrintInvoice(inv),
                              child: const Text('PDF'),
                            ),
                          ),
                        );
                      }),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _kpiCard(String label, String val, IconData icon, Color color) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(height: 8),
              Text(
                val,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
