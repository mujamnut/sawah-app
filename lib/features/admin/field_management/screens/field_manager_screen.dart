import 'package:flutter/material.dart';
import '../../../../models/sawah.dart';

class FieldManagerScreen extends StatefulWidget {
  const FieldManagerScreen({super.key});

  @override
  State<FieldManagerScreen> createState() => _FieldManagerScreenState();
}

class _FieldManagerScreenState extends State<FieldManagerScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedStatusFilter = 'All Status';
  String _selectedZoneFilter = 'All Zones';
  String _selectedClientFilter = 'All Clients';
  String _selectedSeasonFilter = 'All Seasons';
  List<Sawah> _fields = [];
  List<Sawah> _filteredFields = [];
  bool _isLoading = true;

  final List<String> _statusFilters = [
    'All Status',
    'Active',
    'Scheduled',
    'Inactive',
    'Harvested',
  ];
  final List<String> _zoneFilters = [
    'All Zones',
    'K. Hujung',
    'K. K. Muda',
    'K. Selangor',
    'K. Perak',
  ];
  final List<String> _clientFilters = [
    'All Clients',
    'Haji Rosli',
    'Puan Aminah',
    'Encik Ahmad',
  ];
  final List<String> _seasonFilters = [
    'All Seasons',
    'Season 1',
    'Season 2',
    'Season 3',
  ];

  @override
  void initState() {
    super.initState();
    _loadFields();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadFields() async {
    try {
      setState(() => _isLoading = true);

      // For now, just create sample data since we need a proper repository method
      // In a real app, you would create a FieldRepository.getAll() method
      _createSampleFields();
      setState(() => _isLoading = false);
    } catch (e) {
      print('Error loading fields: $e');
      // If no fields found, create sample data
      _createSampleFields();
      setState(() => _isLoading = false);
    }
  }

  void _createSampleFields() {
    _fields = [
      Sawah(
        id: 'P-032',
        nama: 'Plot A - K. Hujung',
        userId: 'client1',
        luasHektar: 1.3,
        lokasi: 'K. Hujung',
        createdAt: DateTime.now().subtract(const Duration(days: 30)),
      ),
      Sawah(
        id: 'P-033',
        nama: 'Plot B - K. K. Muda',
        userId: 'client2',
        luasHektar: 1.5,
        lokasi: 'K. K. Muda',
        createdAt: DateTime.now().subtract(const Duration(days: 25)),
      ),
      Sawah(
        id: 'P-034',
        nama: 'Plot C - K. Hujung',
        userId: 'client1',
        luasHektar: 1.2,
        lokasi: 'K. Hujung',
        createdAt: DateTime.now().subtract(const Duration(days: 60)),
      ),
      Sawah(
        id: 'P-035',
        nama: 'Plot D - K. K. Muda',
        userId: 'client2',
        luasHektar: 1.4,
        lokasi: 'K. K. Muda',
        createdAt: DateTime.now().subtract(const Duration(days: 90)),
      ),
    ];
    _filteredFields = _fields;
  }

  void _filterFields() {
    setState(() {
      _filteredFields = _fields.where((field) {
        // Search filter
        final searchQuery = _searchController.text.toLowerCase();
        final matchesSearch =
            searchQuery.isEmpty ||
            field.nama.toLowerCase().contains(searchQuery) ||
            field.id.toLowerCase().contains(searchQuery) ||
            (field.penyewa ?? '').toLowerCase().contains(searchQuery);

        // Status filter (using disewakan as status for now)
        final matchesStatus =
            _selectedStatusFilter == 'All Status' ||
            (_selectedStatusFilter == 'Active' && !field.disewakan) ||
            (_selectedStatusFilter == 'Inactive' && field.disewakan);

        // Zone filter
        final matchesZone =
            _selectedZoneFilter == 'All Zones' ||
            field.lokasi.toLowerCase().contains(
              _selectedZoneFilter.toLowerCase(),
            );

        // Client filter (using penyewa as client for now)
        final matchesClient =
            _selectedClientFilter == 'All Clients' ||
            (field.penyewa ?? '').toLowerCase().contains(
              _selectedClientFilter.toLowerCase(),
            );

        return matchesSearch && matchesStatus && matchesZone && matchesClient;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildSearchAndFilters(),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _buildFieldGrid(),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: Navigate to add field screen
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Add Field - Coming Soon')),
          );
        },
        backgroundColor: Colors.green,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'Field Manager',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ),
          FloatingActionButton(
            onPressed: () {
              // TODO: Navigate to add field screen
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Add Field - Coming Soon')),
              );
            },
            backgroundColor: Colors.green,
            mini: true,
            child: const Icon(Icons.add, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilters() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          // Search Bar
          TextField(
            controller: _searchController,
            onChanged: (_) => _filterFields(),
            decoration: InputDecoration(
              hintText: 'Search by field, ID, or client',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Filter Buttons
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterButton(
                  'Status',
                  _selectedStatusFilter,
                  _statusFilters,
                  (value) {
                    setState(() => _selectedStatusFilter = value);
                    _filterFields();
                  },
                ),
                const SizedBox(width: 8),
                _buildFilterButton(
                  'Zone/Village',
                  _selectedZoneFilter,
                  _zoneFilters,
                  (value) {
                    setState(() => _selectedZoneFilter = value);
                    _filterFields();
                  },
                ),
                const SizedBox(width: 8),
                _buildFilterButton(
                  'Client',
                  _selectedClientFilter,
                  _clientFilters,
                  (value) {
                    setState(() => _selectedClientFilter = value);
                    _filterFields();
                  },
                ),
                const SizedBox(width: 8),
                _buildFilterButton(
                  'Season',
                  _selectedSeasonFilter,
                  _seasonFilters,
                  (value) {
                    setState(() => _selectedSeasonFilter = value);
                    _filterFields();
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildFilterButton(
    String label,
    String selectedValue,
    List<String> options,
    Function(String) onChanged,
  ) {
    return PopupMenuButton<String>(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(selectedValue, style: const TextStyle(fontSize: 14)),
            const SizedBox(width: 4),
            const Icon(Icons.keyboard_arrow_down, size: 16),
          ],
        ),
      ),
      itemBuilder: (context) => options.map((option) {
        return PopupMenuItem<String>(value: option, child: Text(option));
      }).toList(),
      onSelected: onChanged,
    );
  }

  Widget _buildFieldGrid() {
    if (_filteredFields.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.agriculture_outlined, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'No fields found',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.8,
      ),
      itemCount: _filteredFields.length,
      itemBuilder: (context, index) {
        final field = _filteredFields[index];
        return _buildFieldCard(field);
      },
    );
  }

  Widget _buildFieldCard(Sawah field) {
    // Determine status based on disewakan field
    final status = field.disewakan ? 'Inactive' : 'Active';
    final statusColor = _getStatusColor(status);
    final statusDotColor = _getStatusDotColor(status);
    final lastActivity = field.disewakan ? 'Rented out' : 'Available';
    final clientName = field.penyewa ?? 'Owner';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Field Image with Profile Picture
          SizedBox(
            height: 120,
            child: Stack(
              children: [
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(12),
                    ),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.green[300]!, Colors.green[600]!],
                    ),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.agriculture,
                      size: 40,
                      color: Colors.white,
                    ),
                  ),
                ),
                // Profile Picture
                Positioned(
                  top: 8,
                  right: 8,
                  child: CircleAvatar(
                    radius: 16,
                    backgroundColor: Colors.white,
                    child: Text(
                      clientName.substring(0, 1).toUpperCase(),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Field Info
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    clientName,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 1),
                  Text(
                    '${field.id} • ${field.luasHektar} ha',
                    style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 4),

                  // Status with dot
                  Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: statusDotColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          status,
                          style: TextStyle(
                            fontSize: 10,
                            color: statusColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 1),
                  Text(
                    lastActivity,
                    style: TextStyle(fontSize: 9, color: Colors.grey[500]),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  // Action Buttons
                  Row(
                    children: [
                      if (status == 'Inactive') ...[
                        IconButton(
                          onPressed: () {
                            // TODO: Delete field
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Delete ${field.nama} - Coming Soon',
                                ),
                              ),
                            );
                          },
                          icon: const Icon(
                            Icons.delete,
                            size: 12,
                            color: Colors.red,
                          ),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                        IconButton(
                          onPressed: () {
                            // TODO: Edit field
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Edit ${field.nama} - Coming Soon',
                                ),
                              ),
                            );
                          },
                          icon: const Icon(
                            Icons.edit,
                            size: 12,
                            color: Colors.blue,
                          ),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                      const Spacer(),
                      ElevatedButton(
                        onPressed: () {
                          // TODO: Navigate to field details
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'View ${field.nama} Details - Coming Soon',
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey[100],
                          foregroundColor: Colors.black,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        child: const Text(
                          'Details',
                          style: TextStyle(fontSize: 9),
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

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return Colors.green[700]!;
      case 'scheduled':
        return Colors.blue[700]!;
      case 'inactive':
        return Colors.grey[700]!;
      case 'harvested':
        return Colors.orange[700]!;
      default:
        return Colors.grey[700]!;
    }
  }

  Color _getStatusDotColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return Colors.green;
      case 'scheduled':
        return Colors.blue;
      case 'inactive':
        return Colors.grey;
      case 'harvested':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }
}
