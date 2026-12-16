import 'dart:convert';

class InvoiceLineItem {
  final String productId;
  final String sku;
  final String name;
  final double unitPrice;
  final int quantity;

  const InvoiceLineItem({
    required this.productId,
    required this.sku,
    required this.name,
    required this.unitPrice,
    required this.quantity,
  });

  double get lineTotal => unitPrice * quantity;

  Map<String, dynamic> toMap() => {
    'productId': productId,
    'sku': sku,
    'name': name,
    'unitPrice': unitPrice,
    'quantity': quantity,
  };

  factory InvoiceLineItem.fromMap(Map<String, dynamic> map) => InvoiceLineItem(
    productId: map['productId'],
    sku: map['sku'],
    name: map['name'],
    unitPrice: (map['unitPrice'] as num).toDouble(),
    quantity: (map['quantity'] as num).toInt(),
  );
}

class PosInvoice {
  final String invoiceNumber;
  final DateTime createdAt;
  final String cashierName;
  final String customerName;
  final List<InvoiceLineItem> items;
  final double subtotal;
  final double discountPercent;
  final double discountAmount;
  final double taxPercent;
  final double taxAmount;
  final double grandTotal;
  final String paymentMethod;
  final double cashReceived;
  final double changeDue;

  const PosInvoice({
    required this.invoiceNumber,
    required this.createdAt,
    required this.cashierName,
    required this.customerName,
    required this.items,
    required this.subtotal,
    required this.discountPercent,
    required this.discountAmount,
    required this.taxPercent,
    required this.taxAmount,
    required this.grandTotal,
    required this.paymentMethod,
    this.cashReceived = 0.0,
    this.changeDue = 0.0,
  });

  Map<String, dynamic> toMap() => {
    'invoiceNumber': invoiceNumber,
    'createdAt': createdAt.toIso8601String(),
    'cashierName': cashierName,
    'customerName': customerName,
    'items': items.map((i) => i.toMap()).toList(),
    'subtotal': subtotal,
    'discountPercent': discountPercent,
    'discountAmount': discountAmount,
    'taxPercent': taxPercent,
    'taxAmount': taxAmount,
    'grandTotal': grandTotal,
    'paymentMethod': paymentMethod,
    'cashReceived': cashReceived,
    'changeDue': changeDue,
  };

  factory PosInvoice.fromMap(Map<String, dynamic> map) => PosInvoice(
    invoiceNumber: map['invoiceNumber'],
    createdAt: DateTime.parse(map['createdAt']),
    cashierName: map['cashierName'] ?? 'Kashif Raza',
    customerName: map['customerName'] ?? 'Walk-in Customer',
    items: (map['items'] as List)
        .map((e) => InvoiceLineItem.fromMap(e))
        .toList(),
    subtotal: (map['subtotal'] as num).toDouble(),
    discountPercent: (map['discountPercent'] as num).toDouble(),
    discountAmount: (map['discountAmount'] as num).toDouble(),
    taxPercent: (map['taxPercent'] as num).toDouble(),
    taxAmount: (map['taxAmount'] as num).toDouble(),
    grandTotal: (map['grandTotal'] as num).toDouble(),
    paymentMethod: map['paymentMethod'],
    cashReceived: (map['cashReceived'] as num?)?.toDouble() ?? 0.0,
    changeDue: (map['changeDue'] as num?)?.toDouble() ?? 0.0,
  );

  String toJson() => json.encode(toMap());
  factory PosInvoice.fromJson(String src) =>
      PosInvoice.fromMap(json.decode(src));
}
