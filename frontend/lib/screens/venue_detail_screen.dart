import 'package:flutter/material.dart';
import '../models/venue.dart';
import '../models/review.dart';
import '../services/api_service.dart';
import 'add_review_screen.dart';
import 'edit_review_screen.dart';

const Color _gold = Color(0xFFCFB991);

class VenueDetailScreen extends StatefulWidget {
  final Venue venue;
  const VenueDetailScreen({super.key, required this.venue});

  @override
  State<VenueDetailScreen> createState() => _VenueDetailScreenState();
}

class _VenueDetailScreenState extends State<VenueDetailScreen> {
  List<Review> _reviews = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final reviews = await fetchReviews(venueId: widget.venue.id);
      setState(() { _reviews = reviews; _loading = false; });
    } catch (e) {
      setState(() { _error = e.toString(); _loading = false; });
    }
  }

  Future<void> _deleteReview(Review review) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Review'),
        content: Text('Delete review by "${review.reviewerName}"?'),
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
      await deleteReview(review.id);
      _load();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text(widget.venue.name, style: const TextStyle(color: _gold)),
        iconTheme: const IconThemeData(color: _gold),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildVenueInfo(),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text('Reviews (${_reviews.length})',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ),
          Expanded(child: _buildReviewList()),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: _gold,
        foregroundColor: Colors.black,
        onPressed: () async {
          final added = await Navigator.push<bool>(
            context,
            MaterialPageRoute(builder: (_) => AddReviewScreen(venue: widget.venue)),
          );
          if (added == true) _load();
        },
        icon: const Icon(Icons.rate_review),
        label: const Text('Write a Review'),
      ),
    );
  }

  Widget _buildVenueInfo() {
    final v = widget.venue;
    return Container(
      color: Colors.grey[100],
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.storefront, size: 16, color: Colors.grey),
            const SizedBox(width: 6),
            Text(v.categoryName, style: TextStyle(color: Colors.grey[700])),
          ]),
          const SizedBox(height: 4),
          Row(children: [
            const Icon(Icons.location_on, size: 16, color: Colors.grey),
            const SizedBox(width: 6),
            Expanded(child: Text(v.address, style: TextStyle(color: Colors.grey[700]))),
          ]),
          if (v.phone != null) ...[
            const SizedBox(height: 4),
            Row(children: [
              const Icon(Icons.phone, size: 16, color: Colors.grey),
              const SizedBox(width: 6),
              Text(v.phone!, style: TextStyle(color: Colors.grey[700])),
            ]),
          ],
        ],
      ),
    );
  }

  Widget _buildReviewList() {
    if (_loading) return const Center(child: CircularProgressIndicator(color: _gold));
    if (_error != null) return Center(child: Text(_error!, style: const TextStyle(color: Colors.red)));
    if (_reviews.isEmpty) {
      return const Center(child: Text('No reviews yet. Be the first!'));
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _reviews.length,
        itemBuilder: (ctx, i) => _ReviewCard(
          review: _reviews[i],
          onEdit: () async {
            final updated = await Navigator.push<bool>(
              context,
              MaterialPageRoute(builder: (_) => EditReviewScreen(review: _reviews[i])),
            );
            if (updated == true) _load();
          },
          onDelete: () => _deleteReview(_reviews[i]),
        ),
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final Review review;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ReviewCard({required this.review, required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(review.reviewerName,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
                _StarRating(rating: review.rating),
                IconButton(icon: const Icon(Icons.edit, size: 18), onPressed: onEdit, padding: EdgeInsets.zero),
                IconButton(
                    icon: const Icon(Icons.delete, size: 18, color: Colors.red),
                    onPressed: onDelete,
                    padding: EdgeInsets.zero),
              ],
            ),
            if (review.body != null && review.body!.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(review.body!),
            ],
            if (review.visitedOn != null) ...[
              const SizedBox(height: 6),
              Text('Visited: ${review.visitedOn}',
                  style: TextStyle(color: Colors.grey[600], fontSize: 12)),
            ],
          ],
        ),
      ),
    );
  }
}

class _StarRating extends StatelessWidget {
  final int rating;
  const _StarRating({required this.rating});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        5,
        (i) => Icon(
          i < rating ? Icons.star : Icons.star_border,
          size: 16,
          color: _gold,
        ),
      ),
    );
  }
}
