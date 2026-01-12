import 'package:onjourney_mobile/features/home/domain/entities/counter.dart';

abstract class CounterRepository {
  Future<Counter> getCounter();
  Future<Counter> incrementCounter(Counter counter);
  Future<Counter> decrementCounter(Counter counter);
}
