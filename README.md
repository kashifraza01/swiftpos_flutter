# SwiftPOS Enterprise - Retail POS, Inventory & Tax Invoicing (Flutter)

A commercial Point-of-Sale (POS), inventory management, and PDF tax invoicing application built with **Flutter**, **BLoC/Cubit Clean Architecture**, custom `Canvas` revenue analytics, role-based staff authentication, and on-device PDF receipt generation.

## Screenshots

| Staff Shift Login | POS Register & Billing | Inventory & Stock Alerts | Analytics & PDF Invoices |
| :---: | :---: | :---: | :---: |
| <img src="assets/screenshots/1.png" width="200"/> | <img src="assets/screenshots/2.png" width="200"/> | <img src="assets/screenshots/3.png" width="200"/> | <img src="assets/screenshots/4.png" width="200"/> |

## Key Engineering Features
- **Role-Based Staff Authentication:** Shift login for `Store Manager` and `Shift Cashier` roles with persisted session state and operator audit tracking on every invoice
- **Adaptive POS Checkout Register:** Responsive split-screen register on tablets/desktops and bottom-sheet checkout drawer on mobile viewports
- **Barcode & SKU Terminal Scanner:** Laser-guided barcode lookup and 1-tap SKU scanning synced directly with real-time inventory limits
- **Tax, Discount & Cash Change Engine:** Supports percentage discounts, toggleable 16% GST calculation, multi-mode payments (`Cash`, `Card`, `QR Pay`), and automatic cash change calculation
- **On-Device PDF Tax Invoices:** Generates formatted A5 retail tax receipts using `pdf` and `printing` packages
- **Real-Time Inventory & DB Inspector:** Automatic stock deduction upon checkout, low-stock threshold alerts, quick restocking, and a built-in local storage inspector

## Tech Stack
- **Framework:** Flutter (Dart)
- **Architecture:** Clean Feature-First Architecture (`core`, `data`, `logic`, `presentation`)
- **State Management:** `flutter_bloc` (Cubit) + `equatable`
- **PDF & Local Persistence:** `pdf`, `printing`, `shared_preferences`