import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import '../../../../services/supabase_service.dart';
import '../../../../screens/login_screen.dart';

class StaffHomeScreen extends StatefulWidget {
  const StaffHomeScreen({super.key});

  @override
  State<StaffHomeScreen> createState() => _StaffHomeScreenState();
}

class _StaffHomeScreenState extends State<StaffHomeScreen> {
  int _selectedIndex = 0;

  late final List<Widget> _pages = <Widget>[
    const StaffHomeContent(),
    const StaffTasksScreen(),
    const StaffMapScreen(),
    const StaffProfileScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: IndexedStack(index: _selectedIndex, children: _pages),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: Colors.green[700],
          unselectedItemColor: Colors.grey[600],
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
          unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              label: 'Home',
            ),
            BottomNavigationBarItem(icon: Icon(Icons.list_alt), label: 'Tasks'),
            BottomNavigationBarItem(
              icon: Icon(Icons.map_outlined),
              label: 'Map',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

class StaffHomeContent extends StatefulWidget {
  const StaffHomeContent({super.key});

  @override
  State<StaffHomeContent> createState() => _StaffHomeContentState();
}

class _StaffHomeContentState extends State<StaffHomeContent> {
  String _displayName = 'Ethan';

  @override
  void initState() {
    super.initState();
    _loadUserName();
  }

  Future<void> _loadUserName() async {
    try {
      final user = SupabaseService.currentUser;
      if (user == null) return;
      final profile = await SupabaseService.fetchUserProfile(user.id);
      if (!mounted) return;
      final nameCandidate = (profile?['name'] as String?)?.trim();
      setState(() {
        _displayName = (nameCandidate != null && nameCandidate.isNotEmpty)
            ? nameCandidate
            : (user.email ?? _displayName);
      });
    } catch (_) {
      // Keep default name on failure
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Paddy Field Manager',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                  ),
                ),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.notifications_none_rounded, size: 26),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'Good morning, $_displayName',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _SummaryCard(title: 'Total Tasks', value: '12'),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _SummaryCard(title: 'Completed Tasks', value: '8'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _NextTaskCard(title: 'Watering Plot 3'),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Task List',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  _TaskItem(
                    indexLabel: 'Task 1',
                    title: 'Watering',
                    subtitle: 'Plot 3',
                    color: Colors.lightBlue[100]!,
                  ),
                  const SizedBox(height: 10),
                  _TaskItem(
                    indexLabel: 'Task 2',
                    title: 'Fertilizing',
                    subtitle: 'Plot 1',
                    color: Colors.green[100]!,
                  ),
                  const SizedBox(height: 10),
                  _TaskItem(
                    indexLabel: 'Task 3',
                    title: 'Pest Control',
                    subtitle: 'Plot 2',
                    color: Colors.orange[100]!,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _QuickIconButton(icon: Icons.flag_outlined),
                      const SizedBox(width: 12),
                      _QuickIconButton(icon: Icons.camera_alt_outlined),
                      const Spacer(),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green[200],
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                          ),
                        ),
                        onPressed: () {},
                        icon: const Icon(Icons.add),
                        label: const Text(
                          'Report Problem',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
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

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.green.withOpacity(0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              color: Colors.black.withOpacity(0.7),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

class _NextTaskCard extends StatelessWidget {
  const _NextTaskCard({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.green.withOpacity(0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Next Task',
            style: TextStyle(
              fontSize: 14,
              color: Colors.black.withOpacity(0.7),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }
}

class _TaskItem extends StatelessWidget {
  const _TaskItem({
    required this.indexLabel,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  final String indexLabel;
  final String title;
  final String subtitle;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  indexLabel,
                  style: TextStyle(
                    color: Colors.green[700],
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(color: Colors.black.withOpacity(0.6)),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 36,
                  child: OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Start'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.black,
                      side: BorderSide(color: Colors.black.withOpacity(0.15)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(22),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 120,
            height: 90,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(16),
              image: null,
            ),
            child: Icon(
              Icons.landscape_rounded,
              color: Colors.green[700],
              size: 40,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickIconButton extends StatelessWidget {
  const _QuickIconButton({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.black.withOpacity(0.1)),
      ),
      child: Icon(icon, color: Colors.black87),
    );
  }
}

class StaffTasksScreen extends StatefulWidget {
  const StaffTasksScreen({super.key});

  @override
  State<StaffTasksScreen> createState() => _StaffTasksScreenState();
}

class _StaffTasksScreenState extends State<StaffTasksScreen> {
  int _segmentIndex = 0; // 0: Pending, 1: In Progress, 2: Completed
  int _filterIndex = 0; // 0: All, 1: Today, 2: This Week

  List<_TaskItemData> get _allTasks => [
    _TaskItemData(
      title: 'Watering',
      plot: 'Plot 3',
      dueLabel: 'Today 09:30',
      status: _TaskStatus.pending,
      color: Colors.lightBlue[100]!,
    ),
    _TaskItemData(
      title: 'Fertilizing',
      plot: 'Plot 1',
      dueLabel: 'Tomorrow 08:00',
      status: _TaskStatus.inProgress,
      color: Colors.green[100]!,
    ),
    _TaskItemData(
      title: 'Pest Control',
      plot: 'Plot 2',
      dueLabel: 'Fri 16:00',
      status: _TaskStatus.completed,
      color: Colors.orange[100]!,
    ),
    _TaskItemData(
      title: 'Weeding',
      plot: 'Plot 4',
      dueLabel: 'Wed 10:00',
      status: _TaskStatus.pending,
      color: Colors.yellow[100]!,
    ),
  ];

  List<_TaskItemData> get _filteredTasks {
    final byStatus = _allTasks.where((t) {
      if (_segmentIndex == 0) return t.status == _TaskStatus.pending;
      if (_segmentIndex == 1) return t.status == _TaskStatus.inProgress;
      return t.status == _TaskStatus.completed;
    });
    // For demo, filterIndex just passes through. Real logic would filter by date
    return byStatus.toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSummaryRow(),
                    const SizedBox(height: 16),
                    _buildFilters(),
                    const SizedBox(height: 12),
                    _buildSegments(),
                    const SizedBox(height: 12),
                    ...List.generate(
                      _filteredTasks.length,
                      (index) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _TaskCard(data: _filteredTasks[index]),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('New Task'),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'Tasks',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
          ),
          IconButton(onPressed: () {}, icon: const Icon(Icons.filter_list)),
        ],
      ),
    );
  }

  Widget _buildSummaryRow() {
    int total = _allTasks.length;
    int inProgress = _allTasks
        .where((t) => t.status == _TaskStatus.inProgress)
        .length;
    int completed = _allTasks
        .where((t) => t.status == _TaskStatus.completed)
        .length;
    return Row(
      children: [
        Expanded(
          child: _SummaryChip(title: 'Total', value: '$total'),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _SummaryChip(title: 'In Progress', value: '$inProgress'),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _SummaryChip(title: 'Completed', value: '$completed'),
        ),
      ],
    );
  }

  Widget _buildFilters() {
    final labels = ['All', 'Today', 'This Week'];
    return Row(
      children: [
        for (int i = 0; i < labels.length; i++)
          Padding(
            padding: EdgeInsets.only(right: i == labels.length - 1 ? 0 : 8),
            child: ChoiceChip(
              label: Text(labels[i]),
              selected: _filterIndex == i,
              onSelected: (_) => setState(() => _filterIndex = i),
              selectedColor: Colors.green[100],
            ),
          ),
        const Spacer(),
        PopupMenuButton<String>(
          itemBuilder: (context) => const [
            PopupMenuItem(value: 'date', child: Text('Sort by date')),
            PopupMenuItem(value: 'name', child: Text('Sort by name')),
          ],
          onSelected: (_) {},
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.black.withOpacity(0.1)),
            ),
            child: const Row(
              children: [
                Icon(Icons.sort, size: 18),
                SizedBox(width: 6),
                Text('Sort'),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSegments() {
    final labels = ['Pending', 'In Progress', 'Completed'];
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black.withOpacity(0.08)),
      ),
      child: Row(
        children: List.generate(labels.length, (index) {
          final bool selected = _segmentIndex == index;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _segmentIndex = index),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: selected ? Colors.green[100] : Colors.white,
                  borderRadius: BorderRadius.horizontal(
                    left: Radius.circular(index == 0 ? 12 : 0),
                    right: Radius.circular(index == labels.length - 1 ? 12 : 0),
                  ),
                ),
                child: Text(
                  labels[index],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: selected ? Colors.green[800] : Colors.black87,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

enum _TaskStatus { pending, inProgress, completed }

class _TaskItemData {
  _TaskItemData({
    required this.title,
    required this.plot,
    required this.dueLabel,
    required this.status,
    required this.color,
  });

  final String title;
  final String plot;
  final String dueLabel;
  final _TaskStatus status;
  final Color color;
}

class _SummaryChip extends StatelessWidget {
  const _SummaryChip({required this.title, required this.value});
  final String title;
  final String value;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black.withOpacity(0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: Colors.black.withOpacity(0.6))),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({required this.data});
  final _TaskItemData data;

  @override
  Widget build(BuildContext context) {
    final Color statusColor = switch (data.status) {
      _TaskStatus.pending => Colors.orange,
      _TaskStatus.inProgress => Colors.blue,
      _TaskStatus.completed => Colors.green,
    };
    final String statusLabel = switch (data.status) {
      _TaskStatus.pending => 'Pending',
      _TaskStatus.inProgress => 'In Progress',
      _TaskStatus.completed => 'Completed',
    };
    final String buttonLabel = switch (data.status) {
      _TaskStatus.pending => 'Start',
      _TaskStatus.inProgress => 'Continue',
      _TaskStatus.completed => 'View',
    };

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 96,
            height: 80,
            decoration: BoxDecoration(
              color: data.color,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.landscape, color: Colors.green[700], size: 36),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        data.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        statusLabel,
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  data.plot,
                  style: TextStyle(color: Colors.black.withOpacity(0.6)),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Icon(
                      Icons.schedule,
                      size: 16,
                      color: Colors.black.withOpacity(0.6),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      data.dueLabel,
                      style: TextStyle(color: Colors.black.withOpacity(0.6)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: SizedBox(
                    height: 36,
                    child: ElevatedButton.icon(
                      onPressed: () {},
                      icon: Icon(
                        data.status == _TaskStatus.completed
                            ? Icons.visibility
                            : Icons.play_arrow_rounded,
                      ),
                      label: Text(buttonLabel),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(22),
                        ),
                        elevation: 0,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class StaffReportsScreen extends StatelessWidget {
  const StaffReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.white,
      body: Center(child: Text('Reports - Coming Soon')),
    );
  }
}

class StaffProfileScreen extends StatefulWidget {
  const StaffProfileScreen({super.key});

  @override
  State<StaffProfileScreen> createState() => _StaffProfileScreenState();
}

class _StaffProfileScreenState extends State<StaffProfileScreen> {
  String name = 'Ethan Carter';
  String role = 'Field Supervisor';
  String region = 'Central Valley';
  String joined = '2022-08-15';
  String contact = '+1 (555) 123-4567';

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final user = SupabaseService.currentUser;
      if (user == null) return;
      final profile = await SupabaseService.fetchUserProfile(user.id);
      if (!mounted) return;
      setState(() {
        name = (profile?['name'] as String?)?.trim().isNotEmpty == true
            ? (profile?['name'] as String)
            : (user.email ?? name);
        role = (profile?['position'] as String?)?.trim().isNotEmpty == true
            ? (profile?['position'] as String)
            : role;
        region = (profile?['region'] as String?)?.trim().isNotEmpty == true
            ? (profile?['region'] as String)
            : region;
        contact = (profile?['phone'] as String?)?.trim().isNotEmpty == true
            ? (profile?['phone'] as String)
            : contact;
        final joinedRaw = profile?['joined_at']?.toString();
        if (joinedRaw != null && joinedRaw.isNotEmpty) joined = joinedRaw;
      });
    } catch (_) {
      // keep defaults
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SafeArea(
        child: SingleChildScrollView(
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
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Text(
                    'Staff Profile',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: Colors.black.withOpacity(0.9),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: CircleAvatar(
                  radius: 56,
                  backgroundColor: Colors.green[100],
                  child: const Icon(
                    Icons.person,
                    size: 56,
                    color: Colors.black54,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: Column(
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(role, style: TextStyle(color: Colors.green[700])),
                    Text(
                      'Region: $region',
                      style: TextStyle(color: Colors.green[700]),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _InfoTile(title: 'Joined', value: joined),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _InfoTile(title: 'Contact', value: contact),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Text(
                'Performance',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 12),
              Row(
                children: const [
                  Expanded(
                    child: _StatCard(title: 'Completed Tasks', value: '125'),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(title: 'Success Rate', value: '92%'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: const [
                  Expanded(
                    child: _StatCard(title: 'Avg. Duration', value: '3.5 hrs'),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(title: 'Delays', value: '5'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const _WideStatCard(title: 'Active Plots', value: '10'),
              const SizedBox(height: 20),
              const Text(
                'Recent Tasks',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 12),
              const _RecentTaskItem(
                title: 'Irrigation Check',
                subtitle: 'Plot 3A',
              ),
              const _RecentTaskItem(title: 'Pest Control', subtitle: 'Plot 2B'),
              const _RecentTaskItem(
                title: 'Soil Sampling',
                subtitle: 'Plot 1C',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({required this.title, required this.value});
  final String title;
  final String value;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black.withOpacity(0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: Colors.black.withOpacity(0.6))),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.title, required this.value});
  final String title;
  final String value;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green[50],
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: Colors.black.withOpacity(0.7))),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }
}

class _WideStatCard extends StatelessWidget {
  const _WideStatCard({required this.title, required this.value});
  final String title;
  final String value;
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green[50],
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: Colors.black.withOpacity(0.7))),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }
}

class _RecentTaskItem extends StatelessWidget {
  const _RecentTaskItem({required this.title, required this.subtitle});
  final String title;
  final String subtitle;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.green[50],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.check, color: Colors.green[700]),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(color: Colors.black.withOpacity(0.6)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// MAP SCREEN
class StaffMapScreen extends StatefulWidget {
  const StaffMapScreen({super.key});

  @override
  State<StaffMapScreen> createState() => _StaffMapScreenState();
}

class _StaffMapScreenState extends State<StaffMapScreen> {
  final TextEditingController _searchController = TextEditingController();
  final MapController _mapController = MapController();
  LatLng _center = const LatLng(3.1390, 101.6869); // KL
  double _zoom = 13.0;
  bool _locating = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              color: Colors.white,
              child: const Center(
                child: Text(
                  'Map View',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
                ),
              ),
            ),
            Expanded(
              child: Stack(
                children: [
                  FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      initialCenter: _center,
                      initialZoom: _zoom,
                      interactionOptions: const InteractionOptions(
                        flags: ~InteractiveFlag.rotate,
                      ),
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                            'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                        subdomains: const ['a', 'b', 'c'],
                        userAgentPackageName: 'com.example.sawah_app',
                      ),
                      MarkerLayer(
                        markers: [
                          Marker(
                            width: 40,
                            height: 40,
                            point: _center,
                            child: const Icon(
                              Icons.location_on,
                              size: 40,
                              color: Colors.red,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Positioned(
                    left: 16,
                    right: 16,
                    top: 16,
                    child: _buildSearchBox(),
                  ),
                  Positioned(
                    right: 12,
                    top: 88,
                    child: _MapControlColumn(
                      onZoomIn: () {
                        setState(() {
                          _zoom += 1;
                          _mapController.move(_center, _zoom);
                        });
                      },
                      onZoomOut: () {
                        setState(() {
                          _zoom -= 1;
                          _mapController.move(_center, _zoom);
                        });
                      },
                      onLocate: _goToMyLocation,
                    ),
                  ),
                  Positioned(
                    right: 16,
                    bottom: 24,
                    child: _ActionFabColumn(
                      locating: _locating,
                      onAdd: () {},
                      onFilter: () {},
                      onPan: () {},
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBox() {
    return Material(
      elevation: 2,
      borderRadius: BorderRadius.circular(28),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Search for a location',
          prefixIcon: const Icon(Icons.search),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 0,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(28),
            borderSide: BorderSide.none,
          ),
        ),
        onSubmitted: (value) {
          // TODO: implement geocoding and move map
        },
      ),
    );
  }

  Future<void> _goToMyLocation() async {
    try {
      setState(() => _locating = true);
      LocationPermission perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.deniedForever ||
          perm == LocationPermission.denied) {
        setState(() => _locating = false);
        return;
      }
      final pos = await Geolocator.getCurrentPosition();
      _center = LatLng(pos.latitude, pos.longitude);
      _zoom = 16;
      _mapController.move(_center, _zoom);
    } catch (_) {
      // ignore for now
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }
}

class _MapControlColumn extends StatelessWidget {
  const _MapControlColumn({
    required this.onZoomIn,
    required this.onZoomOut,
    required this.onLocate,
  });
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;
  final Future<void> Function() onLocate;
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _RoundIconButton(icon: Icons.add, onTap: onZoomIn),
        const SizedBox(height: 8),
        _RoundIconButton(icon: Icons.remove, onTap: onZoomOut),
        const SizedBox(height: 8),
        _RoundIconButton(icon: Icons.navigation, onTap: onLocate),
      ],
    );
  }
}

class _ActionFabColumn extends StatelessWidget {
  const _ActionFabColumn({
    required this.locating,
    required this.onAdd,
    required this.onFilter,
    required this.onPan,
  });
  final bool locating;
  final VoidCallback onAdd;
  final VoidCallback onFilter;
  final VoidCallback onPan;
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        _LargeFab(icon: Icons.add, onTap: onAdd),
        const SizedBox(height: 12),
        _LargeFab(icon: Icons.filter_alt, onTap: onFilter),
        const SizedBox(height: 12),
        _LargeFab(icon: Icons.pan_tool_alt, onTap: onPan),
      ],
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 2,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Icon(icon, size: 20),
        ),
      ),
    );
  }
}

class _LargeFab extends StatelessWidget {
  const _LargeFab({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: onTap,
      heroTag: icon.codePoint,
      backgroundColor: Colors.green,
      foregroundColor: Colors.white,
      child: Icon(icon),
    );
  }
}
