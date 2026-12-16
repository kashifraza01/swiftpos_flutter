import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/pos_theme.dart';
import '../../logic/cubits/pos_cubit.dart';
import '../../logic/cubits/pos_state.dart';

class BarcodeScannerSheet extends StatefulWidget {
  const BarcodeScannerSheet({super.key});

  @override
  State<BarcodeScannerSheet> createState() => _BarcodeScannerSheetState();
}

class _BarcodeScannerSheetState extends State<BarcodeScannerSheet> {
  final TextEditingController _barcodeCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PosCubit, PosState>(
      builder: (context, state) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
            left: 20,
            right: 20,
            top: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.qr_code_scanner_rounded, color: PosTheme.indigo),
                  SizedBox(width: 8),
                  Text(
                    'Barcode / SKU Terminal Scanner',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Simulated Viewfinder with Red Laser Line
              Container(
                height: 110,
                decoration: BoxDecoration(
                  color: PosTheme.slateDark,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Icon(
                      Icons.view_week_outlined,
                      size: 64,
                      color: Colors.white.withValues(alpha: 0.18),
                    ),
                    Container(
                      height: 2,
                      margin: const EdgeInsets.symmetric(horizontal: 28),
                      decoration: BoxDecoration(
                        color: PosTheme.crimson,
                        boxShadow: [
                          BoxShadow(
                            color: PosTheme.crimson.withValues(alpha: 0.7),
                            blurRadius: 8,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                    ),
                    const Positioned(
                      bottom: 10,
                      child: Text(
                        'ALIGN EAN-13 BARCODE OR TAP QUICK SKU BELOW',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 10,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _barcodeCtrl,
                      decoration: InputDecoration(
                        hintText: 'Enter barcode (e.g., 8964001100101)',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onSubmitted: (val) {
                        context.read<PosCubit>().scanBarcode(val);
                        Navigator.pop(context);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    height: 52,
                    child: FilledButton(
                      onPressed: () {
                        context.read<PosCubit>().scanBarcode(_barcodeCtrl.text);
                        Navigator.pop(context);
                      },
                      child: const Text('Scan'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                'QUICK BARCODE SIMULATOR (1-TAP SCAN):',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: state.catalog.take(4).map((prod) {
                  return ActionChip(
                    avatar: const Icon(Icons.qr_code, size: 16),
                    label: Text(
                      '${prod.sku} • ${prod.barcode}',
                      style: const TextStyle(fontSize: 11),
                    ),
                    onPressed: () {
                      context.read<PosCubit>().scanBarcode(prod.barcode);
                      Navigator.pop(context);
                    },
                  );
                }).toList(),
              ),
            ],
          ),
        );
      },
    );
  }
}
