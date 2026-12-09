import 'package:clean_house_core/clean_house_core.dart';

/// UI catalog metadata mapped to Stitch assets in `assets/images/`.
class CatalogService {
  const CatalogService({
    required this.id,
    required this.title,
    required this.shortTitle,
    required this.categoryLabel,
    required this.category,
    required this.durationLabel,
    required this.description,
    required this.priceInPaise,
    required this.imageAsset,
    this.rating = '4.9',
    this.reviewCount = 240,
    this.teamLabel = '3-person team',
  });

  final String id;
  final String title;
  final String shortTitle;
  final String categoryLabel;
  final ServiceCategory category;
  final String durationLabel;
  final String description;
  final int priceInPaise;
  final String imageAsset;
  final String rating;
  final int reviewCount;
  final String teamLabel;
}

const kCatalogServices = <CatalogService>[
  CatalogService(
    id: 'regular-home',
    title: 'Regular Home Cleaning',
    shortTitle: 'Home Cleaning',
    categoryLabel: 'Home Cleaning',
    category: ServiceCategory.regularHome,
    durationLabel: '90 mins',
    description: 'Dusting, sweeping & mopping across living and bedrooms.',
    priceInPaise: 99900,
    imageAsset: 'assets/images/home-1.jpg',
    teamLabel: '2-person team',
  ),
  CatalogService(
    id: 'deep-cleaning',
    title: 'Full Home Deep Cleaning',
    shortTitle: 'Deep Cleaning',
    categoryLabel: 'Deep Cleaning',
    category: ServiceCategory.deepCleaning,
    durationLabel: '4–5 hrs',
    description:
        'Room-by-room sanitization covering floors, upholstery, bathrooms, '
        'and kitchen surfaces with eco-safe solutions.',
    priceInPaise: 249900,
    imageAsset: 'assets/images/home-3.jpg',
    teamLabel: '3-person team',
  ),
  CatalogService(
    id: 'kitchen-cleaning',
    title: 'Kitchen Cleaning',
    shortTitle: 'Kitchen Cleaning',
    categoryLabel: 'Kitchen & Bath',
    category: ServiceCategory.kitchen,
    durationLabel: '75 mins',
    description: 'Degreasing, chimney exterior, sink & counter polish.',
    priceInPaise: 79900,
    imageAsset: 'assets/images/services-3.jpg',
    teamLabel: '2-person team',
  ),
  CatalogService(
    id: 'bathroom-cleaning',
    title: 'Bathroom Cleaning',
    shortTitle: 'Bathroom Cleaning',
    categoryLabel: 'Kitchen & Bath',
    category: ServiceCategory.bathroom,
    durationLabel: '60 mins',
    description: 'Descaling, tile scrub & fixture sanitization.',
    priceInPaise: 59900,
    imageAsset: 'assets/images/services-4.jpg',
    teamLabel: '1-person specialist',
  ),
  CatalogService(
    id: 'sofa-upholstery',
    title: 'Sofa & Upholstery Cleaning',
    shortTitle: 'Sofa & Upholstery',
    categoryLabel: 'Sofa & Upholstery',
    category: ServiceCategory.sofaUpholstery,
    durationLabel: '75 mins',
    description: 'Foam & steam extraction for fabric and leatherette sofas.',
    priceInPaise: 79900,
    imageAsset: 'assets/images/home-4.jpg',
    teamLabel: '2-person team',
  ),
  CatalogService(
    id: 'carpet-rug',
    title: 'Carpet & Rug Cleaning',
    shortTitle: 'Carpet & Rug',
    categoryLabel: 'Carpet & Rug',
    category: ServiceCategory.carpetRug,
    durationLabel: '60 mins',
    description: 'Deep steam & stain removal for area rugs and carpets.',
    priceInPaise: 69900,
    imageAsset: 'assets/images/services-6.jpg',
    teamLabel: '1-person specialist',
  ),
  CatalogService(
    id: 'window-cleaning',
    title: 'Window Cleaning',
    shortTitle: 'Window Cleaning',
    categoryLabel: 'Window Cleaning',
    category: ServiceCategory.window,
    durationLabel: '50 mins',
    description: 'Streak-free glass, frames & sliding tracks.',
    priceInPaise: 49900,
    imageAsset: 'assets/images/services-7.jpg',
    teamLabel: '1-person specialist',
  ),
  CatalogService(
    id: 'pest-control-pack',
    title: '2-Visit Pest-Control Pack',
    shortTitle: 'Pest Control',
    categoryLabel: 'Pest Control',
    category: ServiceCategory.pestControl,
    durationLabel: '2 sessions',
    description: 'Eco-safe kitchen & perimeter protection with follow-up visit.',
    priceInPaise: 149900,
    imageAsset: 'assets/images/home-2.jpg',
    teamLabel: 'Certified technician',
  ),
];

CatalogService findCatalogService(String id) {
  return kCatalogServices.firstWhere(
    (s) => s.id == id,
    orElse: () => kCatalogServices[1],
  );
}
