import 'package:onjourney_mobile/features/home/domain/entities/counter.dart';
import 'package:onjourney_mobile/features/home/domain/repositories/counter_repository.dart';

class DecrementCounter {
  final CounterRepository repository;
  
  DecrementCounter(this.repository);
  
  Future<Counter> call(Counter counter) async {
    return await repository.decrementCounter(counter);
  }
}
