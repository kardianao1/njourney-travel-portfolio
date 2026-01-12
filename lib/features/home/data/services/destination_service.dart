import 'package:onjourney_mobile/core/api/api_client.dart';
import 'package:onjourney_mobile/features/home/data/models/destination_model.dart';

class DestinationService {
  static const String _popularDestinationsEndpoint = 
      '/travel/v2/travel-destinations/popular_destination/';

  static Future<List<DestinationModel>> getPopularDestinations() async {
    try {
      final response = await ApiClient.get(_popularDestinationsEndpoint);

      List<dynamic> destinationsData = [];
      
      // Check if response has 'data' key (common API pattern)
      if (response.containsKey('data') && response['data'] is List) {
        destinationsData = response['data'] as List<dynamic>;
      } 
      // Check if response has 'results' key (Django REST pattern)
      else if (response.containsKey('results') && response['results'] is List) {
        destinationsData = response['results'] as List<dynamic>;
      }
      // Check if the response itself is a list
      else if (response is List) {
        destinationsData = response as List<dynamic>;
      }
      // Single object response
      else {
        destinationsData = [response];
      }

      return destinationsData
          .map((json) => DestinationModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw DestinationServiceException('Failed to fetch popular destinations: $e');
    }
  }
}

class DestinationServiceException implements Exception {
  final String message;

  const DestinationServiceException(this.message);

  @override
  String toString() => 'DestinationServiceException: $message';
}
