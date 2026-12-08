import 'package:flutter/material.dart';
import 'package:hire_near_fyp/core/constants/service_categories.dart';
import 'package:hire_near_fyp/core/theme/app_colors.dart';
import 'package:hire_near_fyp/core/theme/hn_text.dart';
import 'package:hire_near_fyp/core/utils/formatters.dart';
import 'package:hire_near_fyp/core/widgets/hn_avatar.dart';
import 'package:hire_near_fyp/core/widgets/hn_background.dart';
import 'package:hire_near_fyp/core/widgets/hn_widgets.dart';
import 'package:hire_near_fyp/features/auth/domain/entities/user_entity.dart';
import 'package:hire_near_fyp/features/booking/domain/entities/booking_entity.dart';
import 'package:hire_near_fyp/features/booking/domain/usecases/booking_usecases.dart';
import 'package:hire_near_fyp/features/booking/presentation/screens/booking_request_sent_screen.dart';
import 'package:hire_near_fyp/features/booking/presentation/viewmodels/booking_view_model.dart';
import 'package:hire_near_fyp/features/home/presentation/widgets/worker_cards.dart';
import 'package:hire_near_fyp/features/profile/presentation/viewmodels/profile_view_model.dart';
import 'package:provider/provider.dart';

/// "Booking Details": pick service, day, time and place, then send.
class BookingDetailsScreen extends StatefulWidget {
  final UserEntity worker;
  const BookingDetailsScreen({super.key, required this.worker});

  @override
  State<BookingDetailsScreen> createState() => _BookingDetailsScreenState();
}

class _BookingDetailsScreenState extends State<BookingDetailsScreen> {
  static const _slots = [
    '09:00 AM', '10:00 AM', '11:00 AM', '12:00 PM', '01:00 PM',
    '02:00 PM', '03:00 PM', '04:00 PM', '05:00 PM', '06:00 PM',
  ];

  late final List<String> _services = widget.worker.services.isNotEmpty
      ? widget.worker.services
      : ServiceCategories.servicesFor(widget.worker.skill);
  late String _service = _services.first;
  late DateTime _date = _firstDay();
  String _slot = _slots.first;
  final _location = TextEditingController();
  final _description = TextEditingController();
  String? _error;

  DateTime _firstDay() {
    final now = DateTime.now();
    // After 5 PM, start from tomorrow.
    final start = now.hour >= 17 ? now.add(const Duration(days: 1)) : now;
    return DateTime(start.year, start.month, start.day);
  }

  @override
  void initState() {
    super.initState();
    final me = context.read<ProfileViewModel>().user;
    if (me != null) _location.text = me.displayLocation;
    _ensureSlot();
  }

  /// Moves the chosen time to the first slot that has not passed.
  void _ensureSlot() {
    if (!_slotPassed(_slot)) return;
    for (final s in _slots) {
      if (!_slotPassed(s)) {
        _slot = s;
        return;
      }
    }
  }

  void _setDate(DateTime d) {
    setState(() {
      _date = d;
      _ensureSlot();
    });
  }

  @override
  void dispose() {
    _location.dispose();
    _description.dispose();
    super.dispose();
  }

  List<DateTime> get _days =>
      [for (var i = 0; i < 7; i++) _firstDay().add(Duration(days: i))];

  bool _slotPassed(String slot) {
    final now = DateTime.now();
    if (!Fmt.isSameDay(_date, now)) return false;
    final probe = BookingEntity(
      code: '',
      customerId: '',
      customerName: '',
      workerId: '',
      workerName: '',
      workerSkill: '',
      service: '',
      date: _date,
      timeSlot: slot,
      location: '',
      price: 0,
    );
    return probe.startsAt.isBefore(now.add(const Duration(minutes: 30)));
  }

  Future<void> _pickService() async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(
                'Select Service',
                style: hnStyle(18, weight: FontWeight.w700, color: Colors.black),
              ),
            ),
            for (final s in _services)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                leading: Icon(
                  ServiceCategories.iconFor(widget.worker.skill),
                  color: AppColors.authGreen,
                ),
                title: Text(s, style: hnStyle(15)),
                trailing: s == _service
                    ? const Icon(Icons.check_circle, color: AppColors.authGreen)
                    : null,
                onTap: () => Navigator.pop(ctx, s),
              ),
          ],
        ),
      ),
    );
    if (picked != null) setState(() => _service = picked);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: _firstDay(),
      lastDate: _firstDay().add(const Duration(days: 60)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: AppColors.authGreen),
        ),
        child: child!,
      ),
    );
    if (picked != null) _setDate(picked);
  }

  Future<void> _send() async {
    final me = context.read<ProfileViewModel>().user;
    if (me == null) {
      setState(() => _error = 'Your profile is still loading. Try again.');
      return;
    }
    if (_location.text.trim().isEmpty) {
      setState(() => _error = 'Please enter your location');
      return;
    }
    if (_slotPassed(_slot)) {
      setState(() => _error = 'That time has passed. Pick a later time.');
      return;
    }
    setState(() => _error = null);

    final w = widget.worker;
    final booking = BookingEntity(
      code: newBookingCode(DateTime.now()),
      customerId: me.id,
      customerName: me.name,
      customerPhone: me.phone,
      customerAvatar: me.avatarUrl,
      workerId: w.id,
      workerName: w.name,
      workerSkill: w.skill ?? 'Professional',
      workerPhone: w.phone,
      workerAvatar: w.avatarUrl,
      workerRating: w.rating,
      workerReviewCount: w.reviewCount,
      service: _service,
      date: _date,
      timeSlot: _slot,
      location: _location.text.trim(),
      description: _description.text.trim(),
      price: w.priceOrZero,
    );

    final vm = context.read<BookingViewModel>();
    final saved = await vm.create(booking);
    if (!mounted) return;
    if (saved == null) {
      setState(() => _error = vm.error);
      return;
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => BookingRequestSentScreen(booking: saved, worker: w),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.worker;
    final saving = context.watch<BookingViewModel>().isSaving;

    return Scaffold(
      body: HnBackground(
        child: SafeArea(
          child: Column(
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
                    Expanded(
                      child: Text(
                        'Booking Details',
                        textAlign: TextAlign.center,
                        style: hnStyle(
                          21,
                          weight: FontWeight.w700,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    FavoriteButton(workerId: w.id, size: 44),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                  children: [
                    Row(
                      children: [
                        HnAvatar(
                          name: w.name,
                          imageUrl: w.avatarUrl,
                          size: 92,
                          showBorder: true,
                          showVerified: w.isVerified,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      w.name,
                                      overflow: TextOverflow.ellipsis,
                                      style: hnStyle(
                                        20,
                                        weight: FontWeight.w700,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ),
                                  if (w.isVerified) ...[
                                    const SizedBox(width: 4),
                                    const HnVerifiedIcon(),
                                  ],
                                ],
                              ),
                              Text(
                                w.professionTitle,
                                style: hnStyle(14, color: Colors.black87),
                              ),
                              HnRating(rating: w.rating, count: w.reviewCount),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.authGreenMint,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.authGreenBorder),
                          ),
                          child: Column(
                            children: [
                              Text(
                                'PKR',
                                style: hnStyle(
                                  13,
                                  weight: FontWeight.w600,
                                  color: AppColors.authGreenDark,
                                ),
                              ),
                              Text(
                                '${Fmt.number(w.priceOrZero)}${w.priceUnit}',
                                style: hnStyle(
                                  16,
                                  weight: FontWeight.w700,
                                  color: AppColors.authGreenDark,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    _Label(
                      title: 'Select Service',
                      action: 'Change',
                      onAction: _pickService,
                    ),
                    HnMintCard(
                      onTap: _pickService,
                      child: Row(
                        children: [
                          Icon(
                            ServiceCategories.iconFor(w.skill),
                            size: 34,
                            color: AppColors.authGreenDark,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _service,
                                  style: hnStyle(
                                    16,
                                    weight: FontWeight.w600,
                                    color: Colors.black,
                                  ),
                                ),
                                Text(
                                  ServiceCategories.forSkill(w.skill)?.tagline ??
                                      'Professional service',
                                  style: hnStyle(13, color: Colors.black54),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    _Label(
                      icon: Icons.calendar_today_outlined,
                      title: 'Choose Date',
                      action: 'View Calendar',
                      onAction: _pickDate,
                    ),
                    SizedBox(
                      height: 74,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.only(top: 6),
                        children: [
                          if (!_days.any((d) => Fmt.isSameDay(d, _date)))
                            _DayChip(
                              date: _date,
                              selected: true,
                              onTap: _pickDate,
                            ),
                          for (final d in _days)
                            _DayChip(
                              date: d,
                              selected: Fmt.isSameDay(d, _date),
                              onTap: () => _setDate(d),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    const _Label(icon: Icons.access_time, title: 'Select Time'),
                    SizedBox(
                      height: 52,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.only(top: 6),
                        children: [
                          for (final s in _slots)
                            if (!_slotPassed(s))
                              Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: HnChoiceChip(
                                  label: s,
                                  selected: s == _slot,
                                  showCheck: true,
                                  onTap: () => setState(() => _slot = s),
                                ),
                              ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    const _Label(
                      icon: Icons.location_on_outlined,
                      title: 'Location',
                    ),
                    _Field(
                      controller: _location,
                      hint: 'House, street, area, city',
                      trailing: const Icon(Icons.map_outlined),
                    ),
                    const SizedBox(height: 14),
                    const _Label(
                      icon: Icons.description_outlined,
                      title: 'Describe Your Job',
                      note: ' (Optional)',
                    ),
                    _Field(
                      controller: _description,
                      hint: 'Add more details about the work...',
                      maxLines: 3,
                      maxLength: 500,
                    ),
                    const SizedBox(height: 14),
                    HnCard(
                      child: Row(
                        children: [
                          const Icon(
                            Icons.account_balance_wallet,
                            color: AppColors.authGreen,
                            size: 34,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Estimated Cost',
                                  style: hnStyle(12.5, color: Colors.black54),
                                ),
                                Text(
                                  Fmt.pkr(w.priceOrZero),
                                  style: hnStyle(
                                    20,
                                    weight: FontWeight.w800,
                                    color: AppColors.authGreenDark,
                                  ),
                                ),
                                Text(
                                  w.priceType == 'fixed' ? '(fixed)' : '(1 hour)',
                                  style: hnStyle(12, color: Colors.black54),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 60,
                            color: AppColors.authFieldBorder,
                          ),
                          const SizedBox(width: 10),
                          const Icon(
                            Icons.verified_user,
                            color: AppColors.authGreen,
                            size: 32,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Secure & Trusted',
                                  style: hnStyle(
                                    13.5,
                                    weight: FontWeight.w600,
                                    color: Colors.black,
                                  ),
                                ),
                                Text(
                                  'Pay after the job is done',
                                  style: hnStyle(11.5, color: Colors.black54),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_error != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(
                          _error!,
                          textAlign: TextAlign.center,
                          style: hnStyle(
                            13,
                            weight: FontWeight.w500,
                            color: AppColors.statusRedFg,
                          ),
                        ),
                      ),
                    const SizedBox(height: 16),
                    HnPrimaryButton(
                      label: 'Send Booking Request',
                      icon: Icons.send_rounded,
                      trailingArrow: true,
                      isLoading: saving,
                      onTap: _send,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final IconData? icon;
  final String title;
  final String? note;
  final String? action;
  final VoidCallback? onAction;

  const _Label({
    this.icon,
    required this.title,
    this.note,
    this.action,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 22, color: Colors.black87),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: RichText(
              text: TextSpan(
                text: title,
                style: hnStyle(16, weight: FontWeight.w600, color: Colors.black),
                children: [
                  if (note != null)
                    TextSpan(
                      text: note,
                      style: hnStyle(14, color: Colors.black54),
                    ),
                ],
              ),
            ),
          ),
          if (action != null)
            GestureDetector(
              onTap: onAction,
              child: Text(
                action!,
                style: hnStyle(
                  14,
                  weight: FontWeight.w600,
                  color: AppColors.authGreen,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _DayChip extends StatelessWidget {
  final DateTime date;
  final bool selected;
  final VoidCallback onTap;
  const _DayChip({
    required this.date,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fg = selected ? Colors.white : Colors.black87;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onTap,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 76,
              height: 62,
              decoration: BoxDecoration(
                gradient: selected
                    ? const LinearGradient(
                        colors: [AppColors.authGreen, AppColors.authGreenDark],
                      )
                    : null,
                color: selected ? null : Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: selected
                      ? AppColors.authGreen
                      : AppColors.authFieldBorder,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    Fmt.weekday(date),
                    style: hnStyle(14, weight: FontWeight.w500, color: fg),
                  ),
                  Text(
                    Fmt.dayMonth(date),
                    style: hnStyle(13, color: fg),
                  ),
                ],
              ),
            ),
            if (selected)
              Positioned(
                right: -4,
                top: -6,
                child: Container(
                  padding: const EdgeInsets.all(1.5),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const CircleAvatar(
                    radius: 9,
                    backgroundColor: AppColors.authGreen,
                    child: Icon(Icons.check, size: 12, color: Colors.white),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final int maxLines;
  final int? maxLength;
  final Widget? trailing;

  const _Field({
    required this.controller,
    required this.hint,
    this.maxLines = 1,
    this.maxLength,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: const BorderSide(color: AppColors.authFieldBorder),
    );
    return TextField(
      controller: controller,
      maxLines: maxLines,
      maxLength: maxLength,
      cursorColor: AppColors.authGreen,
      style: hnStyle(15),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: hnStyle(14.5, color: Colors.black45),
        filled: true,
        fillColor: AppColors.authSurface,
        suffixIcon: trailing,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: const BorderSide(color: AppColors.authGreen),
        ),
      ),
    );
  }
}
