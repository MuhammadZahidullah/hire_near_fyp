import 'package:url_launcher/url_launcher.dart';

/// Opens the phone dialer. Returns false if the number is empty or no
/// app could open it.
Future<bool> callPhoneNumber(String? phone) async {
  final cleaned = (phone ?? '').replaceAll(RegExp(r'[^0-9+]'), '');
  if (cleaned.isEmpty) return false;
  try {
    return await launchUrl(Uri(scheme: 'tel', path: cleaned));
  } catch (_) {
    return false;
  }
}
