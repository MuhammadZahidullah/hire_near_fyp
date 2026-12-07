import 'package:flutter/material.dart';
import 'package:hire_near_fyp/core/widgets/app_search_bar.dart';
import 'package:hire_near_fyp/features/category/data/datasources/category_local_data_source.dart';
import 'package:hire_near_fyp/features/become_worker/presentation/screens/become_worker_screen.dart';
import 'package:hire_near_fyp/features/category/presentation/screens/category_screen.dart';
import 'package:hire_near_fyp/features/search/presentation/viewmodels/search_view_model.dart';
import 'package:hire_near_fyp/features/home/data/datasources/popular_worker_local_data_source.dart';
import 'package:hire_near_fyp/features/home/presentation/widgets/popular_workers_section.dart';
import 'package:hire_near_fyp/features/home/presentation/widgets/home_top_bar.dart';
import 'package:hire_near_fyp/features/home/presentation/widgets/become_worker_banner.dart';
import 'package:hire_near_fyp/features/home/presentation/widgets/category_card.dart';
import 'package:hire_near_fyp/features/profile/presentation/viewmodels/profile_view_model.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    // Search Provider
    final profileProvider = context.watch<ProfileViewModel>();
    final searchProvider = context.watch<SearchViewModel>();
    final filteredWorkers = searchProvider.getFilteredWorkers(
      PopularWorkerLocalDataSource.workerList,
    );

    return Scaffold(
      body: SingleChildScrollView(
        padding: EdgeInsets.only(bottom: 16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // 1 - Top Bar
            HomeTopBar(
              location: profileProvider.userLocation,
              // notificationCount: 3,
              userName: profileProvider.userName,
            ),

            // 2 - Search Bar
            AppSearchBar(
              hintText: 'Search a worker here',
              onChanged: (query) {
                context.read<SearchViewModel>().updateQuery(query);
              },
            ),

            SizedBox(height: 20),

            // 3 - Categories Grid
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0),
              child: GridView.builder(
                shrinkWrap: true,
                scrollDirection: Axis.vertical,
                itemCount: CategoryLocalDataSource.categories.length,
                physics: NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 0.9,
                ),
                itemBuilder: (context, index) {
                  return CategoryCard(
                    category: CategoryLocalDataSource.categories[index],
                    ontap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CategoryScreen(
                            categoryName: CategoryLocalDataSource.categories[index].title,
                            categorySubtitle:
                                'Find trusted ${CategoryLocalDataSource.categories[index].title} near you',
                            categoryIcon:
                                CategoryLocalDataSource.categories[index].iconData,
                            iconColor: CategoryLocalDataSource.categories[index].iconColor,
                            iconBgColor: CategoryLocalDataSource.categories[index].color,
                            workers: CategoryLocalDataSource.categories[index].workers,
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),

            SizedBox(height: 8),

            // 4 - Popular Workers or Empty State
            filteredWorkers.isEmpty
                ? Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(
                            Icons.search_off,
                            size: 60,
                            color: Colors.grey.shade300,
                          ),
                          SizedBox(height: 12),
                          Text(
                            'No workers found',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Try searching with different keywords',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade400,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : PopularWorkersSection(workers: filteredWorkers),

            // 5 - Become Worker Banner
            BecomeWorkerBanner(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => BecomeWorkerScreen()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
