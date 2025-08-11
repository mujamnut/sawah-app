import 'package:flutter/material.dart';
import 'package:sawah_app/services/repositories.dart';
import 'package:sawah_app/services/supabase_service.dart';
import 'package:sawah_app/models/history_log.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final HistoryRepository _historyRepository = HistoryRepository();
  bool _isLoading = true;
  String? _loadError;
  List<HistoryLog> _logs = const [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final userId = SupabaseService.currentUser?.id;
    if (userId == null) {
      setState(() {
        _isLoading = false;
        _loadError = 'Sesi pengguna tidak ditemui.';
      });
      return;
    }
    try {
      setState(() {
        _isLoading = true;
        _loadError = null;
      });
      final rows = await _historyRepository.listByUser(userId);
      setState(() {
        _logs = rows;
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
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              _buildHeader(),
              const SizedBox(height: 24),
              // Recent Services
              _buildRecentServices(),
              const SizedBox(height: 32),
              // Payment History
              _buildPaymentHistory(),
              const SizedBox(height: 32),
              // Service-Cost Breakdown
              _buildServiceCostBreakdown(),
              const SizedBox(height: 16),
              // Note
              Text(
                'Note: Services will commence upon payment confirmation.',
                style: TextStyle(fontSize: 13, color: Colors.grey[700]),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Expanded(
          child: Text(
            'History',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRecentServices() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_loadError != null) {
      return Text(_loadError!, style: const TextStyle(color: Colors.red));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Recent Services',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        if (_logs.isEmpty)
          Text('Tiada rekod', style: TextStyle(color: Colors.grey[600])),
        ..._logs
            .take(5)
            .map(
              (log) => _buildServiceTile({
                'title': log.actionType ?? 'Action',
                'status': '-',
                'field': log.description ?? '-',
                'color': Colors.green[100],
              }),
            ),
      ],
    );
  }

  Widget _buildServiceTile(Map<String, dynamic> service) {
    Color statusColor;
    switch (service['status']) {
      case 'Completed':
        statusColor = Colors.green;
        break;
      case 'In Progress':
        statusColor = Colors.orange;
        break;
      case 'Canceled':
        statusColor = Colors.red;
        break;
      default:
        statusColor = Colors.grey;
    }
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {},
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: service['color'],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.grass, size: 32, color: Colors.green),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        service['title'],
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        service['status'],
                        style: TextStyle(
                          fontSize: 13,
                          color: statusColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        service['field'],
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.green[700],
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: Colors.grey, size: 28),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentHistory() {
    final payments = [
      {'date': 'June 15, 2024', 'amount': 250.0, 'status': 'Paid'},
      {'date': 'May 15, 2024', 'amount': 250.0, 'status': 'Paid'},
      {'date': 'April 15, 2024', 'amount': 250.0, 'status': 'Paid'},
      {'date': 'March 15, 2024', 'amount': 250.0, 'status': 'Paid'},
      {'date': 'February 15, 2024', 'amount': 250.0, 'status': 'Paid'},
      {'date': 'January 15, 2024', 'amount': 250.0, 'status': 'Paid'},
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Payment History',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        ...payments.map((p) => _buildPaymentTile(p)).toList(),
      ],
    );
  }

  Widget _buildPaymentTile(Map<String, dynamic> payment) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.05),
            spreadRadius: 1,
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(Icons.check_circle, color: Colors.green, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Service: Paddy Field Management',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                ),
                Text(
                  'Status: ${payment['status']}',
                  style: TextStyle(fontSize: 13, color: Colors.green[700]),
                ),
                Text(
                  'Service Date: ${payment['date']}',
                  style: TextStyle(fontSize: 13, color: Colors.green[700]),
                ),
              ],
            ),
          ),
          Text(
            ' 24${payment['amount'].toStringAsFixed(2)}',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceCostBreakdown() {
    final breakdown = [
      {'label': 'Field Assessment', 'amount': 50.0},
      {'label': 'Planting', 'amount': 50.0},
      {'label': 'Irrigation', 'amount': 50.0},
      {'label': 'Pest Control', 'amount': 50.0},
      {'label': 'Harvesting', 'amount': 50.0},
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Service-Cost Breakdown',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.05),
                spreadRadius: 1,
                blurRadius: 2,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Column(
            children: breakdown
                .map(
                  (item) => Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              item['label'].toString(),
                              style: const TextStyle(fontSize: 15),
                            ),
                            Text(
                              '\u000024${(item['amount'] as double).toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (item != breakdown.last)
                        Divider(height: 1, color: Colors.green[100]),
                    ],
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }
}
