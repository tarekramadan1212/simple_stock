import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../auth_license/domain/entities/shop_profile.dart';
import '../../../auth_license/presentation/bloc/auth_bloc.dart';
import '../../../auth_license/presentation/bloc/auth_state.dart';
import '../../../inventory/domain/entities/stock_item.dart';
import '../../../inventory/presentation/bloc/inventory_cubit.dart';
import '../../../inventory/presentation/bloc/inventory_state.dart';
import '../../domain/entities/invoice.dart';
import '../../domain/entities/invoice_item.dart';
import '../bloc/invoice_cubit.dart';
import '../bloc/invoice_state.dart';
import '../components/add_invoice_item_dialog.dart';
import '../components/customer_info_section.dart';
import '../components/invoice_items_section.dart';
import '../components/invoice_summary_section.dart';


class CreateInvoicePage extends StatefulWidget {
  final String? tenantId;

  const CreateInvoicePage({super.key, this.tenantId});

  @override
  State<CreateInvoicePage> createState() => _CreateInvoicePageState();
}

class _CreateInvoicePageState extends State<CreateInvoicePage> {
  final _formKey = GlobalKey<FormState>();

  final _customerNameController = TextEditingController();
  final _customerPhoneController = TextEditingController();
  final _partyTaxIdController = TextEditingController();

  late String _activeTenantId;
  late ShopProfile _shopProfile;

  String _selectedCountryCode = '+973';
  bool _isTaxInvoice = false;
  List<StockItem> _availableStock = [];
  final List<InvoiceItem> _invoiceItems = [];

  @override
  void initState() {
    super.initState();
    _activeTenantId = widget.tenantId ?? FirebaseAuth.instance.currentUser?.uid ?? '';
    _fetchStockData();
  }

  @override
  void dispose() {
    _customerNameController.dispose();
    _customerPhoneController.dispose();
    _partyTaxIdController.dispose();
    super.dispose();
  }

  void _fetchStockData() {
    if (_activeTenantId.isNotEmpty) {
      context.read<InventoryCubit>().fetchStockItems(_activeTenantId);
    }
  }

  double get _subtotal => _invoiceItems.fold(0.0, (sum, item) => sum + item.itemSubtotal);
  double get _totalTax => _invoiceItems.fold(0.0, (sum, item) => sum + item.itemTax);
  double get _totalAmount => _subtotal + _totalTax;

  Future<void> _addItemHandler() async {
    final newItem = await showAddInvoiceItemDialog(
      context: context,
      availableStock: _availableStock,
    );
    if (newItem != null) {
      setState(() {
        _invoiceItems.add(newItem);
      });
    }
  }

  void _onGenerateInvoicePressed({bool shareWhatsApp = false}) {
    if (_invoiceItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add at least one item to the invoice.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (_formKey.currentState?.validate() ?? false) {
      final now = DateTime.now();
      final suffix = now.millisecondsSinceEpoch.toString().substring(7);

      final phoneInput = _customerPhoneController.text.trim();
      String fullCustomerPhone = phoneInput;

      if (phoneInput.isNotEmpty) {
        if (phoneInput.startsWith('+')) {
          fullCustomerPhone = phoneInput;
        } else {
          final numberDigits = phoneInput.startsWith('0')
              ? phoneInput.substring(1)
              : phoneInput;
          fullCustomerPhone = '$_selectedCountryCode $numberDigits';
        }
      }

      final invoice = Invoice(
        id: '',
        invoiceNumber: 'INV-$suffix',
        customerName: _customerNameController.text.trim().isEmpty
            ? null
            : _customerNameController.text.trim(),
        customerPhone: fullCustomerPhone,
        partyTaxId: _partyTaxIdController.text.trim().isEmpty
            ? null
            : _partyTaxIdController.text.trim(),
        isTaxInvoice: _isTaxInvoice,
        items: List.from(_invoiceItems),
        totalAmount: _totalAmount,
        createdAt: now,
      );

      context.read<InvoiceCubit>().submitAndShareInvoice(
        tenantId: _activeTenantId,
        invoice: invoice,
        shopProfile: _shopProfile,
        launchWhatsApp: shareWhatsApp,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    if (authState is AuthenticatedState) {
      _shopProfile = authState.shopProfile;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Digital Invoice'),
      ),
      body: MultiBlocListener(
        listeners: [
          BlocListener<InventoryCubit, InventoryState>(
            listener: (context, state) {
              if (state is StockItemsLoaded) {
                setState(() {
                  _availableStock = state.items;
                });
              }
            },
          ),
          BlocListener<InvoiceCubit, InvoiceState>(
            listener: (context, state) {
              if (state is InvoiceCreatedSuccess) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Invoice ${state.invoice.invoiceNumber} created successfully!'),
                    backgroundColor: AppColors.accent,
                  ),
                );
                Navigator.pop(context, true);
              } else if (state is InvoiceError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: AppColors.error,
                  ),
                );
              }
            },
          ),
        ],
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header Banner
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.receipt_long, color: AppColors.primary, size: 28),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Invoice & Digital Sharing',
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Generate professional PDF invoices and share directly with customers via WhatsApp.',
                          style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Customer Information Section
                CustomerInfoSection(
                  nameController: _customerNameController,
                  phoneController: _customerPhoneController,
                  taxIdController: _partyTaxIdController,
                  isTaxInvoice: _isTaxInvoice,
                  onTaxInvoiceChanged: (val) => setState(() => _isTaxInvoice = val),
                  selectedCountryCode: _selectedCountryCode,
                  onCountryCodeChanged: (code) => setState(() => _selectedCountryCode = code),
                ),
                const SizedBox(height: 16),

                // Selected Items Section
                InvoiceItemsSection(
                  invoiceItems: _invoiceItems,
                  onAddItemPressed: _addItemHandler,
                  onDeleteItem: (index) => setState(() => _invoiceItems.removeAt(index)),
                ),
                const SizedBox(height: 16),

                // Total Calculation Summary Card
                InvoiceSummarySection(
                  subtotal: _subtotal,
                  totalTax: _totalTax,
                  totalAmount: _totalAmount,
                ),
                const SizedBox(height: 24),

                // Submit Buttons
                BlocBuilder<InvoiceCubit, InvoiceState>(
                  builder: (context, state) {
                    if (state is InvoiceLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () => _onGenerateInvoicePressed(shareWhatsApp: true),
                          icon: const Icon(Icons.share),
                          label: const Text('Generate & Share via WhatsApp'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.accent,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: () => _onGenerateInvoicePressed(shareWhatsApp: false),
                          icon: const Icon(Icons.picture_as_pdf_outlined),
                          label: const Text('Generate PDF Invoice Only'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}