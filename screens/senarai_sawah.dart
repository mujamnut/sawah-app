import 'package:flutter/material.dart';
import '../models/sawah.dart';
import '../services/supabase_service.dart';

class SenaraiSawahScreen extends StatefulWidget {
  const SenaraiSawahScreen({super.key});

  @override
  State<SenaraiSawahScreen> createState() => _SenaraiSawahScreenState();
}

class _SenaraiSawahScreenState extends State<SenaraiSawahScreen> {
  bool _isLoading = true;
  List<Sawah> _sawahList = [];
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadSawah();
  }

  Future<void> _loadSawah() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final response = await SupabaseService.client
          .from('sawah')
          .select()
          .order('created_at', ascending: false);

      setState(() {
        _sawahList = (response as List)
            .map((data) => Sawah.fromMap(data))
            .toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Senarai Sawah'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadSawah),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Error: $_error',
                    style: const TextStyle(color: Colors.red),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _loadSawah,
                    child: const Text('Cuba Lagi'),
                  ),
                ],
              ),
            )
          : _sawahList.isEmpty
          ? const Center(child: Text('Tiada sawah didaftarkan lagi'))
          : RefreshIndicator(
              onRefresh: _loadSawah,
              child: ListView.builder(
                itemCount: _sawahList.length,
                itemBuilder: (context, index) {
                  final sawah = _sawahList[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: ListTile(
                      title: Text(sawah.nama),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Lokasi: ${sawah.lokasi}'),
                          Text('Luas: ${sawah.luasHektar} hektar'),
                          if (sawah.disewakan)
                            Text(
                              'Disewakan kepada: ${sawah.penyewa}',
                              style: const TextStyle(color: Colors.green),
                            ),
                        ],
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () {
                          // TODO: Navigate to edit screen
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: Navigate to add sawah screen
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
