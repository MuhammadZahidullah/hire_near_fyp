import 'package:flutter/material.dart';
import 'package:hire_near_fyp/core/widgets/hn_background.dart';
import 'package:hire_near_fyp/core/widgets/hn_widgets.dart';
import 'package:hire_near_fyp/features/home/presentation/viewmodels/worker_directory_view_model.dart';
import 'package:hire_near_fyp/features/home/presentation/widgets/worker_cards.dart';
import 'package:hire_near_fyp/features/profile/presentation/viewmodels/profile_view_model.dart';
import 'package:provider/provider.dart';

/// Workers the customer saved with the heart button.
class SavedWorkersScreen extends StatelessWidget {
  const SavedWorkersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ids = context.watch<ProfileViewModel>().favoriteIds;
    final directory = context.watch<WorkerDirectoryViewModel>();
    final workers = [
      for (final id in ids)
        if (directory.byId(id) != null) directory.byId(id)!,
    ];
    return Scaffold(
      body: HnBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              Row(
                children: [
                  HnCircleButton(
                    icon: Icons.arrow_back_ios_new,
                    size: 44,
                    onTap: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const HnPageTitle(
                title: 'Saved Workers',
                subtitle: 'Your favourite professionals',
              ),
              const SizedBox(height: 16),
              if (workers.isEmpty)
                const HnEmptyState(
                  icon: Icons.favorite_border,
                  title: 'No saved workers',
                  message: 'Tap the heart on a worker to save them here.',
                )
              else
                for (final w in workers) WorkerListTile(worker: w),
            ],
          ),
        ),
      ),
    );
  }
}
