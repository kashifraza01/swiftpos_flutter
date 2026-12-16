import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/models/pos_invoice.dart';
import '../../data/models/pos_product.dart';
import 'pos_state.dart';

class PosCubit extends Cubit<PosState> {
  PosCubit() : super(const PosState()) {
    _loadStoreData();
  }

  Future<void> _loadStoreData() async {
    final prefs = await SharedPreferences.getInstance();
    final savedStaffName = prefs.getString('pos_staff_name');
    final savedStaffRole = prefs.getString('pos_staff_role') ?? 'Store Manager';
    final savedStaffEmail = prefs.getString('pos_staff_email') ?? '';

    final rawCatalog = prefs.getStringList('pos_catalog_v2');
    final rawInvoices = prefs.getStringList('pos_invoices_v2');

    List<PosProduct> products;
    if (rawCatalog != null && rawCatalog.isNotEmpty) {
      products = rawCatalog.map((e) => PosProduct.fromJson(e)).toList();
    } else {
      products = _seedCatalog();
      await prefs.setStringList(
        'pos_catalog_v2',
        products.map((p) => p.toJson()).toList(),
      );
    }

    List<PosInvoice> invoices;
    if (rawInvoices != null && rawInvoices.isNotEmpty) {
      invoices = rawInvoices.map((e) => PosInvoice.fromJson(e)).toList();
    } else {
      invoices = _seedInvoices();
      await prefs.setStringList(
        'pos_invoices_v2',
        invoices.map((i) => i.toJson()).toList(),
      );
    }

    emit(
      state.copyWith(
        isAuthenticated: savedStaffName != null && savedStaffName.isNotEmpty,
        staffName: savedStaffName ?? '',
        staffRole: savedStaffRole,
        staffEmail: savedStaffEmail,
        catalog: products,
        invoices: invoices,
      ),
    );
  }

  Future<void> loginStaff({
    required String name,
    required String email,
    required String role,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('pos_staff_name', name.trim());
    await prefs.setString('pos_staff_email', email.trim());
    await prefs.setString('pos_staff_role', role);

    emit(
      state.copyWith(
        isAuthenticated: true,
        staffName: name.trim(),
        staffEmail: email.trim(),
        staffRole: role,
        activeTab: 0,
      ),
    );
  }

  Future<void> logoutStaff() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('pos_staff_name');
    await prefs.remove('pos_staff_email');
    await prefs.remove('pos_staff_role');
    emit(state.copyWith(isAuthenticated: false, cart: {}));
  }

  void setTab(int idx) =>
      emit(state.copyWith(activeTab: idx, clearBanner: true));

  void addToCart(PosProduct product) {
    if (product.isOutOfStock) {
      emit(
        state.copyWith(
          statusBanner: '${product.name} is out of stock!',
          isErrorBanner: true,
        ),
      );
      return;
    }

    final currentQty = state.cart[product.id] ?? 0;
    if (currentQty + 1 > product.stock) {
      emit(
        state.copyWith(
          statusBanner: 'Max available stock (${product.stock}) reached.',
          isErrorBanner: true,
        ),
      );
      return;
    }

    final updatedCart = Map<String, int>.from(state.cart);
    updatedCart[product.id] = currentQty + 1;
    emit(state.copyWith(cart: updatedCart, clearBanner: true));
  }

  void scanBarcode(String code) {
    final cleaned = code.trim();
    if (cleaned.isEmpty) return;
    final match = state.catalog
        .where(
          (p) =>
              p.barcode == cleaned ||
              p.sku.toLowerCase() == cleaned.toLowerCase(),
        )
        .firstOrNull;

    if (match == null) {
      emit(
        state.copyWith(
          statusBanner: 'No SKU / Barcode matched "$cleaned"',
          isErrorBanner: true,
        ),
      );
      return;
    }

    addToCart(match);
    emit(
      state.copyWith(
        statusBanner: 'Scanned: ${match.name} (+1)',
        isErrorBanner: false,
      ),
    );
  }

  void updateCartQty(String productId, int delta) {
    final prod = state.catalog.where((p) => p.id == productId).firstOrNull;
    if (prod == null) return;

    final updatedCart = Map<String, int>.from(state.cart);
    final nextQty = (updatedCart[productId] ?? 0) + delta;

    if (nextQty <= 0) {
      updatedCart.remove(productId);
    } else if (nextQty <= prod.stock) {
      updatedCart[productId] = nextQty;
    } else {
      emit(
        state.copyWith(
          statusBanner: 'Only ${prod.stock} units available in inventory.',
          isErrorBanner: true,
        ),
      );
      return;
    }

    emit(state.copyWith(cart: updatedCart, clearBanner: true));
  }

  void clearCart() => emit(state.copyWith(cart: {}, clearBanner: true));

  void setDiscount(double pct) => emit(state.copyWith(discountPercent: pct));

  void toggleGst(bool enabled) => emit(state.copyWith(applyGst: enabled));

  void setPaymentMethod(String method) =>
      emit(state.copyWith(paymentMethod: method));

  Future<PosInvoice?> completeCheckout({
    String customerName = 'Walk-in Customer',
    double cashReceived = 0.0,
  }) async {
    if (state.cart.isEmpty) return null;

    final lineItems = <InvoiceLineItem>[];
    final updatedCatalog = <PosProduct>[];

    for (final prod in state.catalog) {
      final qtyInCart = state.cart[prod.id] ?? 0;
      if (qtyInCart > 0) {
        lineItems.add(
          InvoiceLineItem(
            productId: prod.id,
            sku: prod.sku,
            name: prod.name,
            unitPrice: prod.price,
            quantity: qtyInCart,
          ),
        );
        updatedCatalog.add(prod.copyWith(stock: prod.stock - qtyInCart));
      } else {
        updatedCatalog.add(prod);
      }
    }

    final total = state.grandTotal;
    final tendered = state.paymentMethod == 'Cash'
        ? (cashReceived >= total ? cashReceived : total)
        : total;
    final change = state.paymentMethod == 'Cash' ? (tendered - total) : 0.0;

    final invNumber =
        'INV-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
    final invoice = PosInvoice(
      invoiceNumber: invNumber,
      createdAt: DateTime.now(),
      cashierName: state.staffName.isEmpty ? 'Kashif Raza' : state.staffName,
      customerName: customerName.trim().isEmpty
          ? 'Walk-in Customer'
          : customerName.trim(),
      items: lineItems,
      subtotal: state.subtotal,
      discountPercent: state.discountPercent,
      discountAmount: state.discountAmount,
      taxPercent: state.taxPercent,
      taxAmount: state.taxAmount,
      grandTotal: total,
      paymentMethod: state.paymentMethod,
      cashReceived: tendered,
      changeDue: change,
    );

    final updatedInvoices = [invoice, ...state.invoices];
    await _persist(updatedCatalog, updatedInvoices);

    emit(
      state.copyWith(
        catalog: updatedCatalog,
        cart: {},
        invoices: updatedInvoices,
        discountPercent: 0.0,
        statusBanner: 'Sale Completed • $invNumber generated',
        isErrorBanner: false,
      ),
    );

    return invoice;
  }

  Future<void> restockProduct(String productId, int addQty) async {
    final updated = state.catalog.map((p) {
      if (p.id == productId) return p.copyWith(stock: p.stock + addQty);
      return p;
    }).toList();
    await _persist(updated, state.invoices);
    emit(state.copyWith(catalog: updated));
  }

  Future<void> addNewProduct({
    required String name,
    required String sku,
    required String barcode,
    required String category,
    required double price,
    required int stock,
    String imageUrl = '',
  }) async {
    final newProd = PosProduct(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      sku: sku.toUpperCase(),
      barcode: barcode,
      name: name,
      category: category,
      price: price,
      stock: stock,
      imageUrl: imageUrl,
    );
    final updated = [newProd, ...state.catalog];
    await _persist(updated, state.invoices);
    emit(state.copyWith(catalog: updated));
  }

  Future<void> resetDemoDatabase() async {
    final freshCatalog = _seedCatalog();
    final freshInvoices = _seedInvoices();
    await _persist(freshCatalog, freshInvoices);
    emit(
      state.copyWith(
        catalog: freshCatalog,
        invoices: freshInvoices,
        cart: {},
        statusBanner: 'Database reset to default 16 SKUs & 5 Invoices',
        isErrorBanner: false,
      ),
    );
  }

  Future<void> _persist(
    List<PosProduct> catalog,
    List<PosInvoice> invoices,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      'pos_catalog_v2',
      catalog.map((p) => p.toJson()).toList(),
    );
    await prefs.setStringList(
      'pos_invoices_v2',
      invoices.map((i) => i.toJson()).toList(),
    );
  }

  List<PosProduct> _seedCatalog() {
    return const [
      PosProduct(
        id: 'p1',
        sku: 'EL-101',
        barcode: '8964001100101',
        name: 'Keychron Mechanical Keyboard',
        category: 'Electronics',
        price: 12500,
        stock: 14,
        imageUrl: 'https://images.unsplash.com/photo-1595225476474-87563907a212?auto=format&fit=crop&w=400&q=80',
      ),
      PosProduct(
        id: 'p2',
        sku: 'EL-102',
        barcode: '8964001100102',
        name: 'Sony ANC Studio Headphones',
        category: 'Electronics',
        price: 18500,
        stock: 9,
        imageUrl: 'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?auto=format&fit=crop&w=400&q=80',
      ),
      PosProduct(
        id: 'p3',
        sku: 'EL-103',
        barcode: '8964001100103',
        name: 'Smart Fitness Watch Pro',
        category: 'Electronics',
        price: 9800,
        stock: 11,
        imageUrl: 'https://images.unsplash.com/photo-1523275335684-37898b6baf30?auto=format&fit=crop&w=400&q=80',
      ),
      PosProduct(
        id: 'p4',
        sku: 'EL-104',
        barcode: '8964001100104',
        name: 'Portable Bluetooth Speaker',
        category: 'Electronics',
        price: 6400,
        stock: 16,
        imageUrl: 'https://images.unsplash.com/photo-1608043152269-423dbba4e7e1?auto=format&fit=crop&w=400&q=80',
      ),
      PosProduct(
        id: 'p5',
        sku: 'AC-201',
        barcode: '8964001100201',
        name: 'Logitech MX Wireless Mouse',
        category: 'Accessories',
        price: 7200,
        stock: 18,
        imageUrl: 'https://images.unsplash.com/photo-1527864550417-7fd91fc51a46?auto=format&fit=crop&w=400&q=80',
      ),
      PosProduct(
        id: 'p6',
        sku: 'AC-202',
        barcode: '8964001100202',
        name: 'Aluminum Ergonomic Laptop Stand',
        category: 'Accessories',
        price: 3800,
        stock: 4,
        imageUrl: 'https://images.unsplash.com/photo-1527443224154-c4a3942d3acf?auto=format&fit=crop&w=400&q=80',
      ),
      PosProduct(
        id: 'p7',
        sku: 'AC-203',
        barcode: '8964001100203',
        name: 'USB-C 7-in-1 Multiport Hub',
        category: 'Accessories',
        price: 4500,
        stock: 13,
        imageUrl: 'https://images.unsplash.com/photo-1625842268584-8f3296236761?auto=format&fit=crop&w=400&q=80',
      ),
      PosProduct(
        id: 'p8',
        sku: 'AC-204',
        barcode: '8964001100204',
        name: 'Minimalist Leather Laptop Sleeve',
        category: 'Accessories',
        price: 3200,
        stock: 20,
        imageUrl: 'https://images.unsplash.com/photo-1548036328-c9fa89d128fa?auto=format&fit=crop&w=400&q=80',
      ),
      PosProduct(
        id: 'p9',
        sku: 'SH-301',
        barcode: '8964001100301',
        name: 'Smart Wi-Fi Desk Lamp',
        category: 'Smart Home',
        price: 5400,
        stock: 7,
        imageUrl: 'https://images.unsplash.com/photo-1507473885765-e6ed057f782c?auto=format&fit=crop&w=400&q=80',
      ),
      PosProduct(
        id: 'p10',
        sku: 'SH-302',
        barcode: '8964001100302',
        name: 'Indoor HD Security Camera',
        category: 'Smart Home',
        price: 6900,
        stock: 3,
        imageUrl: 'https://images.unsplash.com/photo-1558002038-1055907df827?auto=format&fit=crop&w=400&q=80',
      ),
      PosProduct(
        id: 'p11',
        sku: 'SH-303',
        barcode: '8964001100303',
        name: 'Smart Voice Assistant Speaker',
        category: 'Smart Home',
        price: 8200,
        stock: 10,
        imageUrl: 'https://images.unsplash.com/photo-1543512214-318c7553f230?auto=format&fit=crop&w=400&q=80',
      ),
      PosProduct(
        id: 'p12',
        sku: 'SH-304',
        barcode: '8964001100304',
        name: 'Smart Air Purifier Mini',
        category: 'Smart Home',
        price: 14900,
        stock: 5,
        imageUrl: 'https://images.unsplash.com/photo-1585771724684-38269d6639fd?auto=format&fit=crop&w=400&q=80',
      ),
      PosProduct(
        id: 'p13',
        sku: 'BV-401',
        barcode: '8964001100401',
        name: 'Artisan Cold Brew Coffee Bottle',
        category: 'Beverages',
        price: 650,
        stock: 32,
        imageUrl: 'https://images.unsplash.com/photo-1461023058943-07fcbe16d735?auto=format&fit=crop&w=400&q=80',
      ),
      PosProduct(
        id: 'p14',
        sku: 'BV-402',
        barcode: '8964001100402',
        name: 'Ceremonial Matcha Green Tea',
        category: 'Beverages',
        price: 1850,
        stock: 15,
        imageUrl: 'https://images.unsplash.com/photo-1515823064-d6e0c04616a7?auto=format&fit=crop&w=400&q=80',
      ),
      PosProduct(
        id: 'p15',
        sku: 'BV-403',
        barcode: '8964001100403',
        name: 'Organic Sparkling Citrus Juice',
        category: 'Beverages',
        price: 450,
        stock: 40,
        imageUrl: 'https://images.unsplash.com/photo-1621506289937-a8e4df240d0b?auto=format&fit=crop&w=400&q=80',
      ),
      PosProduct(
        id: 'p16',
        sku: 'BV-404',
        barcode: '8964001100404',
        name: 'Roasted Espresso Beans (500g)',
        category: 'Beverages',
        price: 2600,
        stock: 12,
        imageUrl: 'https://images.unsplash.com/photo-1559056199-641a0ac8b55e?auto=format&fit=crop&w=400&q=80',
      ),
    ];
  }

  List<PosInvoice> _seedInvoices() {
    final now = DateTime.now();
    return [
      PosInvoice(
        invoiceNumber: 'INV-90412',
        createdAt: now.subtract(const Duration(hours: 2)),
        cashierName: 'Kashif Raza',
        customerName: 'Bilal Ahmed',
        items: const [
          InvoiceLineItem(
            productId: 'p1',
            sku: 'EL-101',
            name: 'Keychron Mechanical Keyboard',
            unitPrice: 12500,
            quantity: 1,
          ),
          InvoiceLineItem(
            productId: 'p5',
            sku: 'AC-201',
            name: 'Logitech MX Wireless Mouse',
            unitPrice: 7200,
            quantity: 1,
          ),
        ],
        subtotal: 19700,
        discountPercent: 0,
        discountAmount: 0,
        taxPercent: 16,
        taxAmount: 3152,
        grandTotal: 22852,
        paymentMethod: 'Card',
      ),
      PosInvoice(
        invoiceNumber: 'INV-90389',
        createdAt: now.subtract(const Duration(days: 1, hours: 3)),
        cashierName: 'Kashif Raza',
        customerName: 'Sara Khan',
        items: const [
          InvoiceLineItem(
            productId: 'p2',
            sku: 'EL-102',
            name: 'Sony ANC Studio Headphones',
            unitPrice: 18500,
            quantity: 1,
          ),
        ],
        subtotal: 18500,
        discountPercent: 5,
        discountAmount: 925,
        taxPercent: 16,
        taxAmount: 2812,
        grandTotal: 20387,
        paymentMethod: 'QR Pay',
      ),
      PosInvoice(
        invoiceNumber: 'INV-90341',
        createdAt: now.subtract(const Duration(days: 2, hours: 5)),
        cashierName: 'Usman Tariq',
        customerName: 'Walk-in Customer',
        items: const [
          InvoiceLineItem(
            productId: 'p12',
            sku: 'SH-304',
            name: 'Smart Air Purifier Mini',
            unitPrice: 14900,
            quantity: 1,
          ),
          InvoiceLineItem(
            productId: 'p13',
            sku: 'BV-401',
            name: 'Artisan Cold Brew Coffee Bottle',
            unitPrice: 650,
            quantity: 2,
          ),
        ],
        subtotal: 16200,
        discountPercent: 0,
        discountAmount: 0,
        taxPercent: 16,
        taxAmount: 2592,
        grandTotal: 18792,
        paymentMethod: 'Cash',
        cashReceived: 20000,
        changeDue: 1208,
      ),
      PosInvoice(
        invoiceNumber: 'INV-90295',
        createdAt: now.subtract(const Duration(days: 3, hours: 4)),
        cashierName: 'Kashif Raza',
        customerName: 'Zainab Malik',
        items: const [
          InvoiceLineItem(
            productId: 'p3',
            sku: 'EL-103',
            name: 'Smart Fitness Watch Pro',
            unitPrice: 9800,
            quantity: 2,
          ),
        ],
        subtotal: 19600,
        discountPercent: 10,
        discountAmount: 1960,
        taxPercent: 16,
        taxAmount: 2822,
        grandTotal: 20462,
        paymentMethod: 'Card',
      ),
      PosInvoice(
        invoiceNumber: 'INV-90210',
        createdAt: now.subtract(const Duration(days: 5, hours: 2)),
        cashierName: 'Usman Tariq',
        customerName: 'Hamza Sheikh',
        items: const [
          InvoiceLineItem(
            productId: 'p11',
            sku: 'SH-303',
            name: 'Smart Voice Assistant Speaker',
            unitPrice: 8200,
            quantity: 1,
          ),
          InvoiceLineItem(
            productId: 'p7',
            sku: 'AC-203',
            name: 'USB-C 7-in-1 Multiport Hub',
            unitPrice: 4500,
            quantity: 1,
          ),
        ],
        subtotal: 12700,
        discountPercent: 0,
        discountAmount: 0,
        taxPercent: 16,
        taxAmount: 2032,
        grandTotal: 14732,
        paymentMethod: 'Cash',
        cashReceived: 15000,
        changeDue: 268,
      ),
    ];
  }
}
