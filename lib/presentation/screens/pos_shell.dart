import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../logic/cubits/pos_cubit.dart';
import '../../logic/cubits/pos_state.dart';
import 'analytics_ledger_screen.dart';
import 'inventory_screen.dart';
import 'pos_register_screen.dart';
import 'store_db_screen.dart';

class PosShell extends StatelessWidget {
  const PosShell({super.key});

  @override
  Widget build(BuildContext context) {
    const screens = [
      PosRegisterScreen(),
      InventoryScreen(),
      AnalyticsLedgerScreen(),
      StoreDbScreen(),
    ];

    return BlocBuilder<PosCubit, PosState>(
      builder: (context, state) {
        return Scaffold(
          body: screens[state.activeTab],
          bottomNavigationBar: NavigationBar(
            selectedIndex: state.activeTab,
            onDestinationSelected: (idx) =>
                context.read<PosCubit>().setTab(idx),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.point_of_sale_outlined),
                selectedIcon: Icon(Icons.point_of_sale),
                label: 'Register',
              ),
              NavigationDestination(
                icon: Icon(Icons.inventory_2_outlined),
                selectedIcon: Icon(Icons.inventory_2),
                label: 'Inventory',
              ),
              NavigationDestination(
                icon: Icon(Icons.bar_chart_outlined),
                selectedIcon: Icon(Icons.bar_chart),
                label: 'Sales & PDF',
              ),
              NavigationDestination(
                icon: Icon(Icons.storage_outlined),
                selectedIcon: Icon(Icons.storage),
                label: 'DB & Shift',
              ),
            ],
          ),
        );
      },
    );
  }
}
