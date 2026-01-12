import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:onjourney_mobile/features/home/data/models/destination_model.dart';
import 'package:onjourney_mobile/features/travel_agent_portfolio/presentation/pages/reviews_page.dart';
import 'package:onjourney_mobile/models/travel_agent_model.dart';
import 'package:onjourney_mobile/models/travel_package_model.dart';
import 'package:onjourney_mobile/features/home/data/models/vehicle_master_model.dart'; 

class ApiService {
  // Base URL Server
  final String baseUrl = "https://prd.onjourney.id"; 

  // Token Bearer
  final String userToken = "token api";

  // Ambil Daftar Travel Agent
  Future<List<TravelAgentModel>> getTravelAgents() async {
    final url = Uri.parse('$baseUrl/travel/travelagents/');
    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $userToken',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseBody = jsonDecode(response.body);
        final List<dynamic> data = responseBody['results'] ?? responseBody['data'] ?? [];
        return data.map((json) => TravelAgentModel.fromJson(json)).toList();
      } else {
        throw Exception('Gagal memuat data agent');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // Ambil Detail Agent
  Future<TravelAgentModel> getAgentDetail(int id) async {
    final url = Uri.parse('$baseUrl/travel/travelagents/$id/');
    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $userToken',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return TravelAgentModel.fromJson(data);
      } else {
        throw Exception('Gagal load detail agent');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // Ambil Paket berdasarkan ID Agent
    Future<List<TravelPackageModel>> getPackagesByAgentId(int agentId) async {
      // TAMBAHKAN ?limit=100 di akhir URL agar mengambil lebih banyak data untuk difilter
      final url = Uri.parse('$baseUrl/traveller-client-area/list_travel_packages/?limit=100');

      try {
        final response = await http.get(
          url,
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $userToken',
          },
        );

        if (response.statusCode == 200) {
          final Map<String, dynamic> responseBody = jsonDecode(response.body);
          
          // Ambil list dari key 'results' (sesuai standar API OnJourney)
          final List<dynamic> data = responseBody['results'] ?? [];

          // Filter: Hanya ambil paket yang agentId-nya cocok dengan halaman yang dibuka
          return data
              .map((json) => TravelPackageModel.fromJson(json))
              .where((pkg) => pkg.agentId == agentId)
              .toList();
        } else {
          return [];
        }
      } catch (e) {
        return [];
      }
    }
  
  // PERBAIKAN FUNGSI INI (Menggunakan http, bukan _dio)
  Future<TravelPackageModel> getPackageDetail(int id) async {
    final url = Uri.parse('$baseUrl/tp-travel-packages/$id/');
    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $userToken',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return TravelPackageModel.fromJson(data);
      } else {
        throw Exception('Gagal memuat detail paket. Status: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception("Gagal memuat detail paket: $e");
    }
  }

  Future<List<DestinationModel>> getAllDestinations() async {
    final url = Uri.parse('$baseUrl/traveller-client-area/list_destinations/');
    try {
      final response = await http.get(url, headers: {
        'Authorization': 'Bearer $userToken',
      });

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseBody = jsonDecode(response.body);
        final List<dynamic> data = responseBody['results'] ?? [];
        return data.map((json) => DestinationModel.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }
  // 1. Ambil daftar kendaraan dari database
Future<List<String>> getVehicles() async {
  final url = Uri.parse('$baseUrl/common_data/vehicle_master/no_pagination/');
  try {
    final response = await http.get(url, headers: {'Authorization': 'Bearer $userToken'});
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((json) => json['name'].toString()).toList();
    }
    return ["Standard Car"]; // Fallback jika gagal
  } catch (e) {
    return ["Standard Car"];
  }
}

// 2. Buat Header Rencana (POST)
Future<int?> createCustomPlan({
  required String name,
  required int guests,
  required int stars,
  required bool includeMeals,
  required bool includeHotel,
}) async {
  final url = Uri.parse('$baseUrl/custom-planner/create_plan/');
  try {
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $userToken',
      },
      body: jsonEncode({
        "name": name,
        "include_meals": includeMeals,
        "include_hotels": includeHotel,
        "hotel_star_rating": stars,
        "total_guest": guests,
        "trip_length": 1, // Default 1 hari dulu
        "trip_start": "2025-12-30" // Dummy date
      }),
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['id']; // Ambil ID Plan yang baru dibuat
    }
    return null;
  } catch (e) {
    return null;
  }
}

// 3. Masukkan Destinasi ke dalam Plan (PUT)
Future<bool> addDestinationToPlan(int planId, int destinationId) async {
  final url = Uri.parse('$baseUrl/custom-planner/$planId/add_destination/');
  try {
    final response = await http.put(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $userToken',
      },
      body: jsonEncode({"destination_id": destinationId}),
    );
    return response.statusCode == 200;
  } catch (e) {
    return false;
  }
}

  Future<List<ReviewModel>> getPackageReviews(int packageId) async {
   final url = Uri.parse('$baseUrl/traveller-explore/$packageId/get_package_reviews/');
   try {
    final response = await http.get(url, headers: {
      'Authorization': 'Bearer $userToken',
    });

    if (response.statusCode == 200) {
      final Map<String, dynamic> responseBody = jsonDecode(response.body);
      // Sesuai JSON Anda, data ada di dalam key 'data'
      final List<dynamic> reviewsJson = responseBody['data'] ?? [];
      return reviewsJson.map((json) => ReviewModel.fromJson(json)).toList();
    }
    return [];
   } catch (e) {
    return [];
  }
  
}
  Future<bool> bookPackage({
  required int packageId,
  required int totalGuest,
  required String startDate,
}) async {
  final url = Uri.parse('$baseUrl/tp-bookings-client/book_packages/');
  try {
    // KITA IKUTI INSTRUKSI ERROR: Gunakan 'package_id'
    final Map<String, dynamic> bodyData = {
      "package_id": packageId,       // Balikkan ke package_id
      "guest": totalGuest,           // Sesuai schema
      "start_at": startDate,         // Sesuai schema
      "is_itinerary_booking": false, // Tambahan keamanan
    };

    print("DEBUG: Mencoba kirim ulang data => ${jsonEncode(bodyData)}");

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $userToken',
        'Accept': 'application/json',
      },
      body: jsonEncode(bodyData),
    );

    print("DEBUG: Status Terbaru => ${response.statusCode}");
    print("DEBUG: Respon Terbaru => ${response.body}");

    // Jika 201 (Created) berarti SUKSES BESAR!
    return response.statusCode == 201 || response.statusCode == 200;
  } catch (e) {
    print("DEBUG: Error Catch => $e");
    return false;
  }
}

Future<List<VehicleMasterModel>> getVehicleMaster() async {
    final url = Uri.parse('$baseUrl/common_data/vehicle_master/no_pagination/');
    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $userToken',
        },
      );

      if (response.statusCode == 200) {
        // Decode body sebagai List
        List data = jsonDecode(response.body);
        return data.map((json) => VehicleMasterModel.fromJson(json)).toList();
      } else {
        return [];
      }
    } catch (e) {
      print("Error Vehicle API: $e");
      return [];
    }
  }

  // 2. Master Destinasi
Future<List<String>> getMasterDestinations() async {
  final url = Uri.parse('$baseUrl/common_data/destinations/all_without_pagination/');
  try {
    final res = await http.get(url, headers: {'Authorization': 'Bearer $userToken'});
    if (res.statusCode == 200) {
      var decoded = jsonDecode(res.body);
      List rawList = (decoded is List) ? decoded : (decoded['data'] ?? decoded['results'] ?? []);
      return rawList.map((json) => json['name'].toString()).toList();
    }
    return ["Bali"];
  } catch (e) { return ["Bali"]; }
}

  //UNTUK FILTER
  // 1. Master Negara
Future<List<String>> getMasterCountries() async {
  final url = Uri.parse('$baseUrl/common_data/countries/all_without_pagination/');
  try {
    final res = await http.get(url, headers: {'Authorization': 'Bearer $userToken'});
    if (res.statusCode == 200) {
      var decoded = jsonDecode(res.body);
      // Backend OnJourney sering kirim List langsung atau di dalam key 'results'/'data'
      List rawList = (decoded is List) ? decoded : (decoded['results'] ?? decoded['data'] ?? []);
      
      List<String> results = rawList.map((json) => json['name'].toString()).toList();
      print("API Master Countries: Berhasil ambil ${results.length} negara");
      return results;
    }
    return ["Indonesia"]; 
  } catch (e) { return ["Indonesia"]; }
}

// 2. Master Bahasa
Future<List<Map<String, String>>> getMasterLanguages() async {
  final url = Uri.parse('$baseUrl/common_data/languages/all_without_pagination/');
  try {
    final res = await http.get(url, headers: {'Authorization': 'Bearer $userToken'});
    if (res.statusCode == 200) {
      var decoded = jsonDecode(res.body);
      List rawList = (decoded is List) ? decoded : (decoded['results'] ?? decoded['data'] ?? []);
      
      List<Map<String, String>> results = rawList.map((json) => {
        "name": json['name'].toString(),
        "code": json['code']?.toString() ?? "??",
      }).toList();
      print("API Master Languages: Berhasil ambil ${results.length} bahasa");
      return results;
    }
    return [{"name": "English", "code": "EN"}];
  } catch (e) { return []; }
}

// 3. Master Mata Uang
Future<List<String>> getMasterCurrencies() async {
  final url = Uri.parse('$baseUrl/common_data/currencies/all_without_pagination/');
  try {
    final res = await http.get(url, headers: {'Authorization': 'Bearer $userToken'});
    if (res.statusCode == 200) {
      var decoded = jsonDecode(res.body);
      List rawList = (decoded is List) ? decoded : (decoded['results'] ?? decoded['data'] ?? []);
      
      List<String> results = rawList.map((json) => "${json['code']} (${json['name']})").toList();
      print("API Master Currencies: Berhasil ambil ${results.length} mata uang");
      return results;
    }
    return ["IDR (Indonesian Rupiah)"];
  } catch (e) { return ["IDR (Indonesian Rupiah)"]; }
}
  
}