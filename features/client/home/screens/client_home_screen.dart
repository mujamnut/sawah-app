import 'package:flutter/material.dart';
import 'package:sawah_app/services/repositories.dart';
import 'package:sawah_app/services/supabase_service.dart';
import 'package:sawah_app/models/sawah.dart';
import 'package:sawah_app/models/task.dart';
import 'package:sawah_app/screens/login_screen.dart';
import '../../gallery/screens/gallery_screen.dart';
import '../../shop/screens/shop_screen.dart';
import '../../history/screens/history_screen.dart';

class ClientHomeScreen extends StatefulWidget {
  const ClientHomeScreen({super.key});

  @override
  State<ClientHomeScreen> createState() => _ClientHomeScreenState();
}

class _ClientHomeScreenState extends State<ClientHomeScreen> {
  int _selectedIndex = 0;

  final SawahRepository _sawahRepository = SawahRepository();
  final TasksRepository _tasksRepository = TasksRepository();

  bool _isLoading = true;
  String? _loadError;
  List<Sawah> _mySawah = const [];
  List<TaskModel> _myUpcomingTasks = const [];

  // Screens will be built dynamically in build() so Home tab can receive data

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _loadHomeData();
  }

  Future<void> _loadHomeData() async {
    final String? userId = SupabaseService.currentUser?.id;
    if (userId == null) {
      setState(() {
        _isLoading = false;
        _loadError = 'Sesi pengguna tidak ditemui. Sila log masuk semula.';
      });
      return;
    }

    try {
      setState(() {
        _isLoading = true;
        _loadError = null;
      });
      final results = await Future.wait([
        _sawahRepository.listByUser(userId),
        _tasksRepository.upcomingForUser(userId),
      ]);
      setState(() {
        _mySawah = results[0] as List<Sawah>;
        _myUpcomingTasks = results[1] as List<TaskModel>;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _loadError = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      HomeContent(
        isLoading: _isLoading,
        loadError: _loadError,
        sawah: _mySawah,
        tasks: _myUpcomingTasks,
      ),
      const GalleryScreen(),
      const ShopScreen(),
      const HistoryScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: IndexedStack(index: _selectedIndex, children: pages),
      bottomNavigationBar: _buildBottomNavigation(),
    );
  }

  Widget _buildBottomNavigation() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 3,
            offset: const Offset(0, -1),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: Colors.green,
        unselectedItemColor: Colors.grey[600],
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
        unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
            icon: Icon(Icons.photo_library),
            label: 'Gallery',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_bag),
            label: 'Shop',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'History'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

// Home Content Widget
class HomeContent extends StatelessWidget {
  final bool isLoading;
  final String? loadError;
  final List<Sawah> sawah;
  final List<TaskModel> tasks;

  const HomeContent({
    super.key,
    required this.isLoading,
    required this.loadError,
    required this.sawah,
    required this.tasks,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          // Header
          _buildHeader(),

          // Main Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Summary Cards
                  _buildSummaryCards(),

                  const SizedBox(height: 24),

                  // My Plots Section
                  _buildMyPlotsSection(),

                  const SizedBox(height: 24),

                  // Next Schedule Section
                  _buildNextScheduleSection(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Home',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ),
          IconButton(
            onPressed: () {
              // Handle notifications
            },
            icon: Icon(
              Icons.notifications_outlined,
              color: Colors.grey[600],
              size: 28,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCards() {
    if (isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: CircularProgressIndicator(),
        ),
      );
    }
    if (loadError != null) {
      return Padding(
        padding: const EdgeInsets.all(16.0),
        child: Text(loadError!, style: const TextStyle(color: Colors.red)),
      );
    }
    final int totalPlots = sawah.length;
    final int activePlots = sawah.where((s) => s.disewakan).length;
    final int scheduledServices = tasks.length;
    return Row(
      children: [
        Expanded(
          child: _buildSummaryCard(
            title: 'Total Plots',
            value: '$totalPlots',
            icon: Icons.landscape,
            color: Colors.blue,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildSummaryCard(
            title: 'Active Plots',
            value: '$activePlots',
            icon: Icons.check_circle,
            color: Colors.green,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildSummaryCard(
            title: 'Scheduled Services',
            value: '$scheduledServices',
            icon: Icons.schedule,
            color: Colors.orange,
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 4),
          Text(title, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
        ],
      ),
    );
  }

  Widget _buildMyPlotsSection() {
    final List<Sawah> plots = sawah;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'My Plots',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 16),
        if (isLoading)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: CircularProgressIndicator(),
            ),
          ),
        if (!isLoading && plots.isEmpty)
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              'Tiada plot ditemui',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ),
        if (!isLoading && plots.isNotEmpty)
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.85,
            ),
            itemCount: plots.length.clamp(0, 4),
            itemBuilder: (context, index) {
              return _buildPlotCardFromModel(plots[index]);
            },
          ),
      ],
    );
  }

  Widget _buildPlotCardFromModel(Sawah plot) {
    final Color placeholderColor = Colors.green[100]!;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Field Image Placeholder
          Container(
            height: 100,
            decoration: BoxDecoration(
              color: placeholderColor,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Center(
              child: Icon(Icons.landscape, size: 40, color: Colors.green[700]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  plot.nama,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Location: ${plot.lokasi}',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
                const SizedBox(height: 2),
                Text(
                  plot.disewakan
                      ? 'Status: Disewakan'
                      : 'Status: Tidak disewakan',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNextScheduleSection() {
    final List<TaskModel> t = tasks;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Next Schedule',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 16),
        if (isLoading) const Center(child: CircularProgressIndicator()),
        if (!isLoading && t.isEmpty)
          Text(
            'Tiada jadual akan datang',
            style: TextStyle(color: Colors.grey[600]),
          ),
        if (!isLoading && t.isNotEmpty) ...[
          ...t
              .take(2)
              .map(
                (tt) => Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: _buildScheduleItem(
                    icon: Icons.event_note,
                    task: tt.taskType ?? 'Task',
                    field: tt.description ?? '-',
                    dueDate: tt.scheduledDate != null
                        ? _formatDate(tt.scheduledDate!)
                        : '-',
                    color: Colors.blue,
                  ),
                ),
              ),
        ],
      ],
    );
  }

  Widget _buildScheduleItem({
    required IconData icon,
    required String task,
    required String field,
    required String dueDate,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8.0),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Task: $task',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  field,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              dueDate,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Colors.orange[700],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime d) {
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }
}

// Placeholder screens for other tabs
class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: Text('Map Screen - Coming Soon')),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Spacer(),
                  const Text(
                    'Profile',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(
                      Icons.logout,
                      size: 24,
                      color: Colors.black54,
                    ),
                    onPressed: () async {
                      try {
                        await SupabaseService.signOut();
                      } finally {
                        // Navigate to login and clear stack
                        // ignore: use_build_context_synchronously
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(
                            builder: (_) => const LoginScreen(),
                          ),
                          (route) => false,
                        );
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Avatar
              CircleAvatar(
                radius: 56,
                backgroundColor: Colors.green[100],
                backgroundImage: AssetImage(
                  'assets/images/avatar_placeholder.png',
                ), // Ganti dengan asset sebenar jika ada
                child: Container(),
              ),
              const SizedBox(height: 16),
              // Nama
              const Text(
                'Ethan Carter',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Core Activity Indicator: 85',
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.green[700],
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 32),
              // Sign out button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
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
                  icon: const Icon(Icons.logout),
                  label: const Text('Sign Out'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red[50],
                    foregroundColor: Colors.red[700],
                    elevation: 0,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Service Center
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Service Center',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _buildServiceTile(Icons.shield_outlined, 'Account Support'),
              _buildServiceTile(Icons.help_outline, 'FAQs'),
              _buildServiceTile(Icons.campaign_outlined, 'Feedback'),
              _buildServiceTile(Icons.chat_bubble_outline, 'Online Support'),
              _buildServiceTile(Icons.email_outlined, 'Email Support'),
              const SizedBox(height: 32),
              // Education
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Education',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _buildServiceTile(
                Icons.check_circle_outline,
                'Completed Courses',
              ),
              _buildServiceTile(
                Icons.calendar_today_outlined,
                'Upcoming Sessions',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildServiceTile(IconData icon, String label) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.green[50],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.green[700], size: 24),
          ),
          const SizedBox(width: 16),
          Text(
            label,
            style: const TextStyle(fontSize: 16, color: Colors.black87),
          ),
        ],
      ),
    );
  }
}
