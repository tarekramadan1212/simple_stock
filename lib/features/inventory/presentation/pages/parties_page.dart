import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../shared/state_management/bloc_status.dart';
import '../../domain/entities/party.dart';
import '../bloc/inventory_cubit.dart';
import '../bloc/inventory_state.dart';
import 'party_transactions_page.dart';

class PartiesPage extends StatelessWidget {

  const PartiesPage({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<InventoryCubit>()..fetchParties(),
      child: const _PartiesView(),
    );
  }
}

class _PartiesView extends StatefulWidget {
  const _PartiesView();

  @override
  State<_PartiesView> createState() => _PartiesViewState();
}

class _PartiesViewState extends State<_PartiesView> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedTypeFilter = 'ALL';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showAddEditPartyDialog(BuildContext context, {Party? party}) {
    final cubit = context.read<InventoryCubit>();
    final nameController = TextEditingController(text: party?.name ?? '');
    final phoneController = TextEditingController(text: party?.phone ?? '');
    final addressController = TextEditingController(text: party?.address ?? '');
    String selectedType = party?.type ?? 'SUPPLIER';

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setStateDialog) => AlertDialog(
          title: Text(party == null ? 'Add New Party' : 'Edit Party'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: nameController,
                  //go next when enter is pressed
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Party Name *',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: phoneController,
                  textInputAction: TextInputAction.next,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Phone Number',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: addressController,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    labelText: 'Address',
                    prefixIcon: Icon(Icons.location_on_outlined),
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: selectedType,
                  decoration: const InputDecoration(
                    labelText: 'Party Type',
                    prefixIcon: Icon(Icons.category_outlined),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'SUPPLIER', child: Text('Supplier')),
                    DropdownMenuItem(value: 'CUSTOMER', child: Text('Customer')),
                    DropdownMenuItem(value: 'BOTH', child: Text('Both (Supplier & Customer)')),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      setStateDialog(() => selectedType = val);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final name = nameController.text.trim();
                if (name.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please enter party name')),
                  );
                  return;
                }

                final newParty = Party(
                  id: party?.id ?? '',
                  name: name,
                  phone: phoneController.text.trim().isEmpty ? null : phoneController.text.trim(),
                  type: selectedType,
                  address: addressController.text.trim().isEmpty ? null : addressController.text.trim(),
                );

                cubit.saveParty(newParty);
                Navigator.pop(dialogContext);
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<InventoryCubit, InventoryCubitState>(
      listener: (context, state) {
        if (state.message.isNotEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: state.savePartyStatus == BlocStatus.error
                  ? AppColors.error
                  : Colors.green,
            ),
          );
        }
      },
      builder: (context, state) {
        final query = _searchController.text.trim().toLowerCase();
        
        List<Party> filteredParties = state.parties.where((p) {
          final matchesQuery = query.isEmpty ||
              p.name.toLowerCase().contains(query) ||
              (p.phone != null && p.phone!.contains(query));
          
          final matchesType = _selectedTypeFilter == 'ALL' ||
              p.type.toUpperCase() == _selectedTypeFilter ||
              p.type.toUpperCase() == 'BOTH';

          return matchesQuery && matchesType;
        }).toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Parties (Suppliers & Customers)'),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _showAddEditPartyDialog(context),
            backgroundColor: AppColors.primary,
            icon: const Icon(Icons.add, color: Colors.white),
            label: const Text('Add Party', style: TextStyle(color: Colors.white)),
          ),
          body: Column(
            children: [
              // Search & Filter Header
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    TextField(
                      controller: _searchController,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        hintText: 'Search parties by name or phone...',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() {});
                                },
                              )
                            : null,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: Colors.grey.shade100,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: ['ALL', 'SUPPLIER', 'CUSTOMER', 'BOTH'].map((type) {
                          final isSelected = _selectedTypeFilter == type;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: ChoiceChip(
                              label: Text(type == 'ALL' ? 'All Parties' : type[0] + type.substring(1).toLowerCase()),
                              selected: isSelected,
                              selectedColor: AppColors.primary.withValues(alpha: 0.2),
                              labelStyle: TextStyle(
                                color: isSelected ? AppColors.primary : AppColors.textPrimary,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              ),
                              onSelected: (_) {
                                setState(() => _selectedTypeFilter = type);
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),

              // Parties List
              Expanded(
                child: state.getPartiesStatus == BlocStatus.loading && state.parties.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : filteredParties.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.people_outline, size: 64, color: Colors.grey.shade400),
                                const SizedBox(height: 16),
                                Text(
                                  'No parties found',
                                  style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            itemCount: filteredParties.length,
                            itemBuilder: (context, index) {
                              final party = filteredParties[index];
                              Color badgeColor;
                              switch (party.type.toUpperCase()) {
                                case 'CUSTOMER':
                                  badgeColor = Colors.blue;
                                  break;
                                case 'BOTH':
                                  badgeColor = Colors.purple;
                                  break;
                                default:
                                  badgeColor = AppColors.accent;
                              }

                              return Card(
                                elevation: 1,
                                margin: const EdgeInsets.only(bottom: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.all(16),
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => PartyTransactionsPage(party: party),
                                      ),
                                    );
                                  },
                                  leading: CircleAvatar(
                                    backgroundColor: badgeColor.withValues(alpha: 0.15),
                                    child: Icon(
                                      party.type.toUpperCase() == 'CUSTOMER'
                                          ? Icons.person_outline
                                          : Icons.local_shipping_outlined,
                                      color: badgeColor,
                                    ),
                                  ),
                                  title: Text(
                                    party.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const SizedBox(height: 4),
                                      if (party.phone != null && party.phone!.isNotEmpty) ...[
                                        Row(
                                          children: [
                                            const Icon(Icons.phone, size: 14, color: AppColors.textSecondary),
                                            const SizedBox(width: 4),
                                            Text(party.phone!, style: const TextStyle(color: AppColors.textSecondary)),
                                          ],
                                        ),
                                        const SizedBox(height: 2),
                                      ],
                                      if (party.address != null && party.address!.isNotEmpty) ...[
                                        Row(
                                          children: [
                                            const Icon(Icons.location_on, size: 14, color: AppColors.textSecondary),
                                            const SizedBox(width: 4),
                                            Expanded(
                                              child: Text(
                                                party.address!,
                                                style: const TextStyle(color: AppColors.textSecondary),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ],
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.edit_outlined, size: 20, color: AppColors.primary),
                                        tooltip: 'Edit Party',
                                        onPressed: () => _showAddEditPartyDialog(context, party: party),
                                      ),
                                      Chip(
                                        label: Text(
                                          party.type,
                                          style: TextStyle(
                                            color: badgeColor,
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        backgroundColor: badgeColor.withValues(alpha: 0.1),
                                        padding: EdgeInsets.zero,
                                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
              ),
            ],
          ),
        );
      },
    );
  }
}
