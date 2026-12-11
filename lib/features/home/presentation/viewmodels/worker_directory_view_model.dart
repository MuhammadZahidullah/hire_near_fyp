import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hire_near_fyp/features/auth/domain/entities/user_entity.dart';
import 'package:hire_near_fyp/features/profile/domain/usecases/user_usecases.dart';

/// How a list of workers can be ordered.
enum WorkerSort { recommended, popular, topRated, priceLow, priceHigh }

extension WorkerSortLabel on WorkerSort {
  String get label {
    switch (this) {
      case WorkerSort.recommended:
        return 'Recommended';
      case WorkerSort.popular:
        return 'Most Popular';
      case WorkerSort.topRated:
        return 'Top Rated';
      case WorkerSort.priceLow:
        return 'Price: Low to High';
      case WorkerSort.priceHigh:
        return 'Price: High to Low';
    }
  }
}

/// Popularity score from 0 to 1: completed jobs count most (50%), then
/// rating (40%), then number of reviews (10%). Counts are softened with
/// n / (n + 10) so one worker with hundreds of jobs does not dwarf everyone.
double popularityScore(UserEntity w) {
  final jobs = w.jobsCompleted / (w.jobsCompleted + 10);
  final rating = (w.rating / 5.0).clamp(0.0, 1.0).toDouble();
  final reviews = w.reviewCount / (w.reviewCount + 10);
  return jobs * 0.50 + rating * 0.40 + reviews * 0.10;
}

/// Most popular first. Ties: more jobs, higher rating, more reviews, name.
int comparePopularity(UserEntity a, UserEntity b) {
  final byScore = popularityScore(b).compareTo(popularityScore(a));
  if (byScore != 0) return byScore;
  final byJobs = b.jobsCompleted.compareTo(a.jobsCompleted);
  if (byJobs != 0) return byJobs;
  final byRating = b.rating.compareTo(a.rating);
  if (byRating != 0) return byRating;
  final byReviews = b.reviewCount.compareTo(a.reviewCount);
  if (byReviews != 0) return byReviews;
  return a.name.toLowerCase().compareTo(b.name.toLowerCase());
}

/// Filters and sorts [workers]. Kept as a plain function so it is easy to
/// test.
List<UserEntity> filterWorkers(
  List<UserEntity> workers, {
  String? skill,
  String query = '',
  String? city,
  WorkerSort sort = WorkerSort.recommended,
}) {
  final q = query.trim().toLowerCase();
  final list = workers.where((w) {
    if (skill != null && w.skill != skill) return false;
    if (q.isNotEmpty) {
      final haystack = [
        w.name,
        w.skill ?? '',
        w.city,
        w.area,
        ...w.services,
      ].join(' ').toLowerCase();
      if (!haystack.contains(q)) return false;
    }
    return true;
  }).toList();

  int recommended(UserEntity a, UserEntity b) {
    // Same city first, then online, then rating.
    if (city != null && city.isNotEmpty) {
      final ac = a.city == city ? 0 : 1;
      final bc = b.city == city ? 0 : 1;
      if (ac != bc) return ac - bc;
    }
    if (a.isOnline != b.isOnline) return a.isOnline ? -1 : 1;
    return b.rating.compareTo(a.rating);
  }

  switch (sort) {
    case WorkerSort.recommended:
      list.sort(recommended);
      break;
    case WorkerSort.popular:
      list.sort(comparePopularity);
      break;
    case WorkerSort.topRated:
      list.sort((a, b) => b.rating.compareTo(a.rating));
      break;
    case WorkerSort.priceLow:
      list.sort((a, b) => a.priceOrZero.compareTo(b.priceOrZero));
      break;
    case WorkerSort.priceHigh:
      list.sort((a, b) => b.priceOrZero.compareTo(a.priceOrZero));
      break;
  }
  return list;
}

/// Every worker profile, kept live, for Home, search and categories.
class WorkerDirectoryViewModel extends ChangeNotifier {
  final WatchWorkers _watchWorkers;
  final WatchUser _watchUser;

  WorkerDirectoryViewModel({
    required WatchWorkers watchWorkers,
    required WatchUser watchUser,
  }) : _watchWorkers = watchWorkers,
       _watchUser = watchUser;

  List<UserEntity> _workers = [];
  StreamSubscription<List<UserEntity>>? _sub;
  String _myId = '';
  bool _loaded = false;
  String _selectedCity = 'Islamabad';

  bool get loaded => _loaded;
  String get selectedCity => _selectedCity;

  /// Workers customers can book: everyone except the signed-in user,
  /// and only once they have set a profession and a price.
  List<UserEntity> get workers => _workers
      .where((w) => w.id != _myId && w.hasWorkerProfile)
      .toList();

  /// Top 5 across all cities, ranked by [popularityScore].
  List<UserEntity> get popular =>
      (List.of(workers)..sort(comparePopularity)).take(5).toList();

  List<UserEntity> get nearby =>
      filterWorkers(workers, city: _selectedCity);

  void start(String myId) {
    _myId = myId;
    if (_sub != null) return;
    _sub = _watchWorkers().listen((list) {
      _workers = list;
      _loaded = true;
      notifyListeners();
    }, onError: (Object e) => debugPrint('Workers stream error: $e'));
  }

  void stop() {
    _sub?.cancel();
    _sub = null;
    _workers = [];
    _loaded = false;
  }

  void selectCity(String city) {
    _selectedCity = city;
    notifyListeners();
  }

  UserEntity? byId(String id) {
    for (final w in _workers) {
      if (w.id == id) return w;
    }
    return null;
  }

  /// Live profile of one worker.
  Stream<UserEntity?> watchWorker(String id) => _watchUser(id);

  List<UserEntity> search({
    String? skill,
    String query = '',
    WorkerSort sort = WorkerSort.recommended,
  }) => filterWorkers(
    workers,
    skill: skill,
    query: query,
    city: _selectedCity,
    sort: sort,
  );

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
