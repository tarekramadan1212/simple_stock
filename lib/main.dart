import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:simple_stock/core/di/injection_container.dart' as di;
import 'package:simple_stock/core/theme/app_theme.dart';
import 'package:simple_stock/features/auth_license/presentation/bloc/auth_bloc.dart';
import 'package:simple_stock/features/auth_license/presentation/bloc/auth_event.dart';
import 'package:simple_stock/features/auth_license/presentation/pages/splash_page.dart';
import 'package:simple_stock/features/inventory/presentation/bloc/inventory_cubit.dart';
import 'package:simple_stock/features/invoicing/presentation/bloc/invoice_cubit.dart';
import 'package:simple_stock/features/profile_reports/presentation/bloc/reports_cubit.dart';
import 'package:simple_stock/firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await di.init();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);


  runApp(const SimpleStockApp());
}

class SimpleStockApp extends StatelessWidget {
  const SimpleStockApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (_) => di.sl<AuthBloc>()..add(CheckAuthStatusEvent()),
        ),
        BlocProvider<InventoryCubit>(create: (_) => di.sl<InventoryCubit>()),
        BlocProvider<InvoiceCubit>(create: (_) => di.sl<InvoiceCubit>()),
        BlocProvider<ReportsCubit>(create: (_) => di.sl<ReportsCubit>()),
      ],
      child: MaterialApp(
        title: 'Simple Stock',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const SplashPage(),
      ),
    );
  }
}
