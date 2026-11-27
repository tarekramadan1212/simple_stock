# Refactoring StatefulWidget to StatelessWidget Architecture Plan

Refactor the 3 identified `StatefulWidget` classes (`SplashPage`, `HomePage`, `ShopProfileReportsPage`) into `StatelessWidget` in accordance with the project's Widget & State Boundaries rules.

## Proposed Changes

### Auth Feature
#### [MODIFY] [splash_page.dart](file:///C:/simple_stock/lib/features/auth_license/presentation/pages/splash_page.dart)
- Convert `SplashPage` from `StatefulWidget` to `StatelessWidget`.
- Trigger `CheckAuthStatusEvent()` via `BlocProvider` creation in `main.dart` or post-frame callback / constructor.

### Home Feature
#### [MODIFY] [home_page.dart](file:///C:/simple_stock/lib/features/home/presentation/pages/home_page.dart)
- Convert `HomePage` from `StatefulWidget` to `StatelessWidget`.
- Derive display name and tenant ID from `AuthBloc` state (`AuthenticatedState`) and constructor parameters.

### Profile Reports Feature
#### [MODIFY] [shop_profile_reports_page.dart](file:///C:/simple_stock/lib/features/profile_reports/presentation/pages/shop_profile_reports_page.dart)
- Convert `ShopProfileReportsPage` from `StatefulWidget` to `StatelessWidget`.
- Use `ReportsCubit` state (`ReportsLoaded`) for active date range filters (`startDate`, `endDate`).
- Trigger initial report load and date filtering via `ReportsCubit.loadReports()`.

### Main Application
#### [MODIFY] [main.dart](file:///C:/simple_stock/lib/main.dart)
- Ensure `AuthBloc` dispatches `CheckAuthStatusEvent()` upon creation (`..add(CheckAuthStatusEvent())`).

## Verification Plan

### Automated Tests
- Run `flutter test` to ensure all tests compile and pass successfully.

### Manual Verification
- Verify app launch (`SplashPage`), login/home redirection (`HomePage`), and date range filtering in reports (`ShopProfileReportsPage`).
