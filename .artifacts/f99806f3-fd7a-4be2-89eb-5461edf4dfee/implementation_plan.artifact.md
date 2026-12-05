# Optimization Plan: Local In-Memory Search for Inventory

Refactor the inventory search mechanism so that stock items are fetched from Firestore **once** upon opening the page (or refreshing), and subsequent search queries filter the list **locally in memory**, eliminating unnecessary Firestore reads on every keystroke.

## Proposed Changes

### 1. [MODIFY] [inventory_remote_data_source.dart](file:///C:/simple_stock/lib/features/inventory/data/datasources/inventory_remote_data_source.dart)
- Remove the server-side query filtering from `getStockItems`. Simply fetch all documents, sort them alphabetically by name, and return the full list.

### 2. [MODIFY] [inventory_repository.dart](file:///C:/simple_stock/lib/features/inventory/domain/repositories/inventory_repository.dart) & [inventory_repository_impl.dart](file:///C:/simple_stock/lib/features/inventory/data/repositories/inventory_repository_impl.dart)
- Clean up `getStockItems` signature/implementation to fetch all stock items for the tenant without requiring a query parameter on every network request.

### 3. [MODIFY] [inventory_cubit.dart](file:///C:/simple_stock/lib/features/inventory/presentation/bloc/inventory_cubit.dart)
- Maintain a private `_allStockItems` list in `InventoryCubit`.
- In `fetchStockItems(tenantId)`:
  - Fetch all items once from the repository.
  - Store them in `_allStockItems`.
  - Emit `StockItemsLoaded` filtered by the current query (if any).
- Add `filterStockItems(String query)` method:
  - Instantly filter `_allStockItems` in memory without calling the repository/Firestore.
  - Emit `StockItemsLoaded` with the filtered results.

### 4. [MODIFY] [stock_search_page.dart](file:///C:/simple_stock/lib/features/inventory/presentation/pages/stock_search_page.dart)
- In the search `TextField` `onChanged`, call `context.read<InventoryCubit>().filterStockItems(val)` instead of `_loadItems()`.
- Keep `_loadItems()` for `initState`, `RefreshIndicator`, and after saving items or submitting purchase orders.

## Verification Plan

1. **Build & Test**: Run flutter analyze / build to ensure no compilation errors.
2. **Behavioral Check**:
   - Opening the search page loads items from Firestore once.
   - Typing in the search bar instantly filters the list locally without network activity.
   - Pull-to-refresh or adding/purchasing items correctly re-fetches and updates the master list.
