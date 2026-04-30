class Venue {
  final int id;
  final String name;
  final String address;
  final int categoryId;
  final String categoryName;
  final String? phone;
  final String? website;

  Venue({
    required this.id,
    required this.name,
    required this.address,
    required this.categoryId,
    required this.categoryName,
    this.phone,
    this.website,
  });

  factory Venue.fromJson(Map<String, dynamic> j) => Venue(
        id: j['id'],
        name: j['name'],
        address: j['address'],
        categoryId: j['category_id'],
        categoryName: j['category_name'],
        phone: j['phone'],
        website: j['website'],
      );
}
