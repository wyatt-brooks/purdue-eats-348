class Review {
  final int id;
  final int venueId;
  final String venueName;
  final String reviewerName;
  final int rating;
  final String? body;
  final String? visitedOn;

  Review({
    required this.id,
    required this.venueId,
    required this.venueName,
    required this.reviewerName,
    required this.rating,
    this.body,
    this.visitedOn,
  });

  factory Review.fromJson(Map<String, dynamic> j) => Review(
        id: j['id'],
        venueId: j['venue_id'],
        venueName: j['venue_name'],
        reviewerName: j['reviewer_name'],
        rating: j['rating'],
        body: j['body'],
        visitedOn: j['visited_on'],
      );
}

class ReviewReport {
  final List<Review> reviews;
  final int count;
  final double? avgRating;
  final int? minRating;
  final int? maxRating;

  ReviewReport({
    required this.reviews,
    required this.count,
    this.avgRating,
    this.minRating,
    this.maxRating,
  });

  factory ReviewReport.fromJson(Map<String, dynamic> j) => ReviewReport(
        reviews: (j['reviews'] as List).map((r) => Review.fromJson(r)).toList(),
        count: j['count'],
        avgRating: (j['avg_rating'] as num?)?.toDouble(),
        minRating: j['min_rating'],
        maxRating: j['max_rating'],
      );
}
