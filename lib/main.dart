import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme/pos_theme.dart';
import 'logic/cubits/pos_cubit.dart';
import 'logic/cubits/pos_state.dart';
import 'presentation/screens/login_screen.dart';
import 'presentation/screens/pos_shell.dart';

void main() {
  runApp(const SwiftPosApp());
}

class SwiftPosApp extends StatelessWidget {
  const SwiftPosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PosCubit(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'SwiftPOS Enterprise',
        theme: PosTheme.lightTheme,
        home: BlocBuilder<PosCubit, PosState>(
          builder: (context, state) {
            return state.isAuthenticated
                ? const PosShell()
                : const LoginScreen();
          },
        ),
      ),
    );
  }
}
