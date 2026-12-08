import 'package:flutter/material.dart';
import 'package:hire_near_fyp/core/theme/app_colors.dart';

/// A service customers can browse, linked to the worker profession
/// ([skill]) that offers it.
class ServiceCategory {
  final String name;
  final String skill;
  final String tagline;
  final IconData icon;
  final Color background;
  final List<String> services;

  const ServiceCategory({
    required this.name,
    required this.skill,
    required this.tagline,
    required this.icon,
    required this.background,
    required this.services,
  });
}

class ServiceCategories {
  ServiceCategories._();

  static const List<ServiceCategory> all = [
    ServiceCategory(
      name: 'Plumbing',
      skill: 'Plumber',
      tagline: 'Tap, pipe, sink & more',
      icon: Icons.plumbing,
      background: AppColors.catMint,
      services: [
        'Plumbing',
        'Pipe Fitting',
        'Leak Repair',
        'Installation',
        'Bathroom Fitting',
        'Sink Repair',
      ],
    ),
    ServiceCategory(
      name: 'Electrical',
      skill: 'Electrician',
      tagline: 'Wiring, switches & fans',
      icon: Icons.bolt,
      background: AppColors.catBlue,
      services: [
        'Wiring',
        'Switch & Socket',
        'Fan Installation',
        'Light Fitting',
        'UPS Installation',
      ],
    ),
    ServiceCategory(
      name: 'Painting',
      skill: 'Painter',
      tagline: 'Walls, doors & polish',
      icon: Icons.format_paint,
      background: AppColors.catPeach,
      services: ['Wall Painting', 'Wood Polish', 'Waterproofing', 'Touch Up'],
    ),
    ServiceCategory(
      name: 'Cleaning',
      skill: 'Cleaner',
      tagline: 'Home & office cleaning',
      icon: Icons.cleaning_services,
      background: AppColors.catLavender,
      services: ['Home Cleaning', 'Kitchen Cleaning', 'Sofa Cleaning', 'Deep Cleaning'],
    ),
    ServiceCategory(
      name: 'AC Repair',
      skill: 'AC Technician',
      tagline: 'Service, gas & install',
      icon: Icons.ac_unit,
      background: AppColors.catMint,
      services: ['AC Service', 'Gas Refill', 'AC Installation', 'AC Repair'],
    ),
    ServiceCategory(
      name: 'Carpentry',
      skill: 'Carpenter',
      tagline: 'Furniture & doors',
      icon: Icons.handyman,
      background: AppColors.catPeach,
      services: ['Furniture Repair', 'Door Fitting', 'Cabinet Making', 'Lock Fitting'],
    ),
    ServiceCategory(
      name: 'Masonry',
      skill: 'Mason',
      tagline: 'Brick, tile & plaster',
      icon: Icons.foundation,
      background: AppColors.catGrey,
      services: ['Tile Fixing', 'Plaster', 'Brick Work', 'Floor Repair'],
    ),
    ServiceCategory(
      name: 'Mechanic',
      skill: 'Mechanic',
      tagline: 'Car & bike repair',
      icon: Icons.car_repair,
      background: AppColors.catBlue,
      services: ['Car Repair', 'Bike Repair', 'Oil Change', 'Battery Service'],
    ),
    ServiceCategory(
      name: 'Driver',
      skill: 'Driver',
      tagline: 'Daily or trip driver',
      icon: Icons.drive_eta,
      background: AppColors.catLavender,
      services: ['Daily Driver', 'Trip Driver', 'Pick & Drop'],
    ),
  ];

  /// The six tiles on Home (the last is "More").
  static List<ServiceCategory> get home => all.take(5).toList();

  static ServiceCategory? forSkill(String? skill) {
    for (final c in all) {
      if (c.skill == skill) return c;
    }
    return null;
  }

  /// Sub-services a worker with [skill] can offer.
  static List<String> servicesFor(String? skill) =>
      forSkill(skill)?.services ?? const ['General Work'];

  static IconData iconFor(String? skill) =>
      forSkill(skill)?.icon ?? Icons.home_repair_service;
}
