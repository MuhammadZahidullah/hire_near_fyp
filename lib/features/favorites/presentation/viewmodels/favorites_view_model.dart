import 'package:flutter/material.dart';
import 'package:hire_near_fyp/features/category/domain/entities/category_worker_entity.dart';

class FavoritesViewModel extends ChangeNotifier {
  // State
  final List<CategoryWorkerEntity> _favorites = [];

  // Getters
  List<CategoryWorkerEntity> get favorites => _favorites;

  int get favoritesCount => _favorites.length;

  // Check if worker is favorite
  bool isFavorite(int workerId) {
    return _favorites.any((w) => w.id == workerId);
  }

  // Toggle favorite
  void toggleFavorite(CategoryWorkerEntity worker) {
    if (isFavorite(worker.id)) {
      // remove
      _favorites.removeWhere((w) => w.id == worker.id);
    } else {
      // add
      _favorites.add(worker);
    }
    notifyListeners();
  }

  // Clear all favorites
  void clearFavorites() {
    _favorites.clear();
    notifyListeners();
  }
}
