import 'package:flutter/material.dart';
import 'package:hire_near_fyp/core/theme/app_colors.dart';
import 'package:hire_near_fyp/core/theme/hn_text.dart';
import 'package:hire_near_fyp/core/widgets/hn_background.dart';
import 'package:hire_near_fyp/core/widgets/hn_widgets.dart';
import 'package:hire_near_fyp/features/home/presentation/viewmodels/worker_directory_view_model.dart';
import 'package:hire_near_fyp/features/home/presentation/widgets/worker_cards.dart';
import 'package:provider/provider.dart';

/// Searchable, sortable list of workers, optionally for one [skill].
class WorkerListScreen extends StatefulWidget {
  final String title;
  final String? skill;
  final bool autofocusSearch;
  final bool openSortOnStart;
  final WorkerSort initialSort;

  const WorkerListScreen({
    super.key,
    required this.title,
    this.skill,
    this.autofocusSearch = false,
    this.openSortOnStart = false,
    this.initialSort = WorkerSort.recommended,
  });

  @override
  State<WorkerListScreen> createState() => _WorkerListScreenState();
}

class _WorkerListScreenState extends State<WorkerListScreen> {
  final _search = TextEditingController();
  late WorkerSort _sort = widget.initialSort;

  @override
  void initState() {
    super.initState();
    if (widget.openSortOnStart) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _pickSort();
      });
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _pickSort() async {
    final picked = await showModalBottomSheet<WorkerSort>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(
                'Sort by',
                style: hnStyle(18, weight: FontWeight.w700, color: Colors.black),
              ),
            ),
            for (final s in WorkerSort.values)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                title: Text(s.label, style: hnStyle(15)),
                trailing: s == _sort
                    ? const Icon(Icons.check_circle, color: AppColors.authGreen)
                    : null,
                onTap: () => Navigator.pop(ctx, s),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (picked != null) setState(() => _sort = picked);
  }

  @override
  Widget build(BuildContext context) {
    final directory = context.watch<WorkerDirectoryViewModel>();
    final workers = directory.search(
      skill: widget.skill,
      query: _search.text,
      sort: _sort,
    );

    return Scaffold(
      body: HnBackground(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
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
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        widget.title,
                        style: hnStyle(
                          22,
                          weight: FontWeight.w700,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 52,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(26),
                          border: Border.all(color: AppColors.authFieldBorder),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.search, color: Colors.black87),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                controller: _search,
                                autofocus: widget.autofocusSearch,
                                onChanged: (_) => setState(() {}),
                                cursorColor: AppColors.authGreen,
                                style: hnStyle(15),
                                decoration: InputDecoration(
                                  border: InputBorder.none,
                                  isDense: true,
                                  hintText: 'Search name, service or area',
                                  hintStyle: hnStyle(14.5, color: Colors.black45),
                                ),
                              ),
                            ),
                            if (_search.text.isNotEmpty)
                              GestureDetector(
                                onTap: () => setState(_search.clear),
                                child: const Icon(Icons.close, size: 20),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Material(
                      color: AppColors.authGreenMint,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: _pickSort,
                        child: const SizedBox(
                          width: 52,
                          height: 52,
                          child: Icon(Icons.tune, color: AppColors.authGreenDark),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 48,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  children: [
                    for (final s in WorkerSort.values)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: HnChoiceChip(
                          label: s.label,
                          selected: s == _sort,
                          onTap: () => setState(() => _sort = s),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 6),
                child: Text(
                  '${workers.length} ${workers.length == 1 ? 'professional' : 'professionals'} found',
                  style: hnStyle(13, color: Colors.black54),
                ),
              ),
              Expanded(
                child: !directory.loaded
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.authGreen,
                        ),
                      )
                    : workers.isEmpty
                    ? const SingleChildScrollView(
                        child: HnEmptyState(
                          icon: Icons.search_off,
                          title: 'No professionals found',
                          message: 'Try another search or category.',
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        itemCount: workers.length,
                        itemBuilder: (_, i) =>
                            WorkerListTile(worker: workers[i]),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
