import 'package:flutter/material.dart';
import '../models/category.dart';
import '../models/venue.dart';
import '../models/review.dart';
import '../services/api_service.dart';

const Color _gold = Color(0xFFCFB991);

class ReviewReportScreen extends StatefulWidget {
  final List<Category> categories;
  final List<Venue> venues;
  const ReviewReportScreen({super.key, required this.categories, required this.venues});

  @override
  State<ReviewReportScreen> createState() => _ReviewReportScreenState();
}

class _ReviewReportScreenState extends State<ReviewReportScreen> {
  int? _minRating;
  int? _maxRating;
  int? _categoryId;
  int? _venueId;

  ReviewReport? _report;
  bool _loading = false;
  String? _error;

  Future<void> _runReport() async {
    setState(() { _loading = true; _error = null; });
    try {
      final report = await fetchReport(
        minRating: _minRating,
        maxRating: _maxRating,
        categoryId: _categoryId,
        venueId: _venueId,
      );
      setState(() { _report = report; _loading = false; });
    } catch (e) {
      setState(() { _error = e.toString(); _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text('Review Report', style: TextStyle(color: _gold, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: _gold),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildFilters(),
          const Divider(height: 1),
          Expanded(child: _buildResults()),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    final ratingItems = [
      const DropdownMenuItem<int?>(value: null, child: Text('Any')),
      ...List.generate(5, (i) => DropdownMenuItem(value: i + 1, child: Text('${i + 1}'))),
    ];

    return Container(
      color: Colors.grey[100],
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Filters', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<int?>(
                  initialValue: _minRating,
                  decoration: const InputDecoration(
                    labelText: 'Min Rating',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  items: ratingItems,
                  onChanged: (v) => setState(() => _minRating = v),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<int?>(
                  initialValue: _maxRating,
                  decoration: const InputDecoration(
                    labelText: 'Max Rating',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  items: ratingItems,
                  onChanged: (v) => setState(() => _maxRating = v),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<int?>(
            initialValue: _categoryId,
            decoration: const InputDecoration(
              labelText: 'Category',
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
            items: [
              const DropdownMenuItem(value: null, child: Text('All Categories')),
              ...widget.categories.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))),
            ],
            onChanged: (v) => setState(() => _categoryId = v),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<int?>(
            initialValue: _venueId,
            decoration: const InputDecoration(
              labelText: 'Venue',
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
            items: [
              const DropdownMenuItem(value: null, child: Text('All Venues')),
              ...widget.venues.map((v) => DropdownMenuItem(value: v.id, child: Text(v.name))),
            ],
            onChanged: (v) => setState(() => _venueId = v),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: _gold,
              foregroundColor: Colors.black,
              minimumSize: const Size.fromHeight(44),
            ),
            onPressed: _loading ? null : _runReport,
            icon: const Icon(Icons.search),
            label: const Text('Run Report'),
          ),
        ],
      ),
    );
  }

  Widget _buildResults() {
    if (_loading) return const Center(child: CircularProgressIndicator(color: _gold));

    if (_error != null) {
      return Center(child: Text(_error!, style: const TextStyle(color: Colors.red)));
    }

    if (_report == null) {
      return const Center(child: Text('Set filters above and tap Run Report.'));
    }

    final r = _report!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          color: Colors.black,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _Stat(label: 'Count', value: '${r.count}'),
              _Stat(label: 'Avg', value: r.avgRating != null ? r.avgRating!.toStringAsFixed(1) : '—'),
              _Stat(label: 'Min', value: r.minRating != null ? '${r.minRating}' : '—'),
              _Stat(label: 'Max', value: r.maxRating != null ? '${r.maxRating}' : '—'),
            ],
          ),
        ),
        if (r.reviews.isEmpty)
          const Expanded(child: Center(child: Text('No reviews match the selected filters.')))
        else
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.vertical,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columnSpacing: 20,
                  columns: const [
                    DataColumn(label: Text('Venue', style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text('Reviewer', style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text('Rating', style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text('Date', style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text('Comment', style: TextStyle(fontWeight: FontWeight.bold))),
                  ],
                  rows: r.reviews.map((rev) => DataRow(cells: [
                    DataCell(Text(rev.venueName)),
                    DataCell(Text(rev.reviewerName)),
                    DataCell(Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(5, (i) => Icon(
                        i < rev.rating ? Icons.star : Icons.star_border,
                        size: 14,
                        color: _gold,
                      )),
                    )),
                    DataCell(Text(rev.visitedOn ?? '—')),
                    DataCell(
                      SizedBox(
                        width: 180,
                        child: Text(
                          rev.body ?? '—',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ])).toList(),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  const _Stat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(value, style: const TextStyle(color: _gold, fontSize: 22, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
      ],
    );
  }
}
