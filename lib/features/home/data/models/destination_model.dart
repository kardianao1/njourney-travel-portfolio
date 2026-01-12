class DestinationModel {
  final int id;
  final String name;
  final String description;
  final String thumbnailUrl;
  final String cityName;
  // 1. TARUH DI SINI SEBAGAI FIELD
  final List<String> galleryImages; 

  DestinationModel({
    required this.id,
    required this.name,
    required this.description,
    required this.thumbnailUrl,
    required this.cityName,
    // 2. TAMBAHKAN DI CONSTRUCTOR
    required this.galleryImages,
  });

  factory DestinationModel.fromJson(Map<String, dynamic> json) {
    // LOGIKA UNTUK MENGAMBIL LIST GAMBAR DARI JSON 'pictures'
    List<String> images = [];
    if (json['pictures'] != null && json['pictures'] is List) {
      images = (json['pictures'] as List)
          .map((img) => img['file'].toString()) // Ambil field 'file' dari tiap object pictures
          .toList();
    }

    // Ambil Nama Kota (Pengecekan ketat agar tidak null)
    String cityResult = "Bali";
    if (json['city'] != null && json['city'] is Map) {
      cityResult = json['city']['name']?.toString() ?? "Bali";
    } else if (json['state'] != null && json['state'] is Map) {
      cityResult = json['state']['name']?.toString() ?? "Bali";
    }

    return DestinationModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? "Destinasi",
      description: json['descriptions'] ?? "",
      thumbnailUrl: (json['thumbnail'] != null && json['thumbnail']['file'] != null)
          ? json['thumbnail']['file'].toString()
          : (images.isNotEmpty ? images[0] : ""), // Jika thumbnail null, pakai gambar pertama dari gallery
      cityName: json['city'] != null 
    ? json['city']['name']?.toString() ?? "Bali" 
    : json['address']?.toString().split(',').last.trim() ?? "Bali",
      // 3. MASUKKAN HASIL MAPPING KE MODEL
      galleryImages: images, 
    );
  }
}