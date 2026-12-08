import 'package:flutter_test/flutter_test.dart';
import 'package:hire_near_fyp/features/auth/domain/entities/user_entity.dart';
import 'package:hire_near_fyp/features/home/presentation/viewmodels/worker_directory_view_model.dart';

UserEntity _worker(
  String id, {
  required String skill,
  required double rating,
  required int price,
  String city = 'Islamabad',
  bool online = false,
}) => UserEntity(
  id: id,
  name: 'Worker $id',
  email: '$id@example.com',
  phone: '000',
  location: city,
  city: city,
  activeRole: 'worker',
  isWorker: true,
  skill: skill,
  rating: rating,
  price: price,
  isOnline: online,
);

void main() {
  final workers = [
    _worker('1', skill: 'Plumber', rating: 4.2, price: 800),
    _worker('2', skill: 'Electrician', rating: 4.9, price: 400, online: true),
    _worker('3', skill: 'Plumber', rating: 4.5, price: 600, city: 'Lahore'),
  ];
  List<String> ids(List<UserEntity> list) => list.map((w) => w.id).toList();

  test('filters by skill', () {
    expect(ids(filterWorkers(workers, skill: 'Plumber')), ['3', '1']);
  });

  test('searches name, skill and city', () {
    expect(ids(filterWorkers(workers, query: 'lahore')), ['3']);
    expect(ids(filterWorkers(workers, query: 'electric')), ['2']);
  });

  test('sorts by rating and price', () {
    expect(ids(filterWorkers(workers, sort: WorkerSort.topRated)), ['2', '3', '1']);
    expect(ids(filterWorkers(workers, sort: WorkerSort.priceLow)), ['2', '3', '1']);
    expect(ids(filterWorkers(workers, sort: WorkerSort.priceHigh)), ['1', '3', '2']);
  });

  test('recommended puts the chosen city and online workers first', () {
    expect(ids(filterWorkers(workers, city: 'Islamabad')), ['2', '1', '3']);
  });
}
