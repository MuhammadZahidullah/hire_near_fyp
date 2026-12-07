import 'package:flutter/widgets.dart';
import 'package:flutter/material.dart';
import 'package:hire_near_fyp/features/category/domain/entities/category_worker_entity.dart';

class CategoryEntity {
  final String title;
  final IconData iconData;
  final Color color;
  final Color iconColor;
  final List<CategoryWorkerEntity> workers;
  const CategoryEntity({
    required this.color,
    required this.iconData,
    required this.title,
    required this.iconColor,
    required this.workers,
  });
}
