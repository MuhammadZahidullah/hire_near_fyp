import 'package:hire_near_fyp/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:hire_near_fyp/features/booking/domain/entities/confirm_booking_entity.dart';
import 'package:hire_near_fyp/features/booking/presentation/screens/confirm_booking_screen.dart';
import 'package:hire_near_fyp/features/favorites/presentation/viewmodels/favorites_view_model.dart';
import 'package:hire_near_fyp/features/category/domain/entities/category_worker_entity.dart';
import 'package:provider/provider.dart';

class CategoryWorkerCard extends StatelessWidget {
  final CategoryWorkerEntity worker;
  final VoidCallback onTap;

  const CategoryWorkerCard({
    super.key,
    required this.worker,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final favProvider = context.watch<FavoritesViewModel>();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // HEADER
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: Colors.grey.shade200,
                child: const Icon(Icons.person, size: 32, color: Colors.grey),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            worker.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),

                        if (worker.isVerified)
                          const Padding(
                            padding: EdgeInsets.only(left: 4),
                            child: Icon(
                              Icons.verified,
                              color: Colors.blue,
                              size: 18,
                            ),
                          ),
                      ],
                    ),

                    const SizedBox(height: 4),

                    Text(
                      worker.role,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.accent,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

              InkWell(
                borderRadius: BorderRadius.circular(30),
                onTap: () {
                  favProvider.toggleFavorite(worker);
                },
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(
                    favProvider.isFavorite(worker.id)
                        ? Icons.favorite
                        : Icons.favorite_border,
                    color: favProvider.isFavorite(worker.id)
                        ? Colors.red
                        : Colors.grey,
                    size: 24,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),
          // INFO ROW
          Row(
            children: [
              const Icon(Icons.star, color: Colors.amber, size: 18),

              const SizedBox(width: 4),

              Text(
                worker.rating.toString(),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),

              const SizedBox(width: 16),

              Expanded(
                child: Text(
                  '${worker.reviews} Reviews',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
                ),
              ),

              const Icon(Icons.location_on, color: Colors.grey, size: 18),

              const SizedBox(width: 4),

              Text(
                worker.distance,
                style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
              ),
            ],
          ),

          const SizedBox(height: 18),
          Row(
            children: [
              // PRICE CARD
              Expanded(
                flex: 2,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 10,
                    horizontal: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primarySurfaceLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'PKR ${worker.price}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.accent,
                        ),
                      ),

                      const SizedBox(height: 4),

                      const Text(
                        'Service Fee',
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(width: 14),

              // VIEW PROFILE BUTTON
              Expanded(
                flex: 3,
                child: SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),

                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ConfirmBookingScreen(
                            booking: ConfirmBookingEntity(
                               workerId: worker.workerId,
                              workerName: worker.name,
                              workerRole: worker.role,
                              workerRating: worker.rating,
                              workerReviews: worker.reviews,
                              isVerified: worker.isVerified,
                              serviceCharge: worker.price,
                              bookingFee: 50,
                              location: 'Your Location',
                              date: '12 May 2024',
                              time: '2:00 PM',
                              service: worker.role,
                              imageUrl: worker.imageUrl,
                            ),
                          ),
                        ),
                      );
                    },

                    child: const Text(
                      'View Profile',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
