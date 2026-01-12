import 'package:onjourney_mobile/features/home/domain/entities/counter.dart';
import 'package:onjourney_mobile/features/home/domain/repositories/counter_repository.dart';

class IncrementCounter {
  final CounterRepository repository;
  
  IncrementCounter(this.repository);
  
  Future<Counter> call(Counter counter) async {
    return await repository.incrementCounter(counter);
  }
}
