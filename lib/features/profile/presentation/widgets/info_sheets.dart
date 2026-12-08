import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hire_near_fyp/core/theme/app_colors.dart';
import 'package:hire_near_fyp/core/theme/hn_text.dart';
import 'package:hire_near_fyp/core/widgets/hn_logo.dart';
import 'package:hire_near_fyp/core/widgets/hn_widgets.dart';

/// Support contact shown in the app. Change these to your own details.
const String supportEmail = 'support@hirenear.pk';
const String supportPhone = '+92 300 0000000';
const String appVersion = '2.0.0';

Future<void> _sheet(BuildContext context, String title, List<Widget> body) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: Colors.white,
    builder: (ctx) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(ctx).height * 0.8,
        ),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          children: [
            Text(
              title,
              style: hnStyle(20, weight: FontWeight.w700, color: Colors.black),
            ),
            const SizedBox(height: 10),
            ...body,
          ],
        ),
      ),
    ),
  );
}

Widget _p(String text) => Padding(
  padding: const EdgeInsets.only(bottom: 10),
  child: Text(text, style: hnStyle(14, color: Colors.black87, height: 1.5)),
);

Widget _h(String text) => Padding(
  padding: const EdgeInsets.only(top: 6, bottom: 4),
  child: Text(text, style: hnStyle(15, weight: FontWeight.w600, color: Colors.black)),
);

Future<void> showContactSupport(BuildContext context) {
  Widget row(IconData icon, String label, String value) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: HnIconCircle(icon: icon, size: 44),
    title: Text(label, style: hnStyle(14, color: Colors.black54)),
    subtitle: Text(
      value,
      style: hnStyle(15, weight: FontWeight.w600, color: Colors.black),
    ),
    trailing: const Icon(Icons.copy, size: 20),
    onTap: () {
      Clipboard.setData(ClipboardData(text: value));
      Navigator.pop(context);
      showHnMessage(context, '$label copied');
    },
  );
  return _sheet(context, 'Contact Support', [
    _p('Our team replies every day from 9 AM to 9 PM (PKT).'),
    row(Icons.email_outlined, 'Email', supportEmail),
    row(Icons.phone_outlined, 'Phone / WhatsApp', supportPhone),
  ]);
}

Future<void> showHelpCentre(BuildContext context) {
  return _sheet(context, 'Help Centre', [
    _h('How do I book a worker?'),
    _p('Open a worker profile, tap Book Now, choose the service, day and '
        'time, then send the request. You will be notified when the worker '
        'accepts.'),
    _h('How do I pay?'),
    _p('Pay the worker directly after the job is done. Never pay before '
        'the work starts.'),
    _h('Can I cancel a booking?'),
    _p('Yes. You can cancel while the booking is Pending or Accepted from '
        'My Bookings.'),
    _h('How do I become a worker?'),
    _p('Go to Profile and tap Become a Professional. Fill in your '
        'profession, experience, price and services.'),
    _h('Still need help?'),
    _p('Contact us at $supportEmail.'),
  ]);
}

Future<void> showTerms(BuildContext context) {
  return _sheet(context, 'Terms & Conditions', [
    _p('HireNear connects customers with independent local professionals. '
        'Workers are not employees of HireNear.'),
    _p('Customers agree to give correct booking details and to pay the '
        'agreed price after the work is complete.'),
    _p('Workers agree to give honest profile information, arrive on time '
        'and do the work professionally.'),
    _p('Abusive behaviour, fake bookings or fake reviews may lead to the '
        'account being removed.'),
    _p('HireNear is a final year project and these terms are a sample.'),
  ]);
}

Future<void> showPrivacy(BuildContext context) {
  return _sheet(context, 'Privacy Policy', [
    _p('We store your name, email, phone number and city so that customers '
        'and workers can find and contact each other.'),
    _p('Your phone number is shared only with the people you book or '
        'who book you.'),
    _p('Messages are stored securely in Firebase and are visible only to '
        'the two people in the chat.'),
    _p('You can ask us to delete your account at any time by contacting '
        '$supportEmail.'),
  ]);
}

Future<void> showAboutHireNear(BuildContext context) {
  return _sheet(context, 'About HireNear', [
    const Center(child: HnWordmark()),
    const SizedBox(height: 12),
    _p('HireNear helps you find, book and hire trusted professionals near '
        'you: plumbers, electricians, painters, cleaners and more.'),
    _p('Version $appVersion'),
  ]);
}

/// Mint footer card: "HireNear 2.0.0 - Find. Book. Hire."
class AppVersionCard extends StatelessWidget {
  const AppVersionCard({super.key});

  @override
  Widget build(BuildContext context) {
    return HnMintCard(
      child: Row(
        children: [
          const HnIconCircle(
            icon: Icons.info,
            size: 46,
            background: AppColors.authGreen,
            color: Colors.white,
          ),
          Expanded(
            child: Column(
              children: [
                Text(
                  'HireNear $appVersion',
                  style: hnStyle(16, weight: FontWeight.w700, color: Colors.black),
                ),
                Text(
                  'Find. Book. Hire.',
                  style: hnStyle(13, color: AppColors.authGreenDark),
                ),
              ],
            ),
          ),
          const Icon(Icons.favorite_border, color: AppColors.authGreen),
        ],
      ),
    );
  }
}
