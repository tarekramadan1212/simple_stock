import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:simple_stock/features/auth_license/data/datasources/auth_remote_data_source.dart';
import 'package:simple_stock/features/auth_license/data/repositories/auth_repository_impl.dart';
import 'package:simple_stock/features/auth_license/domain/repositories/auth_repository.dart';
import 'package:simple_stock/features/auth_license/domain/usecases/check_auth_status.dart';
import 'package:simple_stock/features/auth_license/domain/usecases/login_with_email_password.dart';
import 'package:simple_stock/features/auth_license/domain/usecases/save_shop_profile.dart';
import 'package:simple_stock/features/auth_license/domain/usecases/validate_license.dart';
import 'package:simple_stock/features/auth_license/presentation/bloc/auth_bloc.dart';

import 'package:simple_stock/features/inventory/data/datasources/inventory_remote_data_source.dart';
import 'package:simple_stock/features/inventory/data/repositories/inventory_repository_impl.dart';
import 'package:simple_stock/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:simple_stock/features/inventory/domain/usecases/add_or_update_stock_item.dart';
import 'package:simple_stock/features/inventory/domain/usecases/add_purchase_order.dart';
import 'package:simple_stock/features/inventory/domain/usecases/get_parties.dart';
import 'package:simple_stock/features/inventory/domain/usecases/get_party_transactions.dart';
import 'package:simple_stock/features/inventory/domain/usecases/get_stock_items.dart';
import 'package:simple_stock/features/inventory/domain/usecases/add_or_update_party.dart';
import 'package:simple_stock/features/inventory/presentation/bloc/inventory_cubit.dart';

import 'package:simple_stock/features/invoicing/data/datasources/invoice_remote_data_source.dart';
import 'package:simple_stock/features/invoicing/data/repositories/invoice_repository_impl.dart';
import 'package:simple_stock/features/invoicing/domain/repositories/invoice_repository.dart';
import 'package:simple_stock/features/invoicing/domain/usecases/create_invoice.dart';
import 'package:simple_stock/features/invoicing/domain/usecases/get_invoices.dart';
import 'package:simple_stock/features/invoicing/presentation/bloc/invoice_cubit.dart';

import 'package:simple_stock/features/profile_reports/data/datasources/reports_remote_data_source.dart';
import 'package:simple_stock/features/profile_reports/data/repositories/reports_repository_impl.dart';
import 'package:simple_stock/features/profile_reports/domain/repositories/reports_repository.dart';
import 'package:simple_stock/features/profile_reports/domain/usecases/get_purchase_summary.dart';
import 'package:simple_stock/features/profile_reports/domain/usecases/get_sales_summary.dart';
import 'package:simple_stock/features/profile_reports/domain/usecases/get_shop_profile.dart';
import 'package:simple_stock/features/profile_reports/presentation/bloc/reports_cubit.dart';

import '../../features/auth_license/domain/usecases/get_current_user_id.dart';
import '../../features/invoicing/domain/usecases/upload_invoice.dart';
import '../utils/pdf_generator.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // External (Firebase)
  if (!sl.isRegistered<FirebaseFirestore>()) {
    sl.registerLazySingleton(() => FirebaseFirestore.instance);
  }
  if (!sl.isRegistered<FirebaseAuth>()) {
    sl.registerLazySingleton(() => FirebaseAuth.instance);
  }
  if (!sl.isRegistered<FirebaseStorage>()) {
    sl.registerLazySingleton(() => FirebaseStorage.instance);
  }

  // Features - Auth / License
  // Bloc
  if (!sl.isRegistered<AuthBloc>()) {
    sl.registerFactory(
      () => AuthBloc(
        validateLicense: sl(),
        saveShopProfile: sl(),
        loginWithEmailPassword: sl(),
        checkAuthStatus: sl(),
      ),
    );
  }

  // Use cases
  if (!sl.isRegistered<CheckAuthStatus>()) {
    sl.registerLazySingleton(() => CheckAuthStatus(sl()));
  }
  if (!sl.isRegistered<ValidateLicense>()) {
    sl.registerLazySingleton(() => ValidateLicense(sl()));
  }
  if (!sl.isRegistered<SaveShopProfile>()) {
    sl.registerLazySingleton(() => SaveShopProfile(sl()));
  }
  if (!sl.isRegistered<LoginWithEmailPassword>()) {
    sl.registerLazySingleton(() => LoginWithEmailPassword(sl()));
  }

  sl.registerLazySingleton<GetCurrentUserId>(() => GetCurrentUserId(repository: sl()));

  // Repository
  if (!sl.isRegistered<AuthRepository>()) {
    sl.registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(remoteDataSource: sl()),
    );
  }

  // Data sources
  if (!sl.isRegistered<AuthRemoteDataSource>()) {
    sl.registerLazySingleton<AuthRemoteDataSource>(
      () => AuthRemoteDataSourceImpl(
        firestore: sl(),
        firebaseAuth: sl(),
      ),
    );
  }

  // Features - Inventory
  // Cubit
  if (!sl.isRegistered<InventoryCubit>()) {
    sl.registerFactory(
      () => InventoryCubit(
        getStockItems: sl(),
        addOrUpdateStockItem: sl(),
        getParties: sl(),
        addOrUpdateParty: sl(),
        addPurchaseOrder: sl(),
        getPartyTransactions: sl(),
        tenantId: sl(),
      ),
    );
  }

  // Use cases
  if (!sl.isRegistered<GetStockItems>()) {
    sl.registerLazySingleton(() => GetStockItems(sl()));
  }
  if (!sl.isRegistered<AddOrUpdateStockItem>()) {
    sl.registerLazySingleton(() => AddOrUpdateStockItem(sl()));
  }
  if (!sl.isRegistered<GetParties>()) {
    sl.registerLazySingleton(() => GetParties(sl()));
  }
  if (!sl.isRegistered<AddOrUpdateParty>()) {
    sl.registerLazySingleton(() => AddOrUpdateParty(sl()));
  }
  if (!sl.isRegistered<AddPurchaseOrder>()) {
    sl.registerLazySingleton(() => AddPurchaseOrder(sl()));
  }
  if (!sl.isRegistered<GetPartyTransactions>()) {
    sl.registerLazySingleton(() => GetPartyTransactions(sl()));
  }

  // Repository
  if (!sl.isRegistered<InventoryRepository>()) {
    sl.registerLazySingleton<InventoryRepository>(
      () => InventoryRepositoryImpl(remoteDataSource: sl()),
    );
  }

  // Data sources
  if (!sl.isRegistered<InventoryRemoteDataSource>()) {
    sl.registerLazySingleton<InventoryRemoteDataSource>(
      () => InventoryRemoteDataSourceImpl(firestore: sl()),
    );
  }

  // Features - Profile & Reports
  // Cubit
  if (!sl.isRegistered<ReportsCubit>()) {
    sl.registerFactory(
      () => ReportsCubit(
        getShopProfile: sl(),
        getSalesSummary: sl(),
        getPurchaseSummary: sl(),
      ),
    );
  }

  // Use cases
  if (!sl.isRegistered<GetShopProfile>()) {
    sl.registerLazySingleton(() => GetShopProfile(sl()));
  }
  if (!sl.isRegistered<GetSalesSummary>()) {
    sl.registerLazySingleton(() => GetSalesSummary(sl()));
  }
  if (!sl.isRegistered<GetPurchaseSummary>()) {
    sl.registerLazySingleton(() => GetPurchaseSummary(sl()));
  }

  // Repository
  if (!sl.isRegistered<ReportsRepository>()) {
    sl.registerLazySingleton<ReportsRepository>(
      () => ReportsRepositoryImpl(remoteDataSource: sl()),
    );
  }

  // Data sources
  if (!sl.isRegistered<ReportsRemoteDataSource>()) {
    sl.registerLazySingleton<ReportsRemoteDataSource>(
      () => ReportsRemoteDataSourceImpl(firestore: sl()),
    );
  }

  // Features - Invoicing

  //Service

  if (!sl.isRegistered<PdfGenerator>()) {
    sl.registerLazySingleton(() => PdfGenerator());
  }
  // Cubit
  if (!sl.isRegistered<InvoiceCubit>()) {
    sl.registerFactory(
      () => InvoiceCubit(
        createInvoice: sl(),
        getInvoices: sl(),
        uploadInvoice: sl(),
        pdfGenerator: sl(),
        tenantId: sl(),
      ),
    );
  }

  // Use cases
  if (!sl.isRegistered<CreateInvoice>()) {
    sl.registerLazySingleton(() => CreateInvoice(sl()));
  }
  if (!sl.isRegistered<GetInvoices>()) {
    sl.registerLazySingleton(() => GetInvoices(sl()));
  }
  if (!sl.isRegistered<UploadInvoice>()) {
    sl.registerLazySingleton(() => UploadInvoice(repository: sl()));
  }

  // Repository
  if (!sl.isRegistered<InvoiceRepository>()) {
    sl.registerLazySingleton<InvoiceRepository>(
      () => InvoiceRepositoryImpl(remoteDataSource: sl()),
    );
  }

  // Data sources
  if (!sl.isRegistered<InvoiceRemoteDataSource>()) {
    sl.registerLazySingleton<InvoiceRemoteDataSource>(
      () => InvoiceRemoteDataSourceImpl(firestore: sl(), storage: sl()),
    );
  }
}
