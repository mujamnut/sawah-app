import 'package:flutter/material.dart';

class AdminOperationsScreen extends StatefulWidget {
  const AdminOperationsScreen({Key? key}) : super(key: key);

  @override
  State<AdminOperationsScreen> createState() => _AdminOperationsScreenState();
}

class _AdminOperationsScreenState extends State<AdminOperationsScreen> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Operations'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.green[50],
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                _TabButton(
                  label: 'Tasks',
                  selected: _tabIndex == 0,
                  onTap: () => setState(() => _tabIndex = 0),
                ),
                _TabButton(
                  label: 'Inventory',
                  selected: _tabIndex == 1,
                  onTap: () => setState(() => _tabIndex = 1),
                ),
              ],
            ),
          ),
          if (_tabIndex == 0) const _TasksTab(),
          if (_tabIndex == 1) const _InventoryTab(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        backgroundColor: Colors.green,
        child: const Icon(Icons.add, size: 32),
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _TabButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: selected ? Colors.green : Colors.black54,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TasksTab extends StatelessWidget {
  const _TasksTab();
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _FilterChip(label: 'Task Type'),
                const SizedBox(width: 8),
                _FilterChip(label: 'Status'),
                const SizedBox(width: 8),
                _FilterChip(label: 'Date Range'),
                const SizedBox(width: 8),
                _FilterChip(label: 'Sort'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _TaskCard(
            field: 'Field 1 - Plot A',
            client: 'Robert Johnson',
            type: 'Spraying',
            typeIcon: Icons.science,
            typeColor: Colors.blue,
            date: 'Oct 26, 9:00 AM',
            status: 'Ongoing',
            statusColor: Colors.orange,
            imageUrl: 'https://picsum.photos/200/200?random=1',
          ),
          const SizedBox(height: 12),
          _TaskCard(
            field: 'Field 2 - Plot B',
            client: 'Emily Carter',
            type: 'Harvesting',
            typeIcon: Icons.grass,
            typeColor: Colors.green,
            date: 'Oct 27, 10:00 AM',
            status: 'Pending',
            statusColor: Colors.grey,
            imageUrl: 'https://picsum.photos/200/200?random=2',
          ),
          const SizedBox(height: 12),
          _TaskCard(
            field: 'Field 3 - Plot C',
            client: 'Michael Davis',
            type: 'Planting',
            typeIcon: Icons.spa,
            typeColor: Colors.lightGreen,
            date: 'Oct 28, 11:00 AM',
            status: 'Completed',
            statusColor: Colors.green,
            imageUrl: 'https://picsum.photos/200/200?random=3',
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  const _FilterChip({required this.label});
  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Row(
        children: [
          const Icon(Icons.filter_list, size: 16),
          const SizedBox(width: 4),
          Text(label),
        ],
      ),
      backgroundColor: Colors.green[50],
    );
  }
}

class _TaskCard extends StatelessWidget {
  final String field, client, type, date, status, imageUrl;
  final IconData typeIcon;
  final Color typeColor, statusColor;
  const _TaskCard({
    required this.field,
    required this.client,
    required this.type,
    required this.typeIcon,
    required this.typeColor,
    required this.date,
    required this.status,
    required this.statusColor,
    required this.imageUrl,
  });
  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    field,
                    style: const TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Client: $client',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(typeIcon, color: typeColor, size: 18),
                      const SizedBox(width: 4),
                      Text(type, style: TextStyle(color: typeColor)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.calendar_today, size: 16),
                      const SizedBox(width: 4),
                      Text(date),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.circle, color: statusColor, size: 12),
                      const SizedBox(width: 4),
                      Text(status, style: TextStyle(color: statusColor)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                imageUrl,
                width: 70,
                height: 70,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.image_not_supported,
                      color: Colors.grey[400],
                      size: 30,
                    ),
                  );
                },
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: CircularProgressIndicator(
                        value: loadingProgress.expectedTotalBytes != null
                            ? loadingProgress.cumulativeBytesLoaded /
                                  loadingProgress.expectedTotalBytes!
                            : null,
                        strokeWidth: 2,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InventoryTab extends StatelessWidget {
  const _InventoryTab();
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Inventory Overview',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              Row(
                children: [
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.upload),
                    tooltip: 'Export',
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.refresh),
                    tooltip: 'Refresh',
                  ),
                  FloatingActionButton(
                    onPressed: () {},
                    backgroundColor: Colors.green,
                    mini: true,
                    child: const Icon(Icons.add, color: Colors.white),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Search Bar
          TextField(
            decoration: InputDecoration(
              hintText: 'Search by name or SKU',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.grey[100],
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

          // Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _InventoryFilterChip(
                  label: 'All',
                  isSelected: true,
                  onTap: () {},
                ),
                const SizedBox(width: 8),
                _InventoryFilterChip(
                  label: 'Fertilizer',
                  isSelected: false,
                  onTap: () {},
                ),
                const SizedBox(width: 8),
                _InventoryFilterChip(
                  label: 'Pesticide',
                  isSelected: false,
                  onTap: () {},
                ),
                const SizedBox(width: 8),
                _InventoryFilterChip(
                  label: 'Seeds',
                  isSelected: false,
                  onTap: () {},
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Inventory Items List
          _InventoryItemCard(
            name: 'Urea Fertilizer',
            type: 'Urea Fertilizer',
            quantity: '280 kg',
            sku: 'UR-0048',
            status: 'Sufficient',
            statusColor: Colors.green,
            statusIcon: Icons.check,
            iconColor: Colors.blue,
            icon: Icons.science,
            expiryDate: '12 Oct 2025',
            lastRestock: '4 Jul 2025',
            usage: '34 kg this month',
            borderColor: Colors.green,
          ),
          const SizedBox(height: 12),
          _InventoryItemCard(
            name: 'Herbicide',
            type: 'Liquid',
            quantity: '50 L',
            sku: 'HB-0012',
            status: 'Low',
            statusColor: Colors.orange,
            statusIcon: Icons.warning,
            iconColor: Colors.blue,
            icon: Icons.water_drop,
            expiryDate: '15 Aug 2024',
            lastRestock: '1 Jun 2025',
            usage: '12 L this month',
            borderColor: Colors.orange,
          ),
          const SizedBox(height: 12),
          _InventoryItemCard(
            name: 'Corn Seeds',
            type: 'Seed',
            quantity: '0 kg',
            sku: 'CS-0056',
            status: 'Empty',
            statusColor: Colors.red,
            statusIcon: Icons.close,
            iconColor: Colors.yellow,
            icon: Icons.grass,
            expiryDate: '10 Dec 2024',
            lastRestock: '1 May 2025',
            usage: 'N/A',
            borderColor: Colors.red,
          ),
        ],
      ),
    );
  }
}

class _InventoryFilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _InventoryFilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.green : Colors.grey[200],
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

class _InventoryItemCard extends StatelessWidget {
  final String name;
  final String type;
  final String quantity;
  final String sku;
  final String status;
  final Color statusColor;
  final IconData statusIcon;
  final Color iconColor;
  final IconData icon;
  final String expiryDate;
  final String lastRestock;
  final String usage;
  final Color borderColor;

  const _InventoryItemCard({
    required this.name,
    required this.type,
    required this.quantity,
    required this.sku,
    required this.status,
    required this.statusColor,
    required this.statusIcon,
    required this.iconColor,
    required this.icon,
    required this.expiryDate,
    required this.lastRestock,
    required this.usage,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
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
        border: Border(top: BorderSide(color: borderColor, width: 3)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with status tag
            Row(
              children: [
                Icon(icon, color: iconColor, size: 24),
                const SizedBox(width: 8),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        'Type: $type',
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      quantity,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'SKU: $sku',
                      style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Status tag
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: statusColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    statusIcon,
                    color: statusColor == Colors.orange
                        ? Colors.black
                        : Colors.white,
                    size: 12,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    status,
                    style: TextStyle(
                      color: statusColor == Colors.orange
                          ? Colors.black
                          : Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Details
            Row(
              children: [
                Icon(Icons.schedule, size: 14, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(
                  'Exp: $expiryDate',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Last Restock: $lastRestock',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.bar_chart, size: 14, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(
                  'Usage: $usage',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Action button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey[100],
                  foregroundColor: Colors.black,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text('View Details'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
