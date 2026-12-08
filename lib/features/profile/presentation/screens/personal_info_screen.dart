import 'package:flutter/material.dart';
import 'package:hire_near_fyp/core/constants/worker_options.dart';
import 'package:hire_near_fyp/core/theme/hn_text.dart';
import 'package:hire_near_fyp/core/widgets/hn_background.dart';
import 'package:hire_near_fyp/core/widgets/hn_widgets.dart';
import 'package:hire_near_fyp/features/auth/presentation/widgets/labeled_dropdown_field.dart';
import 'package:hire_near_fyp/features/auth/presentation/widgets/labeled_input_field.dart';
import 'package:hire_near_fyp/features/profile/presentation/viewmodels/profile_view_model.dart';
import 'package:provider/provider.dart';

/// Edit name, phone, city and area.
class PersonalInfoScreen extends StatefulWidget {
  const PersonalInfoScreen({super.key});

  @override
  State<PersonalInfoScreen> createState() => _PersonalInfoScreenState();
}

class _PersonalInfoScreenState extends State<PersonalInfoScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _area = TextEditingController();
  String? _city;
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
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _area.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty || _phone.text.trim().isEmpty) {
      setState(() => _error = 'Name and phone are required');
      return;
    }
    if (_city == null) {
      setState(() => _error = 'Please choose your city');
      return;
    }
    setState(() => _error = null);
    final vm = context.read<ProfileViewModel>();
    final ok = await vm.updatePersonalInfo(
      name: _name.text.trim(),
      phone: _phone.text.trim(),
      city: _city!,
      area: _area.text.trim(),
    );
    if (!mounted) return;
    if (ok) {
      showHnMessage(context, 'Profile updated');
      Navigator.pop(context);
    } else {
      setState(() => _error = vm.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ProfileViewModel>();
    final email = vm.userEmail;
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
                title: 'Personal Information',
                subtitle: 'Name, phone and address',
              ),
              const SizedBox(height: 18),
              LabeledInputField(
                icon: Icons.person_outline,
                label: 'Full Name',
                hint: 'Enter your full name',
                controller: _name,
              ),
              LabeledInputField(
                icon: Icons.phone_outlined,
                label: 'Phone Number',
                hint: '+92 300 1234567',
                controller: _phone,
                keyboardType: TextInputType.phone,
              ),
              LabeledDropdownField(
                icon: Icons.location_city_outlined,
                label: 'City',
                hint: 'Select city',
                items: WorkerOptions.cities,
                value: _city,
                onChanged: (v) => setState(() => _city = v),
              ),
              LabeledInputField(
                icon: Icons.location_on_outlined,
                label: 'Area / Sector',
                hint: 'e.g. F-8, G-11, Bahria Town',
                controller: _area,
                isRequired: false,
              ),
              if (email.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12, left: 4),
                  child: Row(
                    children: [
                      const Icon(Icons.mail_outline, size: 20, color: Colors.black54),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '$email (cannot be changed)',
                          style: hnStyle(13, color: Colors.black54),
                        ),
                      ),
                    ],
                  ),
                ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(
                    _error!,
                    textAlign: TextAlign.center,
                    style: hnStyle(13, color: Colors.red),
                  ),
                ),
              HnPrimaryButton(
                label: 'Save Changes',
                icon: Icons.check,
                isLoading: vm.isSaving,
                onTap: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
