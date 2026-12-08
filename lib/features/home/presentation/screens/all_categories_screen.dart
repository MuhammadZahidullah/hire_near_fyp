import 'package:flutter/material.dart';
import 'package:hire_near_fyp/core/constants/service_categories.dart';
import 'package:hire_near_fyp/core/theme/hn_text.dart';
import 'package:hire_near_fyp/core/widgets/hn_background.dart';
import 'package:hire_near_fyp/core/widgets/hn_widgets.dart';
import 'package:hire_near_fyp/features/home/presentation/screens/worker_list_screen.dart';
import 'package:hire_near_fyp/features/home/presentation/viewmodels/worker_directory_view_model.dart';
import 'package:provider/provider.dart';

/// Every service category in a grid.
class AllCategoriesScreen extends StatelessWidget {
  const AllCategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final directory = context.watch<WorkerDirectoryViewModel>();
    return Scaffold(
      body: HnBackground(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Row(
                  children: [
                    HnCircleButton(
                      icon: Icons.arrow_back_ios_new,
                      size: 44,
                      onTap: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 12, 20, 12),
                child: HnPageTitle(
                  title: 'All Services',
                  subtitle: 'Choose what you need help with',
                ),
              ),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 0.9,
                      ),
                  itemCount: ServiceCategories.all.length,
                  itemBuilder: (_, i) {
                    final c = ServiceCategories.all[i];
                    final count = directory.search(skill: c.skill).length;
                    return Material(
                      color: c.background,
                      borderRadius: BorderRadius.circular(20),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => WorkerListScreen(
                              title: c.name,
                              skill: c.skill,
                            ),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(c.icon, size: 36, color: Colors.black87),
                              const SizedBox(height: 8),
                              Text(
                                c.name,
                                textAlign: TextAlign.center,
                                style: hnStyle(14, weight: FontWeight.w600),
                              ),
                              Text(
                                '$count ${count == 1 ? 'worker' : 'workers'}',
                                style: hnStyle(11.5, color: Colors.black54),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
