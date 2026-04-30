import 'package:flutter/material.dart';
import '../models/category.dart';
import '../models/venue.dart';
import '../services/api_service.dart';
import 'add_venue_screen.dart';
import 'edit_venue_screen.dart';
import 'venue_detail_screen.dart';
import 'review_report_screen.dart';

const Color _gold = Color(0xFFCFB991);
const Color _black = Colors.black;

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Venue> _venues = [];
  List<Category> _categories = [];
  int? _selectedCategoryId;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final cats = await fetchCategories();
      final venues = await fetchVenues(categoryId: _selectedCategoryId);
      setState(() {
        _categories = cats;
        _venues = venues;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _deleteVenue(Venue venue) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Venue'),
        content: Text('Delete "${venue.name}"? This will also remove all its reviews.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await deleteVenue(venue.id);
      _load();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: _black,
        title: const Text('Purdue Eats', style: TextStyle(color: _gold, fontWeight: FontWeight.bold)),
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ReviewReportScreen(categories: _categories, venues: _venues)),
            ),
            icon: const Icon(Icons.bar_chart, color: _gold),
            label: const Text('Reports', style: TextStyle(color: _gold)),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilterBar(),
          Expanded(child: _buildBody()),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: _gold,
        foregroundColor: _black,
        onPressed: () async {
          final created = await Navigator.push<bool>(
            context,
            MaterialPageRoute(builder: (_) => AddVenueScreen(categories: _categories)),
          );
          if (created == true) _load();
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildFilterBar() {
    return Container(
      color: _black,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          const Text('Filter: ', style: TextStyle(color: _gold)),
          const SizedBox(width: 8),
          Expanded(
            child: DropdownButton<int?>(
              value: _selectedCategoryId,
              dropdownColor: Colors.grey[900],
              style: const TextStyle(color: _gold),
              isExpanded: true,
              underline: const SizedBox(),
              items: [
                const DropdownMenuItem(value: null, child: Text('All Categories', style: TextStyle(color: _gold))),
                ..._categories.map((c) => DropdownMenuItem(
                      value: c.id,
                      child: Text(c.name, style: const TextStyle(color: _gold)),
                    )),
              ],
              onChanged: (val) {
                setState(() => _selectedCategoryId = val);
                _load();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) return const Center(child: CircularProgressIndicator(color: _gold));
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!, style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: _load, child: const Text('Retry')),
          ],
        ),
      );
    }
    if (_venues.isEmpty) {
      return const Center(child: Text('No venues yet. Tap + to add one.'));
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _venues.length,
        itemBuilder: (ctx, i) => _VenueCard(
          venue: _venues[i],
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => VenueDetailScreen(venue: _venues[i])),
          ).then((_) => _load()),
          onEdit: () async {
            final updated = await Navigator.push<bool>(
              context,
              MaterialPageRoute(
                  builder: (_) => EditVenueScreen(venue: _venues[i], categories: _categories)),
            );
            if (updated == true) _load();
          },
          onDelete: () => _deleteVenue(_venues[i]),
        ),
      ),
    );
  }
}

class _VenueCard extends StatelessWidget {
  final Venue venue;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _VenueCard({
    required this.venue,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: _gold,
          child: Text(venue.name[0], style: const TextStyle(color: _black, fontWeight: FontWeight.bold)),
        ),
        title: Text(venue.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(venue.categoryName, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
            Text(venue.address, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
          ],
        ),
        isThreeLine: true,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(icon: const Icon(Icons.edit, size: 20), onPressed: onEdit),
            IconButton(icon: const Icon(Icons.delete, size: 20, color: Colors.red), onPressed: onDelete),
          ],
        ),
      ),
    );
  }
}
