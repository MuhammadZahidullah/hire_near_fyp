import 'package:hire_near_fyp/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:hire_near_fyp/core/widgets/app_snack_bar.dart';
import 'package:hire_near_fyp/features/booking/domain/entities/booking_entity.dart';
import 'package:hire_near_fyp/features/booking/presentation/viewmodels/booking_view_model.dart';
import 'package:hire_near_fyp/features/booking/presentation/widgets/book_now_banner.dart';
import 'package:hire_near_fyp/features/booking/presentation/widgets/booking_card.dart';
import 'package:hire_near_fyp/features/booking/presentation/widgets/booking_section_title.dart';
import 'package:hire_near_fyp/features/booking/presentation/widgets/booking_tab_bar.dart';
import 'package:hire_near_fyp/features/notifications/presentation/viewmodels/notification_view_model.dart';
import 'package:hire_near_fyp/features/review/presentation/widgets/add_review_sheet.dart';
import 'package:provider/provider.dart';

class BookingsScreen extends StatefulWidget {
  const BookingsScreen({super.key});

  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> {
  int _selectedTab = 0;

   @override
  void initState() {
    super.initState();

    Future.microtask(() {
      context.read<BookingViewModel>().loadBookings();
    });
  }




 
  // get list based on selected tab
  List<BookingEntity> _getCurrentList(BookingViewModel provider) {
    switch (_selectedTab) {
      case 0:
        return provider.pendingBookings;
      case 1:
        return provider.completeBookings;
      case 2:
        return provider.cancelBooking;
      default:
        return provider.pendingBookings;
    }
  }

  // get section title based on tab
  String get _sectionTitle {
    switch (_selectedTab) {
      case 0:
        return 'PENDING';
      case 1:
        return 'COMPLETED';
      case 2:
        return 'CANCELLED';
      default:
        return 'PENDING';
    }
  }

  // get section color based on tab
  Color get _sectionColor {
    switch (_selectedTab) {
      case 0:
        return Colors.orange;
      case 1:
        return Colors.green;
      case 2:
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bookingProvider = context.watch<BookingViewModel>();
    final currentList = _getCurrentList(bookingProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'My Bookings',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        'All your bookings in one place',
                        style: TextStyle(fontSize: 13, color: Colors.grey),
                      ),
                    ],
                  ),
                  // Notification Bell
                  Stack(
                    children: [
                      Icon(
                        Icons.notifications_outlined,
                        size: 28,
                        color: Colors.black,
                      ),
                      Positioned(
                        right: 0,
                        top: 0,
                        child: Container(
                          padding: EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '3',
                            style: TextStyle(color: Colors.white, fontSize: 10),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Tab Bar
            BookingTabBar(
              selectedIndex: _selectedTab,
              onTabSelected: (index) {
                setState(() {
                  _selectedTab = index;
                });
              },
              pendingCount: bookingProvider.pendingBookings.length,
              completedCount: bookingProvider.completeBookings.length,
              cancelledCount: bookingProvider.cancelBooking.length,
            ),

            // Content
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Section Title
                    BookingSectionTitle(
                      title: _sectionTitle,
                      count: currentList.length,
                      color: _sectionColor,
                    ),

                    // Booking Cards
                    ListView.builder(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      itemCount: currentList.length,
                      itemBuilder: (context, index) {
                        return BookingCard(
                          booking: currentList[index],
                          onTap: () {
                            // Pending
                            if (currentList[index].status == 'pending') {
                              showDialog(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: Text('Cancel Booking'),
                                  content: Text(
                                    'Are you sure you want to cancel booking with ${currentList[index].workerName}?',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context),
                                      child: Text('No'),
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        Navigator.pop(context);
                                        context
                                            .read<BookingViewModel>()
                                            .cancelBookings(
                                              currentList[index].id,
                                            );
                                        context
                                            .read<NotificationViewModel>()
                                            .addNotification(
                                              'Booking Cancelled',
                                              'Your booking with ${currentList[index].workerName} has been cancelled',
                                              'cancel',
                                            );
                                        AppSnackBar.showWarning(
                                          context,
                                          'Booking Cancelled',
                                        );
                                      },
                                      child: Text(
                                        'Yes, Cancel',
                                        style: TextStyle(color: Colors.red),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }
                            // Completed ← inside onTap
                            else if (currentList[index].status == 'completed') {
                              showModalBottomSheet(
                                context: context,
                                isScrollControlled: true,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(20),
                                  ),
                                ),
                                builder: (context) => AddReviewSheet(
                                  workerId: currentList[index].id,
                                  workerName: currentList[index].workerName,
                                  userName: 'Muhammad Zahidullah',
                                ),
                              );
                            }
                            // Cancelled ← inside onTap
                            else {
                              AppSnackBar.showWarning(
                                context,
                                'This booking was cancelled',
                              );
                            }
                          }, // ← onTap closes here
                        ); // ← BookingCard closes here
                      },
                    ),

                    // Book Now Banner
                    BookNowBanner(onTap: () {}),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
