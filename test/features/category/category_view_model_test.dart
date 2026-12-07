import 'package:flutter_test/flutter_test.dart';
import 'package:hire_near_fyp/features/category/domain/entities/category_worker_entity.dart';
import 'package:hire_near_fyp/features/category/presentation/viewmodels/category_view_model.dart';

CategoryWorkerEntity _worker(
  int id,
  double rating,
  String distance,
  int price,
) => CategoryWorkerEntity(
  id: id,
  name: 'Worker $id',
  role: 'Plumber',
  rating: rating,
  distance: distance,
  imageUrl: '',
  isVerified: true,
  price: price,
  reviews: 0,
);

void main() {
  final workers = [
    _worker(1, 4.2, '5.0 KM', 800),
    _worker(2, 4.9, '1.2 KM', 400),
    _worker(3, 4.5, '3.4 KM', 600),
  ];
  List<int> ids(List<CategoryWorkerEntity> list) =>
      list.map((w) => w.id).toList();

  test('filters sort the workers', () {
    final vm = CategoryViewModel();

    expect(ids(vm.getSortedWorkers(workers)), [1, 2, 3]);

    vm.setFilter('Nearby');
    expect(ids(vm.getSortedWorkers(workers)), [2, 3, 1]);

    vm.setFilter('Top Rated');
    expect(ids(vm.getSortedWorkers(workers)), [2, 3, 1]);

    vm.setFilter('Low to High');
    expect(ids(vm.getSortedWorkers(workers)), [2, 3, 1]);

    vm.setFilter('High to Low');
    expect(ids(vm.getSortedWorkers(workers)), [1, 3, 2]);
  });

  test('sorting does not change the original list', () {
    final vm = CategoryViewModel()..setFilter('Top Rated');
    vm.getSortedWorkers(workers);
    expect(ids(workers), [1, 2, 3]);
  });
}
