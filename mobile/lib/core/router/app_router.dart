import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/pages/mfa_verify_page.dart';
import '../../features/dashboard/presentation/pages/dashboard_page.dart';
import '../../features/inventory/presentation/pages/asset_list_page.dart';
import '../../features/inventory/presentation/pages/asset_detail_page.dart';
import '../../features/inventory/presentation/pages/add_asset_page.dart';
import '../../features/borrow/presentation/pages/borrow_request_page.dart';
import '../../features/borrow/presentation/pages/approval_queue_page.dart';
import '../../features/qr/presentation/pages/qr_scanner_page.dart';
import '../../features/qr/presentation/pages/qr_generator_page.dart';
import '../../features/chemicals/presentation/pages/chemical_list_page.dart';
import '../../features/chemicals/presentation/pages/chemical_detail_page.dart';
import '../../features/maintenance/presentation/pages/maintenance_list_page.dart';
import '../../features/maintenance/presentation/pages/maintenance_schedule_page.dart';
import '../../features/damage/presentation/pages/damage_report_page.dart';
import '../../features/notifications/presentation/pages/notifications_page.dart';
import '../../features/reports/presentation/pages/reports_page.dart';
import '../../features/analytics/presentation/pages/analytics_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/login',
    routes: [
      // Auth routes
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: '/mfa-verify',
        name: 'mfa-verify',
        builder: (context, state) => const MfaVerifyPage(),
      ),
      
      // Main app shell
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: '/dashboard',
            name: 'dashboard',
            builder: (context, state) => const DashboardPage(),
          ),
          
          // Inventory routes
          GoRoute(
            path: '/inventory',
            name: 'inventory',
            builder: (context, state) => const AssetListPage(),
          ),
          GoRoute(
            path: '/inventory/:id',
            name: 'asset-detail',
            builder: (context, state) {
              final id = state.pathParameters['id']!;
              return AssetDetailPage(assetId: id);
            },
          ),
          GoRoute(
            path: '/inventory/add',
            name: 'add-asset',
            builder: (context, state) => const AddAssetPage(),
          ),
          
          // Borrow routes
          GoRoute(
            path: '/borrow',
            name: 'borrow',
            builder: (context, state) {
              // Query parameters are accessible via state.uri.queryParameters
              return const BorrowRequestPage();
            },
          ),
          GoRoute(
            path: '/borrow/approvals',
            name: 'approval-queue',
            builder: (context, state) => const ApprovalQueuePage(),
          ),
          
          // QR routes
          GoRoute(
            path: '/qr/scanner',
            name: 'qr-scanner',
            builder: (context, state) => const QrScannerPage(),
          ),
          GoRoute(
            path: '/qr/generator/:id',
            name: 'qr-generator',
            builder: (context, state) {
              final id = state.pathParameters['id']!;
              return QrGeneratorPage(assetId: id);
            },
          ),
          
          // Chemicals routes
          GoRoute(
            path: '/chemicals',
            name: 'chemicals',
            builder: (context, state) => const ChemicalListPage(),
          ),
          GoRoute(
            path: '/chemicals/:id',
            name: 'chemical-detail',
            builder: (context, state) {
              final id = state.pathParameters['id']!;
              return ChemicalDetailPage(chemicalId: id);
            },
          ),
          
          // Maintenance routes
          GoRoute(
            path: '/maintenance',
            name: 'maintenance',
            builder: (context, state) => const MaintenanceListPage(),
          ),
          GoRoute(
            path: '/maintenance/schedule',
            name: 'maintenance-schedule',
            builder: (context, state) => const MaintenanceSchedulePage(),
          ),
          
          // Damage routes
          GoRoute(
            path: '/damage',
            name: 'damage',
            builder: (context, state) => const DamageReportPage(),
          ),
          
          // Notifications
          GoRoute(
            path: '/notifications',
            name: 'notifications',
            builder: (context, state) => const NotificationsPage(),
          ),
          
          // Reports
          GoRoute(
            path: '/reports',
            name: 'reports',
            builder: (context, state) => const ReportsPage(),
          ),
          
          // Analytics
          GoRoute(
            path: '/analytics',
            name: 'analytics',
            builder: (context, state) => const AnalyticsPage(),
          ),
          
          // Settings
          GoRoute(
            path: '/settings',
            name: 'settings',
            builder: (context, state) => const SettingsPage(),
          ),
          
          // Profile
          GoRoute(
            path: '/profile',
            name: 'profile',
            builder: (context, state) => const ProfilePage(),
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Error: ${state.error}'),
      ),
    ),
  );
});

class MainShell extends StatelessWidget {
  final Widget child;

  const MainShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _calculateSelectedIndex(context),
        onDestinationSelected: (index) => _onItemTapped(index, context),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'Inventory',
          ),
          NavigationDestination(
            icon: Icon(Icons.qr_code_scanner),
            label: 'Scan',
          ),
          NavigationDestination(
            icon: Icon(Icons.notifications_outlined),
            selectedIcon: Icon(Icons.notifications),
            label: 'Notifications',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  int _calculateSelectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    if (location.startsWith('/dashboard')) return 0;
    if (location.startsWith('/inventory')) return 1;
    if (location.startsWith('/qr')) return 2;
    if (location.startsWith('/notifications')) return 3;
    if (location.startsWith('/profile')) return 4;
    return 0;
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go('/dashboard');
        break;
      case 1:
        context.go('/inventory');
        break;
      case 2:
        context.go('/qr/scanner');
        break;
      case 3:
        context.go('/notifications');
        break;
      case 4:
        context.go('/profile');
        break;
    }
  }
}

