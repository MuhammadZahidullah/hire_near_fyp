import 'package:flutter/material.dart';
import 'package:hire_near_fyp/app/session.dart';
import 'package:hire_near_fyp/core/constants/service_categories.dart';
import 'package:hire_near_fyp/core/constants/worker_options.dart';
import 'package:hire_near_fyp/core/theme/app_colors.dart';
import 'package:hire_near_fyp/core/theme/hn_text.dart';
import 'package:hire_near_fyp/core/widgets/hn_avatar.dart';
import 'package:hire_near_fyp/core/widgets/hn_background.dart';
import 'package:hire_near_fyp/core/widgets/hn_logo.dart';
import 'package:hire_near_fyp/core/widgets/hn_widgets.dart';
import 'package:hire_near_fyp/features/auth/presentation/widgets/labeled_dropdown_field.dart';
import 'package:hire_near_fyp/features/auth/presentation/widgets/labeled_input_field.dart';
import 'package:hire_near_fyp/features/profile/presentation/viewmodels/profile_view_model.dart';
import 'package:hire_near_fyp/features/profile/presentation/widgets/info_sheets.dart';
import 'package:provider/provider.dart';

/// Highest starting price a worker can set.
const int maxWorkerPrice = 100000;

/// "Become a Professional": a customer fills in their work profile and
/// switches to worker mode. With [editMode] a worker edits that profile.
class BecomeProfessionalScreen extends StatefulWidget {
  final bool editMode;

  /// Shown instead of the worker app when a worker account has no
  /// profession or price yet. There is nothing to go back to, so the back
  /// button offers to continue as a customer instead.
  final bool onboarding;

  const BecomeProfessionalScreen({
    super.key,
    this.editMode = false,
    this.onboarding = false,
  });

  @override
  State<BecomeProfessionalScreen> createState() =>
      _BecomeProfessionalScreenState();
}

class _BecomeProfessionalScreenState extends State<BecomeProfessionalScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _area = TextEditingController();
  final _price = TextEditingController();
  final _about = TextEditingController();
  String? _profession;
  String? _experience;
  String? _city;
  String _priceType = 'hourly';
  List<String> _services = [];
  String? _error;

  @override
  void initState() {
    super.initState();
    final u = context.read<ProfileViewModel>().user;
    if (u != null) {
      _name.text = u.name;
      _phone.text = u.phone;
      _area.text = u.area;
      _city = u.city.isEmpty ? null : u.city;
      _profession = WorkerOptions.professions.contains(u.skill) ? u.skill : null;
      _experience = WorkerOptions.experienceLevels.contains(u.experience)
          ? u.experience
          : null;
      if ((u.price ?? 0) > 0) _price.text = '${u.price}';
      _priceType = u.priceType;
      _about.text = u.description ?? '';
      _services = List.of(u.services);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _area.dispose();
    _price.dispose();
    _about.dispose();
    super.dispose();
  }

  Future<void> _addServices() async {
    final options = ServiceCategories.servicesFor(_profession)
        .where((s) => !_services.contains(s))
        .toList();
    final custom = TextEditingController();
    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          0,
          24,
          24 + MediaQuery.viewInsetsOf(ctx).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Add a Service',
              style: hnStyle(18, weight: FontWeight.w700, color: Colors.black),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in options)
                  ActionChip(
                    label: Text(s, style: hnStyle(13.5)),
                    avatar: const Icon(Icons.add, size: 18),
                    backgroundColor: AppColors.authGreenMint,
                    side: const BorderSide(color: AppColors.authGreenBorder),
                    onPressed: () => Navigator.pop(ctx, s),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: custom,
                    decoration: InputDecoration(
                      hintText: 'Or type your own service',
                      hintStyle: hnStyle(14, color: Colors.black45),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.authGreen,
                  ),
                  onPressed: () => Navigator.pop(ctx, custom.text.trim()),
                  icon: const Icon(Icons.check),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    custom.dispose();
    if (picked != null && picked.isNotEmpty && !_services.contains(picked)) {
      setState(() => _services = [..._services, picked]);
    }
  }

  Future<void> _leaveOnboarding() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Finish your work profile later?'),
        content: const Text(
          'Customers can only find and book you after you add your '
          'profession and price. You can continue as a customer for now.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Stay'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Continue as Customer'),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    final vm = context.read<ProfileViewModel>();
    await vm.setOnline(false);
    final ok = await vm.switchRole('user');
    if (!mounted) return;
    if (ok) {
      goHome(context, 'user');
    } else {
      showHnMessage(context, 'Could not switch mode', error: true);
    }
  }

  Future<void> _submit() async {
    final price = int.tryParse(_price.text.trim()) ?? 0;
    String? problem;
    if (_name.text.trim().isEmpty || _phone.text.trim().isEmpty) {
      problem = 'Name and phone are required';
    } else if (_profession == null || _experience == null || _city == null) {
      problem = 'Choose your profession, experience and city';
    } else if (price <= 0) {
      problem = 'Enter your starting price';
    } else if (price > maxWorkerPrice) {
      problem = 'Price can be at most PKR 100,000';
    } else if (_services.isEmpty) {
      problem = 'Add at least one service you offer';
    } else if (_about.text.trim().length < 20) {
      problem = 'Write a few lines about your services (20+ letters)';
    }
    setState(() => _error = problem);
    if (problem != null) return;

    final vm = context.read<ProfileViewModel>();
    final user = vm.user;
    if (user == null) return;
    final ok = await vm.saveWorkerProfile(
      user.copyWith(
        name: _name.text.trim(),
        phone: _phone.text.trim(),
        city: _city,
        area: _area.text.trim(),
        skill: _profession,
        experience: _experience,
        price: price,
        priceType: _priceType,
        services: _services,
        description: _about.text.trim(),
      ),
    );
    if (!mounted) return;
    if (!ok) {
      setState(() => _error = vm.error);
      return;
    }
    if (widget.editMode) {
      showHnMessage(context, 'Profile saved');
      Navigator.pop(context);
    } else {
      showHnMessage(context, 'Welcome to HireNear Pro!');
      goHome(context, 'worker');
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ProfileViewModel>();
    final user = vm.user;

    return Scaffold(
      body: HnBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            children: [
              Row(
                children: [
                  HnCircleButton(
                    icon: Icons.arrow_back_ios_new,
                    size: 44,
                    onTap: widget.onboarding
                        ? _leaveOnboarding
                        : () => Navigator.pop(context),
                  ),
                  const Expanded(
                    child: Center(
                      child: HnWordmark(tagline: 'Work • Earn • Grow'),
                    ),
                  ),
                  HnCircleButton(
                    icon: Icons.headset_mic_outlined,
                    size: 44,
                    onTap: () => showContactSupport(context),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              HnPageTitle(
                title: widget.editMode
                    ? 'Skills & Services'
                    : 'Become a Professional',
                subtitle: widget.editMode
                    ? 'Keep your work profile up to date'
                    : 'Grow your business with HireNear',
              ),
              if (!widget.editMode) ...[
                const SizedBox(height: 14),
                const _Stepper(active: 0),
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  HnAvatar(
                    name: user?.name ?? '',
                    imageUrl: user?.avatarUrl,
                    size: 120,
                    showBorder: true,
                    badgeIcon: Icons.photo_camera,
                    onBadgeTap: () => showComingSoon(context, 'Photo upload'),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Upload Profile Photo',
                          style: hnStyle(17, weight: FontWeight.w700, color: Colors.black),
                        ),
                        Text(
                          'Add a clear photo of yourself',
                          style: hnStyle(13.5, color: Colors.black54),
                        ),
                        const SizedBox(height: 8),
                        HnOutlineButton(
                          label: 'Change Photo',
                          icon: Icons.photo_camera_outlined,
                          height: 40,
                          fontSize: 13.5,
                          onTap: () => showComingSoon(context, 'Photo upload'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              LabeledInputField(
                icon: Icons.person,
                label: 'Full Name',
                hint: 'Your full name',
                controller: _name,
              ),
              LabeledInputField(
                icon: Icons.call,
                label: 'Phone Number',
                hint: '+92 300 1234567',
                controller: _phone,
                keyboardType: TextInputType.phone,
              ),
              LabeledDropdownField(
                icon: Icons.work,
                label: 'Profession',
                hint: 'Select profession',
                items: WorkerOptions.professions,
                value: _profession,
                onChanged: (v) => setState(() => _profession = v),
              ),
              LabeledDropdownField(
                icon: Icons.star,
                label: 'Experience Level',
                hint: 'Select experience',
                items: WorkerOptions.experienceLevels,
                value: _experience,
                onChanged: (v) => setState(() => _experience = v),
              ),
              LabeledDropdownField(
                icon: Icons.location_city,
                label: 'City',
                hint: 'Select city',
                items: WorkerOptions.cities,
                value: _city,
                onChanged: (v) => setState(() => _city = v),
              ),
              LabeledInputField(
                icon: Icons.location_on_outlined,
                label: 'Service Area',
                hint: 'e.g. F-8, G-11',
                controller: _area,
                isRequired: false,
              ),
              LabeledInputField(
                icon: Icons.payments_outlined,
                label: 'Starting Price (PKR)',
                hint: '800',
                controller: _price,
                keyboardType: TextInputType.number,
                trailing: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: AppColors.authSurface,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final t in const ['hourly', 'fixed'])
                        GestureDetector(
                          onTap: () => setState(() => _priceType = t),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: _priceType == t
                                  ? AppColors.authGreen
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              t == 'hourly' ? 'Hourly' : 'Fixed',
                              style: hnStyle(
                                13,
                                weight: FontWeight.w600,
                                color: _priceType == t
                                    ? Colors.white
                                    : Colors.black87,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 6, 4, 8),
                child: Row(
                  children: [
                    const Icon(Icons.settings, color: AppColors.authGreen),
                    const SizedBox(width: 8),
                    RichText(
                      text: TextSpan(
                        text: 'Services You Offer',
                        style: hnStyle(16, weight: FontWeight.w600, color: Colors.black),
                        children: const [
                          TextSpan(
                            text: ' *',
                            style: TextStyle(color: AppColors.authRequired),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final s in _services)
                    InputChip(
                      label: Text(s, style: hnStyle(13.5)),
                      backgroundColor: AppColors.authSurface,
                      side: const BorderSide(color: AppColors.authFieldBorder),
                      onDeleted: () => setState(
                        () => _services = [..._services]..remove(s),
                      ),
                    ),
                  ActionChip(
                    avatar: const Icon(
                      Icons.add,
                      color: AppColors.authGreen,
                      size: 18,
                    ),
                    label: Text(
                      'Add More',
                      style: hnStyle(
                        13.5,
                        weight: FontWeight.w600,
                        color: AppColors.authGreenDark,
                      ),
                    ),
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: AppColors.authGreenBorder),
                    onPressed: _addServices,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.authFieldBorder, width: 1.2),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 2),
                      child: Icon(Icons.chat, color: AppColors.authGreen),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: TextField(
                        controller: _about,
                        maxLines: 4,
                        minLines: 2,
                        maxLength: 400,
                        cursorColor: AppColors.authGreen,
                        style: hnStyle(14.5),
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          labelText: 'About Your Services *',
                          labelStyle: hnStyle(15, weight: FontWeight.w600, color: Colors.black),
                          floatingLabelBehavior: FloatingLabelBehavior.always,
                          hintText: 'Write about your skills and experience...',
                          hintStyle: hnStyle(14, color: Colors.black45),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              HnCard(
                child: Row(
                  children: [
                    const Icon(Icons.verified_user, color: AppColors.authGreen, size: 34),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'CNIC / Verification Documents',
                            style: hnStyle(14.5, weight: FontWeight.w600, color: Colors.black),
                          ),
                          Text(
                            'Upload CNIC to get the Verified badge',
                            style: hnStyle(12, color: Colors.black54),
                          ),
                        ],
                      ),
                    ),
                    HnOutlineButton(
                      label: 'Upload',
                      icon: Icons.cloud_upload_outlined,
                      height: 40,
                      fontSize: 13.5,
                      onTap: () => showComingSoon(context, 'Document upload'),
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
                    style: hnStyle(13, weight: FontWeight.w500, color: AppColors.statusRedFg),
                  ),
                ),
              const SizedBox(height: 16),
              HnPrimaryButton(
                label: widget.editMode ? 'Save Changes' : 'Submit Application',
                trailingArrow: !widget.editMode,
                icon: widget.editMode ? Icons.check : null,
                isLoading: vm.isSaving,
                onTap: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  final int active;
  const _Stepper({required this.active});

  @override
  Widget build(BuildContext context) {
    const labels = ['Profile', 'Services', 'Documents', 'Review'];
    return Row(
      children: [
        for (var i = 0; i < labels.length; i++) ...[
          if (i > 0)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 22),
                child: Container(
                  height: 3,
                  color: i <= active ? AppColors.authGreen : AppColors.authFieldBorder,
                ),
              ),
            ),
          Column(
            children: [
              CircleAvatar(
                radius: 15,
                backgroundColor: i <= active
                    ? AppColors.authGreen
                    : AppColors.authFieldBorder,
                child: Text(
                  '${i + 1}',
                  style: hnStyle(
                    14,
                    weight: FontWeight.w700,
                    color: i <= active ? Colors.white : Colors.black54,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                labels[i],
                style: hnStyle(
                  12,
                  weight: i == active ? FontWeight.w600 : FontWeight.w400,
                  color: i == active ? AppColors.authGreen : Colors.black54,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
