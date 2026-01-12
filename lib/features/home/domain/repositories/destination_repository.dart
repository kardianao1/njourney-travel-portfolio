import 'package:onjourney_mobile/features/home/domain/entities/destination.dart';

abstract class DestinationRepository {
  Future<List<Destination>> getPopularDestinations();
}
