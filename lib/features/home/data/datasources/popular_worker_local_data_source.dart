import 'package:hire_near_fyp/features/home/domain/entities/popular_worker_entity.dart';

class PopularWorkerLocalDataSource {
  static List<PopularWorkerEntity> workerList = [
    PopularWorkerEntity(
      distance: '5kM',
      id: 1,
      name: 'Naveed',
      ratting: 4.5,
      role: 'Carpenter',
    ),
    PopularWorkerEntity(
      distance: '3KM',
      id: 2,
      name: 'Sajid',
      ratting: 4.8,
      role: 'IT Technician',
    ),
    PopularWorkerEntity(
      distance: '6KM',
      id: 3,
      name: 'Shaikh Zia',
      ratting: 4.9,
      role: 'Electrician',
    ),
  ];
}
