import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../auth_license/presentation/bloc/auth_bloc.dart';
import '../../../auth_license/presentation/bloc/auth_state.dart';
import '../../../auth_license/presentation/pages/login_page.dart';
import '../../../inventory/presentation/pages/purchase_entry_page.dart';
import '../../../inventory/presentation/pages/stock_search_page.dart';
import '../../../inventory/presentation/pages/parties_page.dart';
import '../../../invoicing/presentation/pages/create_invoice_page.dart';
import '../../../invoicing/presentation/pages/sales_page.dart';
import '../../../profile_reports/presentation/pages/shop_profile_reports_page.dart';

class HomePage extends StatelessWidget {
  final String? tenantId;
  final String? shopName;

  const HomePage({
    super.key,
    this.tenantId,
    this.shopName,
  });

  Future<void> _onLogoutPressed(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Log Out'),
        content: const Text('Are you sure you want to log out of your shop session?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      await FirebaseAuth.instance.signOut();
      if (!context.mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final initialTenantId = tenantId ?? FirebaseAuth.instance.currentUser?.uid ?? '';
    final initialDisplayName = (shopName != null && shopName!.isNotEmpty) ? shopName! : 'Shop Owner';

    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        String displayName = initialDisplayName;
        String activeTenantId = initialTenantId;

        if (state is AuthenticatedState) {
          displayName = state.shopProfile.shopName;
          activeTenantId = state.shopProfile.tenantId;
        }

        return Scaffold(
          appBar: AppBar(
            title: Row(
              children: [
                const Icon(Icons.storefront, size: 24),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    displayName,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.logout),
                tooltip: 'Log Out',
                onPressed: () => _onLogoutPressed(context),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header Banner
                Card(
                  elevation: 3,
                  color: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.store_outlined,
                                color: Colors.white,
                                size: 32,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Welcome Back,',
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.8),
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    displayName,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Manage inventory, purchases, digital invoices & sales summary from your dashboard.',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                Text(
                  'Quick Modules',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 12),

                // Grid of Modules
                GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: 1.1,
                  children: [
                    _buildDashboardTile(
                      context,
                      title: 'Stock',
                      subtitle: 'Search & manage stock',
                      icon: Icons.inventory_2_outlined,
                      color: AppColors.primary,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => StockSearchPage(
                              tenantId: activeTenantId,
                            ),
                          ),
                        );
                      },
                    ),
                    _buildDashboardTile(
                      context,
                      title: 'Stock Purchase',
                      subtitle: 'Record supplier purchases',
                      icon: Icons.add_shopping_cart_outlined,
                      color: AppColors.accent,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => PurchaseEntryPage(),
                          ),
                        );
                      },
                    ),
                    _buildDashboardTile(
                      context,
                      title: 'Parties',
                      subtitle: 'Manage suppliers & customers',
                      icon: Icons.people_outline,
                      color: const Color(0xFF8F5E15),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => PartiesPage(),
                          ),
                        );
                      },
                    ),
                    _buildDashboardTile(
                      context,
                      title: 'Create Invoice',
                      subtitle: 'Generate & share bill',
                      icon: Icons.receipt_long_outlined,
                      color: const Color(0xFF2B5B84),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const CreateInvoicePage(),
                          ),
                        );
                      },
                    ),
                    _buildDashboardTile(
                      context,
                      title: 'Sales',
                      subtitle: 'View sales in selected period',
                      icon: Icons.analytics_outlined,
                      color: const Color(0xFF1B6535),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SalesPage(),
                          ),
                        );
                      },
                    ),
                    _buildDashboardTile(
                      context,
                      title: 'Shop Reports',
                      subtitle: 'Sales & purchase summary',
                      icon: Icons.bar_chart_outlined,
                      color: const Color(0xFF6B4E71),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ShopProfileReportsPage(
                              tenantId: activeTenantId,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDashboardTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
