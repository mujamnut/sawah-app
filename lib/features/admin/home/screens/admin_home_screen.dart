import 'package:flutter/material.dart';
import '../../../../services/supabase_service.dart';
import '../../../../screens/login_screen.dart';
import '../../user_management/screens/user_management_screen.dart';
import '../../field_management/screens/field_manager_screen.dart';
import '../../reports/screens/admin_report_screen.dart';
import '../../operations/screens/admin_operations_screen.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    print('AdminHomeScreen initialized');
  }

  late final List<Widget> _pages = [
    const _AdminDashboardPage(),
    const _AdminUsersPage(),
    const _AdminReportsPage(),
    const _AdminInventoryPage(),
    const _AdminSettingsPage(),
  ];

  void _onTap(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SafeArea(
        child: IndexedStack(index: _selectedIndex, children: _pages),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onTap,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.green[700],
        unselectedItemColor: Colors.grey[600],
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.group_outlined),
            label: 'Users',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart_outlined),
            label: 'Reports',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.agriculture_outlined),
            label: 'Field',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.playlist_add_check_circle_outlined),
            label: 'Operations',
          ),
        ],
      ),
    );
  }
}

class _AdminDashboardPage extends StatelessWidget {
  const _AdminDashboardPage();
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top-right small logout button
          Row(
            children: [
              const Spacer(),
              IconButton(
                tooltip: 'Sign out',
                icon: const Icon(Icons.logout, color: Colors.black54),
                onPressed: () async {
                  try {
                    await SupabaseService.signOut();
                  } finally {
                    // ignore: use_build_context_synchronously
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                      (route) => false,
                    );
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Admin Dashboard',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 16),
          Builder(
            builder: (context) {
              final email = SupabaseService.currentUser?.email ?? 'Admin';
              return Text(
                'Welcome, $email!',
                style: const TextStyle(fontSize: 16),
              );
            },
          ),
          const SizedBox(height: 32),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Quick Stats',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _StatItem('Total Users', '124'),
                      _StatItem('Active Fields', '86'),
                      _StatItem('Staff', '12'),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}

class _AdminUsersPage extends StatelessWidget {
  const _AdminUsersPage();
  @override
  Widget build(BuildContext context) {
    return const UserManagementScreen();
  }
}

class _AdminReportsPage extends StatelessWidget {
  const _AdminReportsPage();
  @override
  Widget build(BuildContext context) {
    return const AdminReportScreen();
  }
}

class _AdminInventoryPage extends StatelessWidget {
  const _AdminInventoryPage();
  @override
  Widget build(BuildContext context) {
    return const FieldManagerScreen();
  }
}

class _AdminSettingsPage extends StatelessWidget {
  const _AdminSettingsPage();
  @override
  Widget build(BuildContext context) {
    return const AdminOperationsScreen();
  }
}
