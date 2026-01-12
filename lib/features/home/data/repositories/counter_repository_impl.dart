import 'package:onjourney_mobile/features/home/domain/entities/counter.dart';
import 'package:onjourney_mobile/features/home/domain/repositories/counter_repository.dart';
import 'package:onjourney_mobile/features/home/data/models/counter_model.dart';

class CounterRepositoryImpl implements CounterRepository {
  CounterModel _counter = const CounterModel(value: 0);
  
  @override
  Future<Counter> getCounter() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _counter;
  }
  
  @override
  Future<Counter> incrementCounter(Counter counter) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _counter = CounterModel(value: counter.value + 1);
    return _counter;
  }
  
  @override
  Future<Counter> decrementCounter(Counter counter) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _counter = CounterModel(value: counter.value - 1);
    return _counter;
  }
}
