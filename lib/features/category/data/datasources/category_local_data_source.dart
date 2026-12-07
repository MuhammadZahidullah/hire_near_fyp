import 'package:flutter/material.dart';
import 'package:hire_near_fyp/features/category/domain/entities/category_entity.dart';
import 'package:hire_near_fyp/features/category/data/datasources/category_worker_local_data_source.dart';

class CategoryLocalDataSource {
  static List<CategoryEntity> categories = [
    CategoryEntity(
      color: Color(0xFFEDE7F6),
      iconData: Icons.maps_home_work_rounded,
      title: 'Messon',
      iconColor: Color(0xFF7C3AED),
      workers: CategoryWorkerLocalDataSource.messons,
    ),
    CategoryEntity(
      color: Color(0xFFFEF3C7),
      iconData: Icons.electrical_services,
      title: 'Electrician',
      iconColor: Color(0xFFF59E0B),
      workers: CategoryWorkerLocalDataSource.electricians,
    ),
    CategoryEntity(
      color: Color(0xFFEDE7F6),
      iconData: Icons.plumbing,
      title: 'Pulumber',
      iconColor: Color(0xFF6D28D9),
      workers: CategoryWorkerLocalDataSource.plumbers,
    ),
    CategoryEntity(
      color: Color(0xFFE8F5E9),
      iconData: Icons.drive_eta,
      title: 'Driver',
      iconColor: Color(0xFF16A34A),
      workers: CategoryWorkerLocalDataSource.drivers,
    ),
    CategoryEntity(
      color: Color(0xFFE3F2FD),
      iconData: Icons.cleaning_services,
      iconColor: Color(0xFF2563EB),
      title: 'Cleaner',
      workers: CategoryWorkerLocalDataSource.cleaners,
    ),
    CategoryEntity(
      color: Color(0xFFFFF3E0),
      iconData: Icons.handyman,
      title: 'Carpenter',
      iconColor: Color(0xFFD97706),
      workers: CategoryWorkerLocalDataSource.carpenters,
    ),
    CategoryEntity(
      color: Color(0xFFE0F7FA),
      iconData: Icons.build,
      title: 'Mechanic',
      iconColor: Color(0xFF0891B2),
      workers: CategoryWorkerLocalDataSource.mechanics,
    ),
    CategoryEntity(
      color: Color(0xFFE8EAF6),
      iconData: Icons.grid_view,
      title: 'More',
      iconColor: Color(0xFF3949AB),
      workers: [], // empty for now
    ),
  ];
}
