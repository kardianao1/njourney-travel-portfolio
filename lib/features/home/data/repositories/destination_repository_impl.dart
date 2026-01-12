

import 'package:onjourney_mobile/features/home/data/services/destination_service.dart';
import 'package:onjourney_mobile/features/home/domain/entities/destination.dart';
import 'package:onjourney_mobile/features/home/domain/repositories/destination_repository.dart';

class DestinationRepositoryImpl implements DestinationRepository {

  const DestinationRepositoryImpl();

  @override
  Future<List<Destination>> getPopularDestinations() async {
    try {
      final destinations = await DestinationService.getPopularDestinations();
      return destinations.map((item) => item as Destination).toList();
    } catch (e) {
      throw DestinationRepositoryException('Failed to get popular destinations: $e');
    }
  }
}

class DestinationRepositoryException implements Exception {
  final String message;

  const DestinationRepositoryException(this.message);

  @override
  String toString() => 'DestinationRepositoryException: $message';
}
