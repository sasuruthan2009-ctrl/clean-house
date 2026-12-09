import 'package:clean_house_core/clean_house_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract interface class PolicyRepository {
  Future<List<PlatformPolicy>> fetchPolicies();
}

const kBaselinePolicies = <PlatformPolicy>[
  PlatformPolicy(
    slug: 'booking',
    title: 'Booking Policy',
    summary: 'Guest checkout & per-visit scheduling.',
    content:
        'Bookings may be placed as a guest without mandatory registration. '
        'Confirmed residential categories include Regular Home, Deep, Kitchen, '
        'Bathroom, Sofa & Upholstery, Carpet & Rug, and Window cleaning.',
  ),
  PlatformPolicy(
    slug: 'cancellation',
    title: 'Cancellation & Rescheduling',
    summary: 'Notice window & rescheduling requests.',
    content:
        'Cancellation and rescheduling rules are confirmed at checkout. '
        'Please contact support with your booking code for assistance.',
  ),
  PlatformPolicy(
    slug: 'payment',
    title: 'Payment Policy',
    summary: 'UPI, one-time card checkout, or pay on visit.',
    content:
        'Clean House does not store card numbers, CVV, or payment credentials. '
        'Payments are processed one-time via supported providers or on visit.',
  ),
  PlatformPolicy(
    slug: 'expectations',
    title: 'Service Expectations',
    summary: 'Verified specialists & eco-safe supplies.',
    content:
        'Assigned specialists carry standard cleaning equipment. Please ensure '
        'water and electricity access at the service location.',
  ),
  PlatformPolicy(
    slug: 'privacy',
    title: 'Privacy Policy',
    summary: 'Zero persistent customer profiles or saved addresses.',
    content:
        'Service addresses and contact details are used strictly for the '
        'requested visit. Device location is requested only when needed.',
  ),
  PlatformPolicy(
    slug: 'terms',
    title: 'Terms & Conditions',
    summary: 'Platform usage & operational terms.',
    content:
        'Use of Clean House is subject to serviceability in your area and '
        'authorized specialist availability.',
  ),
];

class SupabasePolicyRepository implements PolicyRepository {
  SupabasePolicyRepository(this._config);

  final SupabaseConfig _config;

  @override
  Future<List<PlatformPolicy>> fetchPolicies() async {
    if (!_config.isConfigured) return kBaselinePolicies;
    try {
      final rows = await Supabase.instance.client
          .from('policies')
          .select('slug, title, summary, content')
          .eq('is_published', true);
      final list = (rows as List<dynamic>).map((raw) {
        final m = raw as Map<String, dynamic>;
        return PlatformPolicy(
          slug: m['slug']?.toString() ?? '',
          title: m['title']?.toString() ?? '',
          summary: m['summary']?.toString() ?? '',
          content: m['content']?.toString() ?? '',
        );
      }).toList();
      return list.isEmpty ? kBaselinePolicies : list;
    } catch (e) {
      AppLogger.warning('Falling back to baseline policies: $e');
      return kBaselinePolicies;
    }
  }
}
