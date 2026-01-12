class TravelPackageModel {
  final int id;
  final String name;
  final String description;
  final double price;
  final int durationDays;
  final String thumbnailUrl;
  final List<String> categories;
  
  // Rating Data
  final double packageRating;      
  final double agentRating;        
  final double agentGuideRating;   
  
  // Agent Data
  final int agentId;
  final String agentName;
  final String? agentLogo;
  final int agentRank; 
  final List<String> languages;

  // --- FIELD YANG DIBUTUHKAN UI (CEK INI) ---
  final bool includeHotel;     
  final bool includeFood;      
  final String transportType;  
  final String carbonFootprint;
  
  final List<String> destinations; 
  final List<ActivityFeed> activityFeeds; 

  TravelPackageModel({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.durationDays,
    required this.thumbnailUrl,
    required this.categories,
    required this.packageRating,
    required this.agentRating,
    required this.agentGuideRating,
    required this.agentId,
    required this.agentName,
    this.agentLogo,
    required this.agentRank,
    required this.languages,
    required this.includeHotel,      // Pastikan ada
    required this.includeFood,       // Pastikan ada
    required this.transportType,     // Pastikan ada
    required this.carbonFootprint,   // Pastikan ada
    required this.destinations,
    required this.activityFeeds,
  });

  factory TravelPackageModel.fromJson(Map<String, dynamic> json) {
    var agent = json['travel_agent'] ?? {};
    
    return TravelPackageModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? "No Title",
      description: json['desc'] ?? "",
      price: (json['pricing'] ?? 0).toDouble(),
      durationDays: json['duration'] ?? 1,
      thumbnailUrl: json['thumbnail'] ?? "",
      categories: (json['categories'] as List? ?? []).map((c) => c['name'].toString()).toList(),
      packageRating: (json['package_rating'] ?? 0.0).toDouble(),
      agentRating: (agent['package_rating'] ?? 0.0).toDouble(),
      agentGuideRating: (agent['guide_rating'] ?? 0.0).toDouble(),
      agentId: agent['id'] ?? 0,
      agentName: agent['company_name'] ?? "Unknown Agent",
      agentLogo: agent['logo'],
      agentRank: agent['ranks'] ?? 1,
      languages: (agent['supported_language'] as List? ?? []).map((l) => l['name'].toString()).toList(),

      // MAPPING FIELD UNTUK UI
      includeHotel: json['include_hotels'] ?? false, 
      includeFood: json['include_foods'] ?? false,   
      transportType: json['transport_type'] ?? "Standard Car",
      carbonFootprint: "5 kg CO₂e", // Default value
      
      destinations: (json['categories'] as List? ?? []).map((c) => c['name'].toString()).toList(),
      activityFeeds: (agent['travel_activity_feeds'] as List? ?? []).map((act) => ActivityFeed.fromJson(act)).toList(),
    );
  }
}

class ActivityFeed {
  final String title;
  final String image;
  ActivityFeed({required this.title, required this.image});
  factory ActivityFeed.fromJson(Map<String, dynamic> json) {
    return ActivityFeed(
      title: json['title'] ?? "",
      image: json['image'] ?? "",
    );
  }
}