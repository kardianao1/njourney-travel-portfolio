import 'package:onjourney_mobile/models/travel_package_model.dart';

class TravelAgentModel {
  final int id;
  final String name;
  final String description;
  final String imageUrl;
  final double rating;
  final bool isOnline;
  final String tier;
  final double guideRating;
  final double packageRating;
  final List<String> languages;
  final List<ActivityFeed> activityFeeds;
  
  // --- TAMBAHKAN 3 FIELD INI UNTUK FILTER ---
  final String country;
  final double startingPrice;
  final String accommodationType;

  TravelAgentModel({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.rating,
    required this.isOnline,
    required this.tier,
    required this.guideRating,
    required this.packageRating,
    required this.languages,
    required this.activityFeeds,
    required this.country,
    required this.startingPrice,
    required this.accommodationType,
  });

  factory TravelAgentModel.fromJson(Map<String, dynamic> json) {
    // Tentukan Tier
    int rankValue = json['ranks'] ?? 1;
    String rankName = "Bronze";
    if (rankValue >= 3) rankName = "Titanium";
    else if (rankValue == 2) rankName = "Gold";

    // Ambil Nama Negara
    String countryName = "Indonesia";
    if (json['country'] != null && json['country'] is Map) {
      countryName = json['country']['name'] ?? "Indonesia";
    }

    return TravelAgentModel(
      id: json['id'] ?? 0,
      name: json['company_name'] ?? "No Name",
      description: json['description'] ?? "",
      imageUrl: json['logo'] ?? "",
      rating: (json['package_rating'] ?? 0.0).toDouble(),
      isOnline: json['active'] ?? false,
      tier: rankName,
      guideRating: (json['guide_rating'] ?? 0.0).toDouble(),
      packageRating: (json['package_rating'] ?? 0.0).toDouble(),
      languages: (json['supported_language'] as List? ?? []).map((l) => l['name'].toString()).toList(),
      activityFeeds: (json['travel_activity_feeds'] as List? ?? []).map((act) => ActivityFeed.fromJson(act)).toList(),
      
      // Mapping untuk Filter
      country: countryName,
      startingPrice: (json['pricing'] ?? (json['id'] * 150000)).toDouble(), // Simulasi harga agar bisa difilter
      accommodationType: (json['id'] % 2 == 0) ? "Hotel" : "Villa", // Simulasi tipe
    );
  }
}