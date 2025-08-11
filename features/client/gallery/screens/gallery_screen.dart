import 'package:flutter/material.dart';
import 'package:sawah_app/services/repositories.dart';
import 'package:sawah_app/services/supabase_service.dart';
import 'package:sawah_app/models/gallery_image.dart';

class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  String? selectedField;
  String? selectedDate;
  String? selectedActivity;
  String? selectedStatus;

  final GalleryRepository _galleryRepository = GalleryRepository();
  bool _isLoading = true;
  String? _loadError;
  List<GalleryImage> _items = const [];

  List<GalleryImage> get filteredItems {
    // Placeholder: penapisan ikut UI belum dihubung ke DB kolum setara.
    // Buat masa ini, hanya pulangkan semua item.
    return _items;
  }

  @override
  void initState() {
    super.initState();
    _loadGallery();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _loadGallery() async {
    final userId = SupabaseService.currentUser?.id;
    if (userId == null) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _loadError = 'Sesi pengguna tidak ditemui.';
      });
      return;
    }
    try {
      if (!mounted) return;
      setState(() {
        _isLoading = true;
        _loadError = null;
      });
      final rows = await _galleryRepository.listByUser(userId);
      if (!mounted) return;
      setState(() {
        _items = rows;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadError = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SafeArea(
        child: Column(
          children: [
            // Header
            _buildHeader(),

            // Filter Options
            _buildFilterOptions(),

            // Gallery Grid
            Expanded(child: _buildGalleryGrid()),
          ],
        ),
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
              'Gallery',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterOptions() {
    return Container(
      padding: const EdgeInsets.all(16.0),
      color: Colors.white,
      child: Row(
        children: [
          Expanded(
            child: _buildFilterChip(
              label: 'Field',
              value: selectedField,
              onTap: () => _showFilterDialog('Field', [
                'Field A',
                'Field B',
                'Field C',
                'Field D',
              ]),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildFilterChip(
              label: 'Date',
              value: selectedDate,
              onTap: () => _showFilterDialog('Date', [
                'Oct 26, 2024',
                'Oct 25, 2024',
                'Oct 24, 2024',
                'Oct 23, 2024',
                'Oct 22, 2024',
                'Oct 21, 2024',
              ]),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildFilterChip(
              label: 'Activity',
              value: selectedActivity,
              onTap: () => _showFilterDialog('Activity', [
                'Irrigation',
                'Fertilization',
                'Planting',
                'Harvesting',
              ]),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildFilterChip(
              label: 'Status',
              value: selectedStatus,
              onTap: () => _showFilterDialog('Status', [
                'Completed',
                'In Progress',
                'Pending',
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required String? value,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: value != null ? Colors.green[50] : Colors.grey[100],
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: value != null ? Colors.green : Colors.grey[300]!,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Expanded(
              child: Text(
                value ?? label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: value != null ? Colors.green[700] : Colors.grey[600],
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Icon(
              Icons.keyboard_arrow_down,
              size: 16,
              color: value != null ? Colors.green[700] : Colors.grey[600],
            ),
          ],
        ),
      ),
    );
  }

  void _showFilterDialog(String filterType, List<String> options) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Select $filterType'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: options.length + 1, // +1 for "All" option
              itemBuilder: (context, index) {
                if (index == 0) {
                  return ListTile(
                    title: const Text('All'),
                    onTap: () {
                      _clearFilter(filterType);
                      Navigator.pop(context);
                    },
                  );
                }
                final option = options[index - 1];
                return ListTile(
                  title: Text(option),
                  onTap: () {
                    _setFilter(filterType, option);
                    Navigator.pop(context);
                  },
                );
              },
            ),
          ),
        );
      },
    );
  }

  void _setFilter(String filterType, String value) {
    setState(() {
      switch (filterType) {
        case 'Field':
          selectedField = value;
          break;
        case 'Date':
          selectedDate = value;
          break;
        case 'Activity':
          selectedActivity = value;
          break;
        case 'Status':
          selectedStatus = value;
          break;
      }
    });
  }

  void _clearFilter(String filterType) {
    setState(() {
      switch (filterType) {
        case 'Field':
          selectedField = null;
          break;
        case 'Date':
          selectedDate = null;
          break;
        case 'Activity':
          selectedActivity = null;
          break;
        case 'Status':
          selectedStatus = null;
          break;
      }
    });
  }

  Widget _buildGalleryGrid() {
    final items = filteredItems;

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_loadError != null) {
      return Center(
        child: Text(_loadError!, style: const TextStyle(color: Colors.red)),
      );
    }

    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.photo_library_outlined,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No images found',
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16.0),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.85,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        return _buildGalleryCard(items[index]);
      },
    );
  }

  Widget _buildGalleryCard(GalleryImage item) {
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
          // Image Placeholder
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.green[100],
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  topRight: Radius.circular(12),
                ),
              ),
              child: Center(
                child: Icon(
                  Icons.landscape,
                  size: 40,
                  color: Colors.green[700],
                ),
              ),
            ),
          ),
          // Image Info
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.uploadedAt?.toIso8601String() ?? '-',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Caption: ${item.caption ?? '-'}',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
