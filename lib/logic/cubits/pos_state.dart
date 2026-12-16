import 'package:equatable/equatable.dart';

import '../../data/models/pos_invoice.dart';
import '../../data/models/pos_product.dart';

class PosState extends Equatable {
  final bool isAuthenticated;
  final String staffName;
  final String staffRole;
  final String staffEmail;
  final int activeTab;
  final List<PosProduct> catalog;
  final Map<String, int> cart;
  final List<PosInvoice> invoices;
  final double discountPercent;
  final bool applyGst;
  final String paymentMethod;
  final String? statusBanner;
  final bool isErrorBanner;

  const PosState({
    this.isAuthenticated = false,
    this.staffName = '',
    this.staffRole = '',
    this.staffEmail = '',
    this.activeTab = 0,
    this.catalog = const [],
    this.cart = const {},
    this.invoices = const [],
    this.discountPercent = 0.0,
    this.applyGst = true,
    this.paymentMethod = 'Cash',
    this.statusBanner,
    this.isErrorBanner = false,
  });

  int get cartItemCount => cart.values.fold(0, (sum, q) => sum + q);

  double get subtotal {
    double sum = 0.0;
    cart.forEach((productId, qty) {
      final prod = catalog.where((p) => p.id == productId).firstOrNull;
      if (prod != null) sum += prod.price * qty;
    });
    return sum;
  }

  double get discountAmount => subtotal * (discountPercent / 100);
  double get taxableAmount => subtotal - discountAmount;
  double get taxPercent => applyGst ? 16.0 : 0.0;
  double get taxAmount => taxableAmount * (taxPercent / 100);
  double get grandTotal => taxableAmount + taxAmount;

  double get totalRevenue =>
      invoices.fold(0.0, (sum, inv) => sum + inv.grandTotal);

  int get lowStockCount => catalog.where((p) => p.stock <= 5).length;

  PosState copyWith({
    bool? isAuthenticated,
    String? staffName,
    String? staffRole,
    String? staffEmail,
    int? activeTab,
    List<PosProduct>? catalog,
    Map<String, int>? cart,
    List<PosInvoice>? invoices,
    double? discountPercent,
    bool? applyGst,
    String? paymentMethod,
    String? statusBanner,
    bool? isErrorBanner,
    bool clearBanner = false,
  }) {
    return PosState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      staffName: staffName ?? this.staffName,
      staffRole: staffRole ?? this.staffRole,
      staffEmail: staffEmail ?? this.staffEmail,
      activeTab: activeTab ?? this.activeTab,
      catalog: catalog ?? this.catalog,
      cart: cart ?? this.cart,
      invoices: invoices ?? this.invoices,
      discountPercent: discountPercent ?? this.discountPercent,
      applyGst: applyGst ?? this.applyGst,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      statusBanner: clearBanner ? null : (statusBanner ?? this.statusBanner),
      isErrorBanner: isErrorBanner ?? this.isErrorBanner,
    );
  }

  @override
  List<Object?> get props => [
    isAuthenticated,
    staffName,
    staffRole,
    staffEmail,
    activeTab,
    catalog,
    cart,
    invoices,
    discountPercent,
    applyGst,
    paymentMethod,
    statusBanner,
    isErrorBanner,
  ];
}
