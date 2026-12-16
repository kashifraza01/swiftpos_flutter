import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/pos_theme.dart';
import '../../data/models/pos_invoice.dart';
import '../../data/services/pdf_invoice_service.dart';
import '../../logic/cubits/pos_cubit.dart';
import '../../logic/cubits/pos_state.dart';
import '../widgets/barcode_scanner_sheet.dart';
import '../widgets/product_thumbnail.dart';

class PosRegisterScreen extends StatefulWidget {
  const PosRegisterScreen({super.key});

  @override
  State<PosRegisterScreen> createState() => _PosRegisterScreenState();
}

class _PosRegisterScreenState extends State<PosRegisterScreen> {
  String _search = '';
  String _selectedCategory = 'All';

  void _openScanner(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => BlocProvider.value(
        value: context.read<PosCubit>(),
        child: const BarcodeScannerSheet(),
      ),
    );
  }

  void _openMobileCartDrawer(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: PosTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => BlocProvider.value(
        value: context.read<PosCubit>(),
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.86,
          child: _CartPanel(onInvoiceReady: _showReceiptDialog),
        ),
      ),
    );
  }

  void _showReceiptDialog(PosInvoice invoice) {
    final fmt = NumberFormat('#,##0');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.check_circle, color: PosTheme.emerald),
            const SizedBox(width: 8),
            Text(
              invoice.invoiceNumber,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Customer: ${invoice.customerName} • Cashier: ${invoice.cashierName}',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
            const Divider(height: 18),
            ...invoice.items.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '${item.quantity}x ${item.name}',
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                    Text(
                      'Rs. ${fmt.format(item.lineTotal)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Grand Total',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                Text(
                  'Rs. ${fmt.format(invoice.grandTotal)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                    color: PosTheme.indigo,
                  ),
                ),
              ],
            ),
            if (invoice.paymentMethod == 'Cash' && invoice.changeDue > 0) ...[
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Change Return:',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                  ),
                  Text(
                    'Rs. ${fmt.format(invoice.changeDue)}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: PosTheme.emerald,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
          FilledButton.icon(
            onPressed: () => PdfInvoiceService.previewAndPrintInvoice(invoice),
            icon: const Icon(Icons.picture_as_pdf_rounded, size: 18),
            label: const Text('Download / Print PDF'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categories = [
      'All',
      'Electronics',
      'Accessories',
      'Smart Home',
      'Beverages',
    ];
    final fmt = NumberFormat('#,##0');

    return BlocBuilder<PosCubit, PosState>(
      builder: (context, state) {
        final filtered = state.catalog.where((p) {
          final matchesCat =
              _selectedCategory == 'All' || p.category == _selectedCategory;
          final matchesQuery =
              p.name.toLowerCase().contains(_search.toLowerCase()) ||
              p.sku.toLowerCase().contains(_search.toLowerCase()) ||
              p.barcode.contains(_search);
          return matchesCat && matchesQuery;
        }).toList();

        return LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 900;

            return Scaffold(
              appBar: AppBar(
                title: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('SwiftPOS Register'),
                    Text(
                      '${state.staffName} (${state.staffRole})',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
                actions: [
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: FilledButton.tonalIcon(
                      onPressed: () => _openScanner(context),
                      icon: const Icon(Icons.qr_code_scanner_rounded, size: 18),
                      label: const Text('Scan'),
                    ),
                  ),
                ],
              ),
              body: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Column(
                      children: [
                        if (state.statusBanner != null)
                          Container(
                            width: double.infinity,
                            margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 9,
                            ),
                            decoration: BoxDecoration(
                              color:
                                  (state.isErrorBanner
                                          ? PosTheme.crimson
                                          : PosTheme.emerald)
                                      .withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              state.statusBanner!,
                              style: TextStyle(
                                color: state.isErrorBanner
                                    ? PosTheme.crimson
                                    : PosTheme.emerald,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                          child: TextField(
                            onChanged: (v) => setState(() => _search = v),
                            decoration: InputDecoration(
                              hintText:
                                  'Search 16 SKUs by name, code, barcode...',
                              prefixIcon: const Icon(Icons.search),
                              filled: true,
                              fillColor: PosTheme.surface,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(
                                  color: PosTheme.border,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(
                                  color: PosTheme.border,
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 40,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: categories.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 8),
                            itemBuilder: (_, idx) {
                              final cat = categories[idx];
                              return ChoiceChip(
                                label: Text(cat),
                                selected: _selectedCategory == cat,
                                onSelected: (_) =>
                                    setState(() => _selectedCategory = cat),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 8),
                        Expanded(
                          child: GridView.builder(
                            padding: const EdgeInsets.all(16),
                            gridDelegate:
                                const SliverGridDelegateWithMaxCrossAxisExtent(
                                  maxCrossAxisExtent: 230,
                                  childAspectRatio: 0.80,
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 12,
                                ),
                            itemCount: filtered.length,
                            itemBuilder: (_, index) {
                              final prod = filtered[index];
                              final inCartQty = state.cart[prod.id] ?? 0;
                              final stockColor = prod.isOutOfStock
                                  ? PosTheme.crimson
                                  : (prod.isLowStock
                                        ? PosTheme.amber
                                        : PosTheme.emerald);

                              return InkWell(
                                borderRadius: BorderRadius.circular(16),
                                onTap: () =>
                                    context.read<PosCubit>().addToCart(prod),
                                child: Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: PosTheme.surface,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: inCartQty > 0
                                          ? PosTheme.indigo
                                          : PosTheme.border,
                                      width: inCartQty > 0 ? 1.8 : 1.0,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Stack(
                                        children: [
                                          ProductThumbnail(
                                            imageUrl: prod.imageUrl,
                                            category: prod.category,
                                            height: 92,
                                          ),
                                          Positioned(
                                            top: 6,
                                            left: 6,
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 6,
                                                    vertical: 2,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: PosTheme.slateDark
                                                    .withValues(alpha: 0.82),
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                              ),
                                              child: Text(
                                                prod.sku,
                                                style: const TextStyle(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w700,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                          ),
                                          if (inCartQty > 0)
                                            Positioned(
                                              top: 6,
                                              right: 6,
                                              child: CircleAvatar(
                                                radius: 12,
                                                backgroundColor:
                                                    PosTheme.indigo,
                                                child: Text(
                                                  '$inCartQty',
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        prod.name,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13,
                                          color: PosTheme.slateDark,
                                        ),
                                      ),
                                      const Spacer(),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'Rs. ${fmt.format(prod.price)}',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w800,
                                              fontSize: 13.5,
                                              color: PosTheme.indigo,
                                            ),
                                          ),
                                          Text(
                                            prod.isOutOfStock
                                                ? 'Out'
                                                : '${prod.stock} left',
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color: stockColor,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isWide)
                    Container(
                      width: 390,
                      decoration: const BoxDecoration(
                        color: PosTheme.surface,
                        border: Border(
                          left: BorderSide(color: PosTheme.border),
                        ),
                      ),
                      child: _CartPanel(onInvoiceReady: _showReceiptDialog),
                    ),
                ],
              ),
              bottomNavigationBar: (!isWide && state.cartItemCount > 0)
                  ? SafeArea(
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                        color: PosTheme.slateDark,
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${state.cartItemCount} ITEMS IN BILL',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 10,
                                      letterSpacing: 1.0,
                                    ),
                                  ),
                                  Text(
                                    'Rs. ${fmt.format(state.grandTotal)}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            FilledButton.icon(
                              onPressed: () => _openMobileCartDrawer(context),
                              style: FilledButton.styleFrom(
                                backgroundColor: PosTheme.emerald,
                              ),
                              icon: const Icon(
                                Icons.receipt_long_rounded,
                                size: 18,
                              ),
                              label: const Text('Review & Bill'),
                            ),
                          ],
                        ),
                      ),
                    )
                  : null,
            );
          },
        );
      },
    );
  }
}

class _CartPanel extends StatefulWidget {
  final void Function(PosInvoice) onInvoiceReady;

  const _CartPanel({required this.onInvoiceReady});

  @override
  State<_CartPanel> createState() => _CartPanelState();
}

class _CartPanelState extends State<_CartPanel> {
  final _customerCtrl = TextEditingController(text: 'Walk-in Customer');
  final _cashCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat('#,##0');

    return BlocBuilder<PosCubit, PosState>(
      builder: (context, state) {
        final entries = state.cart.entries.toList();
        final cashTendered = double.tryParse(_cashCtrl.text) ?? 0.0;
        final changeDue = cashTendered > state.grandTotal
            ? cashTendered - state.grandTotal
            : 0.0;

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 12, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Current Bill (${state.cartItemCount})',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (entries.isNotEmpty)
                    TextButton(
                      onPressed: () => context.read<PosCubit>().clearCart(),
                      child: const Text(
                        'Clear',
                        style: TextStyle(color: PosTheme.crimson),
                      ),
                    ),
                ],
              ),
            ),
            const Divider(height: 1, color: PosTheme.border),
            Expanded(
              child: entries.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.shopping_basket_outlined,
                            size: 42,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Tap items or scan barcode to bill',
                            style: TextStyle(
                              color: Colors.grey.shade500,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(12),
                      itemCount: entries.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, idx) {
                        final entry = entries[idx];
                        final prod = state.catalog
                            .where((p) => p.id == entry.key)
                            .firstOrNull;
                        if (prod == null) return const SizedBox.shrink();

                        return Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: PosTheme.canvas,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              ProductThumbnail(
                                imageUrl: prod.imageUrl,
                                category: prod.category,
                                height: 44,
                                width: 44,
                                radius: 8,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      prod.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 12.5,
                                      ),
                                    ),
                                    Text(
                                      'Rs. ${fmt.format(prod.price * entry.value)}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: PosTheme.indigo,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(
                                      Icons.remove_circle_outline,
                                      size: 19,
                                    ),
                                    onPressed: () => context
                                        .read<PosCubit>()
                                        .updateCartQty(prod.id, -1),
                                  ),
                                  Text(
                                    '${entry.value}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.add_circle_outline,
                                      size: 19,
                                    ),
                                    onPressed: () => context
                                        .read<PosCubit>()
                                        .updateCartQty(prod.id, 1),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: const BoxDecoration(
                color: PosTheme.canvas,
                border: Border(top: BorderSide(color: PosTheme.border)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: 38,
                    child: TextField(
                      controller: _customerCtrl,
                      style: const TextStyle(fontSize: 12),
                      decoration: InputDecoration(
                        labelText: 'Customer Name',
                        prefixIcon: const Icon(Icons.person_outline, size: 17),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10,
                        ),
                        filled: true,
                        fillColor: PosTheme.surface,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Discount:',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Wrap(
                        spacing: 5,
                        children: [0.0, 5.0, 10.0, 15.0].map((d) {
                          return ChoiceChip(
                            label: Text(
                              '${d.toInt()}%',
                              style: const TextStyle(fontSize: 11),
                            ),
                            selected: state.discountPercent == d,
                            onSelected: (_) =>
                                context.read<PosCubit>().setDiscount(d),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                  Row(
                    children: ['Cash', 'Card', 'QR Pay'].map((method) {
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: ChoiceChip(
                            label: Center(
                              child: Text(
                                method,
                                style: const TextStyle(fontSize: 11),
                              ),
                            ),
                            selected: state.paymentMethod == method,
                            onSelected: (_) => context
                                .read<PosCubit>()
                                .setPaymentMethod(method),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  if (state.paymentMethod == 'Cash' && entries.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 38,
                            child: TextField(
                              controller: _cashCtrl,
                              keyboardType: TextInputType.number,
                              onChanged: (_) => setState(() {}),
                              style: const TextStyle(fontSize: 12),
                              decoration: InputDecoration(
                                labelText: 'Cash Received (Rs.)',
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                ),
                                filled: true,
                                fillColor: PosTheme.surface,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Change: Rs. ${fmt.format(changeDue)}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: PosTheme.emerald,
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total (incl. 16% GST)',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        'Rs. ${fmt.format(state.grandTotal)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 19,
                          color: PosTheme.indigo,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 46,
                    child: FilledButton.icon(
                      onPressed: entries.isEmpty
                          ? null
                          : () async {
                              final cubit = context.read<PosCubit>();
                              final isBottomSheet = Navigator.canPop(context);
                              final invoice = await cubit.completeCheckout(
                                customerName: _customerCtrl.text,
                                cashReceived: cashTendered,
                              );
                              _cashCtrl.clear();
                              if (isBottomSheet && context.mounted) {
                                Navigator.pop(context);
                              }
                              if (invoice != null) {
                                widget.onInvoiceReady(invoice);
                              }
                            },
                      style: FilledButton.styleFrom(
                        backgroundColor: PosTheme.emerald,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.check_circle_outline),
                      label: const Text(
                        'Charge & Generate Invoice',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
