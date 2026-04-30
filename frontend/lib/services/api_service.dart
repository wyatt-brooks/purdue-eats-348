import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/category.dart';
import '../models/venue.dart';
import '../models/review.dart';

const String _base = 'http://10.0.2.2:8000';

Future<List<Category>> fetchCategories() async {
  final res = await http.get(Uri.parse('$_base/categories'));
  _check(res);
  return (jsonDecode(res.body) as List).map((j) => Category.fromJson(j)).toList();
}

Future<List<Venue>> fetchVenues({int? categoryId}) async {
  final params = categoryId != null ? {'category_id': '$categoryId'} : <String, String>{};
  final res = await http.get(Uri.parse('$_base/venues').replace(queryParameters: params));
  _check(res);
  return (jsonDecode(res.body) as List).map((j) => Venue.fromJson(j)).toList();
}

Future<Venue> createVenue(Map<String, dynamic> body) async {
  final res = await http.post(
    Uri.parse('$_base/venues'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode(body),
  );
  _check(res, expected: 201);
  return Venue.fromJson(jsonDecode(res.body));
}

Future<Venue> updateVenue(int id, Map<String, dynamic> body) async {
  final res = await http.put(
    Uri.parse('$_base/venues/$id'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode(body),
  );
  _check(res);
  return Venue.fromJson(jsonDecode(res.body));
}

Future<void> deleteVenue(int id) async {
  final res = await http.delete(Uri.parse('$_base/venues/$id'));
  _check(res, expected: 204);
}

Future<List<Review>> fetchReviews({int? venueId}) async {
  final params = venueId != null ? {'venue_id': '$venueId'} : <String, String>{};
  final res = await http.get(Uri.parse('$_base/reviews').replace(queryParameters: params));
  _check(res);
  return (jsonDecode(res.body) as List).map((j) => Review.fromJson(j)).toList();
}

Future<ReviewReport> fetchReport({
  int? minRating,
  int? maxRating,
  int? categoryId,
  int? venueId,
}) async {
  final params = <String, String>{};
  if (minRating != null) params['min_rating'] = '$minRating';
  if (maxRating != null) params['max_rating'] = '$maxRating';
  if (categoryId != null) params['category_id'] = '$categoryId';
  if (venueId != null) params['venue_id'] = '$venueId';
  final res = await http.get(Uri.parse('$_base/reviews/report').replace(queryParameters: params));
  _check(res);
  return ReviewReport.fromJson(jsonDecode(res.body));
}

Future<Review> createReview(Map<String, dynamic> body) async {
  final res = await http.post(
    Uri.parse('$_base/reviews'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode(body),
  );
  _check(res, expected: 201);
  return Review.fromJson(jsonDecode(res.body));
}

Future<Review> updateReview(int id, Map<String, dynamic> body) async {
  final res = await http.put(
    Uri.parse('$_base/reviews/$id'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode(body),
  );
  _check(res);
  return Review.fromJson(jsonDecode(res.body));
}

Future<void> deleteReview(int id) async {
  final res = await http.delete(Uri.parse('$_base/reviews/$id'));
  _check(res, expected: 204);
}


void _check(http.Response res, {int expected = 200}) {
  if (res.statusCode != expected) {
    throw Exception('HTTP ${res.statusCode}: ${res.body}');
  }
}
