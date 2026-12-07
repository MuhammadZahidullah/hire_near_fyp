import 'package:flutter/material.dart';
import 'package:hire_near_fyp/features/category/domain/entities/category_worker_entity.dart';
import 'package:hire_near_fyp/features/home/domain/entities/popular_worker_entity.dart';

class SearchViewModel extends ChangeNotifier {
  // State
  String _searchQuery = '';
  bool _isSearching = false;

  // Getters
  String get searchQuery => _searchQuery;
  bool get isSearching => _isSearching;

  // Filter HomeScreen workers
  List<PopularWorkerEntity> getFilteredWorkers(List<PopularWorkerEntity> workers) {
    if (_searchQuery.isEmpty) return workers;

    return workers
        .where(
          (worker) =>
              worker.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              worker.role.toLowerCase().contains(_searchQuery.toLowerCase()),
        )
        .toList();
  }

  // Filter CategoryScreen workers
  List<CategoryWorkerEntity> getFilteredCategoryWorkers(
    List<CategoryWorkerEntity> workers,
  ) {
    if (_searchQuery.isEmpty) return workers;

    return workers
        .where(
          (worker) =>
              worker.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              worker.role.toLowerCase().contains(_searchQuery.toLowerCase()),
        )
        .toList();
  }

  // Methods
  void updateQuery(String query) {
    _searchQuery = query;
    _isSearching = query.isNotEmpty;
    notifyListeners();
  }

  void clearSearch() {
    _searchQuery = '';
    _isSearching = false;
    notifyListeners();
  }
}
