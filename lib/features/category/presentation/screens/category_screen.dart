import 'package:hire_near_fyp/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:hire_near_fyp/core/widgets/app_search_bar.dart';
import 'package:hire_near_fyp/features/category/presentation/viewmodels/category_view_model.dart';
import 'package:hire_near_fyp/features/category/presentation/widgets/category_top_bar.dart';
import 'package:hire_near_fyp/features/category/presentation/widgets/filter_chips_row.dart';
import 'package:hire_near_fyp/features/category/presentation/widgets/post_job_banner.dart';
import 'package:hire_near_fyp/features/search/presentation/viewmodels/search_view_model.dart';
import 'package:hire_near_fyp/features/category/domain/entities/category_worker_entity.dart';
import 'package:hire_near_fyp/features/home/presentation/widgets/bottom_nav_bar.dart';
import 'package:hire_near_fyp/features/category/presentation/widgets/category_worker_card.dart';
import 'package:provider/provider.dart';

class CategoryScreen extends StatefulWidget {
  final String categoryName;
  final String categorySubtitle;
  final IconData categoryIcon;
  final Color iconColor;
  final Color iconBgColor;
  final List<CategoryWorkerEntity> workers;
  const CategoryScreen({
    super.key,
    required this.categoryName,
    required this.categorySubtitle,
    required this.categoryIcon,
    required this.iconColor,
    required this.iconBgColor,
    required this.workers,
  });

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  int _selectedIndex = 0;
  @override
  void dispose() {
    context.read<SearchViewModel>().clearSearch();
    context.read<CategoryViewModel>().resetFilter();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final searchProvider = context.watch<SearchViewModel>();
    final filteredWorkers = searchProvider.getFilteredCategoryWorkers(
      widget.workers,
    );
    // Category Provider
    final categoryProvider = context.watch<CategoryViewModel>();
    final sortedWorkers = categoryProvider.getSortedWorkers(
      filteredWorkers,
    ); // ← sorts already filtered
    return Scaffold(
      bottomNavigationBar: BottomNavBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
      ),
      backgroundColor: AppColors.scaffold,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              CategoryTopBar(
                title: widget.categoryName,
                subtitle: widget.categorySubtitle,
                icon: widget.categoryIcon,
                iconColor: widget.iconColor,
                iconBgColor: widget.iconBgColor,
                notificationCount: 3,
                onBackTap: () => Navigator.pop(context),
              ),
              AppSearchBar(
                hintText: 'Search ${widget.categoryName}...',
                onChanged: (query) {
                  context.read<SearchViewModel>().updateQuery(query);
                },
              ),
              FilterChipsRow(
                onFilterSelected: (filter) {
                  //handle filters here

                  context.read<CategoryViewModel>().setFilter(filter);
                },
              ),

              // ✅ New
              sortedWorkers.isEmpty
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
                          ],
                        ),
                      ),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      itemCount: sortedWorkers.length,
                      itemBuilder: (context, index) {
                        return CategoryWorkerCard(
                          worker: sortedWorkers[index],
                          onTap: () {},
                        );
                      },
                    ),

              PostJobBanner(
                title: 'Can\'t find the right ${widget.categoryName}?',
                subtitle: 'Post a job and let workers come to you.',
                onTap: () {},
              ),
            ],
          ),
        ),
      ),
    );
  }
}
