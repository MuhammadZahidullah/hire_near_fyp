# Deletes the old dummy-data files that the new Firestore screens replaced.
# Run once from the project folder:  powershell -ExecutionPolicy Bypass -File cleanup_old_files.ps1
# Everything is still in git if you ever need it back.

$files = @(
  "lib/features/become_worker/presentation/screens/become_worker_screen.dart",
  "lib/features/become_worker/presentation/widgets/custom_text_field.dart",
  "lib/features/become_worker/presentation/widgets/image_upload_box.dart",
  "lib/features/become_worker/presentation/widgets/intro_card.dart",
  "lib/features/become_worker/presentation/widgets/section_title.dart",
  "lib/features/become_worker/presentation/widgets/service_dropdown.dart",
  "lib/features/become_worker/presentation/widgets/submit_button.dart",
  "lib/features/booking/domain/entities/confirm_booking_entity.dart",
  "lib/features/booking/domain/usecases/add_booking.dart",
  "lib/features/booking/domain/usecases/get_all_bookings.dart",
  "lib/features/booking/domain/usecases/get_my_bookings.dart",
  "lib/features/booking/domain/usecases/update_booking_status.dart",
  "lib/features/booking/presentation/screens/confirm_booking_screen.dart",
  "lib/features/booking/presentation/widgets/book_now_banner.dart",
  "lib/features/booking/presentation/widgets/booking_card.dart",
  "lib/features/booking/presentation/widgets/booking_section_title.dart",
  "lib/features/booking/presentation/widgets/booking_tab_bar.dart",
  "lib/features/booking/presentation/widgets/confirm/booking_details_section.dart",
  "lib/features/booking/presentation/widgets/confirm/price_details_section.dart",
  "lib/features/booking/presentation/widgets/confirm/worker_summary_card.dart",
  "lib/features/category/data/datasources/category_local_data_source.dart",
  "lib/features/category/data/datasources/category_worker_local_data_source.dart",
  "lib/features/category/domain/entities/category_entity.dart",
  "lib/features/category/domain/entities/category_worker_entity.dart",
  "lib/features/category/presentation/screens/category_screen.dart",
  "lib/features/category/presentation/viewmodels/category_view_model.dart",
  "lib/features/category/presentation/widgets/category_top_bar.dart",
  "lib/features/category/presentation/widgets/category_worker_card.dart",
  "lib/features/category/presentation/widgets/filter_chips_row.dart",
  "lib/features/category/presentation/widgets/post_job_banner.dart",
  "lib/features/favorites/presentation/viewmodels/favorites_view_model.dart",
  "lib/features/home/data/datasources/popular_worker_local_data_source.dart",
  "lib/features/home/domain/entities/popular_worker_entity.dart",
  "lib/features/home/presentation/widgets/become_worker_banner.dart",
  "lib/features/home/presentation/widgets/bottom_nav_bar.dart",
  "lib/features/home/presentation/widgets/category_card.dart",
  "lib/features/home/presentation/widgets/home_top_bar.dart",
  "lib/features/home/presentation/widgets/popular_workers_section.dart",
  "lib/features/home/presentation/widgets/worker_card.dart",
  "lib/features/profile/presentation/widgets/menu_item_tile.dart",
  "lib/features/profile/presentation/widgets/menu_section.dart",
  "lib/features/profile/presentation/widgets/profile_hero_card.dart",
  "lib/features/profile/presentation/widgets/stat_badge.dart",
  "lib/features/profile/presentation/widgets/worker_banner.dart",
  "lib/features/review/presentation/widgets/add_review_sheet.dart",
  "lib/features/review/presentation/widgets/review_card.dart",
  "lib/features/search/presentation/viewmodels/search_view_model.dart",
  "lib/features/worker/presentation/widgets/booking_request_card.dart",
  "lib/features/worker/presentation/widgets/dashboard_header.dart",
  "lib/features/worker/presentation/widgets/dashboard_section_title.dart",
  "lib/features/worker/presentation/widgets/empty_booking_widget.dart",
  "lib/features/worker/presentation/widgets/stats_card.dart",
  "test/features/category/category_view_model_test.dart",
  "lib/features/booking/presentation/widgets/confirm/booking_detail_row.dart",
  "lib/features/booking/presentation/widgets/confirm/price_row.dart",
  "lib/features/booking/presentation/widgets/confirm/security_banner.dart"
)

foreach ($f in $files) {
  if (Test-Path $f) { Remove-Item $f; Write-Host "Deleted $f" }
}

# Remove folders left empty
foreach ($d in @("lib/features/category", "lib/features/favorites", "lib/features/search", "lib/features/booking/presentation/widgets/confirm", "lib/features/become_worker/presentation/widgets", "lib/features/home/data", "lib/features/home/domain", "test/features/category")) {
  if ((Test-Path $d) -and -not (Get-ChildItem $d -Recurse -File)) { Remove-Item $d -Recurse; Write-Host "Removed folder $d" }
}
Write-Host "Done. Now run: flutter pub get"
