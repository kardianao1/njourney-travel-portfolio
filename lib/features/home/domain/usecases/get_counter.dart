import 'package:onjourney_mobile/features/home/domain/entities/counter.dart';
import 'package:onjourney_mobile/features/home/domain/repositories/counter_repository.dart';

class GetCounter {
  final CounterRepository repository;
  
  GetCounter(this.repository);
  
  Future<Counter> call() async {
    return await repository.getCounter();
  }
}
