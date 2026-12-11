import 'package:flutter_test/flutter_test.dart';
import 'package:hire_near_fyp/features/auth/domain/entities/user_entity.dart';
import 'package:hire_near_fyp/features/home/presentation/viewmodels/worker_directory_view_model.dart';

UserEntity _worker(
  String id, {
  double rating = 0,
  int jobs = 0,
  int reviews = 0,
}) => UserEntity(
  id: id,
  name: 'Worker $id',
  email: '$id@example.com',
  phone: '000',
  location: 'Islamabad',
  city: 'Islamabad',
  activeRole: 'worker',
  isWorker: true,
  skill: 'Plumber',
  price: 500,
  rating: rating,
  jobsCompleted: jobs,
  reviewCount: reviews,
);

void main() {
  test('completed jobs count more than a perfect rating with no work', () {
    final busy = _worker('busy', rating: 4.2, jobs: 40, reviews: 20);
    final fresh = _worker('fresh', rating: 5.0, jobs: 1, reviews: 1);
    expect(popularityScore(busy), greaterThan(popularityScore(fresh)));
  });

  test('score stays between 0 and 1', () {
    expect(popularityScore(_worker('a')), 0);
    final top = _worker('b', rating: 5, jobs: 100000, reviews: 100000);
    expect(popularityScore(top), lessThanOrEqualTo(1));
  });

  test('popular sort orders by score, then name on ties', () {
    final list = [
      _worker('c'),
      _worker('a', rating: 4.8, jobs: 12, reviews: 8),
      _worker('b'),
    ]..sort(comparePopularity);
    expect(list.map((w) => w.id), ['a', 'b', 'c']);
  });
}
