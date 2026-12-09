# Clean House — Stitch Asset Inventory

All files in the root [`stitch-images/`](../stitch-images) directory were extracted from the **Clean House Mobile App** Stitch project (`projects/14971862950558458142`) and are preserved unmodified as the visual and asset source of truth.

> **Important:** Do **not** use full screen screenshots as production UI backgrounds. All screens must be recreated using native Flutter widgets from `clean_house_design_system`, using the extracted images below as actual content assets (`Image.asset`).

## Image Inventory & Screen Mapping

| File in `stitch-images/` | Size (bytes) | Original Stitch Asset | Screens Using It | Intended Production Usage |
|---|---:|---|---|---|
| `project-thumbnail.jpg` | 148,147 | Project overview thumbnail | Stitch Canvas | **Reference only** — do not bundle in production apps. |
| `home-1.jpg` | 739,621 | `hero_living_room.jpg` | Home, Services | Home hero banner background; Regular Home Cleaning service card thumbnail. |
| `home-2.jpg` | 926,619 | `banner_pest_control.jpg` | Home, Services, Cart & Booking, Search & Location | Home eco-safe pest control promo banner; "2-Visit Pest-Control Pack" card thumbnail. |
| `home-3.jpg` | 796,500 | `detail_cleaning_room.jpg` | Home, Services, Cart & Booking, Search & Location | "Full Home Deep Cleaning" featured card and list/cart item thumbnail. |
| `home-4.jpg` | 802,374 | `service_sofa_cleaning.jpg` | Home, Services, Search & Location | "Sofa & Upholstery Cleaning" featured card and service catalog thumbnail. |
| `services-3.jpg` | 654,092 | `service_kitchen_cleaning.jpg` | Services, Search & Location | "Kitchen Cleaning" service catalog card thumbnail. |
| `services-4.jpg` | 557,976 | `service_bathroom_cleaning.jpg` | Services, Search & Location | "Bathroom Cleaning" service catalog card thumbnail. |
| `services-6.jpg` | 746,906 | `service_carpet_cleaning.jpg` | Services, Search & Location | "Carpet and Rug Cleaning" service catalog card thumbnail. |
| `services-7.jpg` | 653,399 | `service_window_cleaning.jpg` | Services, Search & Location | "Window Cleaning" service catalog card thumbnail. |
| `service-detail-1.jpg` | 725,974 | `hero_deep_cleaning_living_room` | Service Detail | Service Detail screen hero header photo ("Spotless modern Indian living room after deep cleaning"). |
| `service-detail-2.jpg` | 643,822 | `avatar_specialist.jpg` | Service Detail, Booking Tracking | Verified Clean House specialist avatar (e.g., assigned team lead on Service Detail & Booking Tracking). |
| `booking-tracking-1.jpg` | 789,583 | `tracking_map_rn_colony.jpg` | Booking Tracking | Reference route map preview (`RN Colony`); replace or augment with live map/location widget when implementing tracking. |
| `auth-signin-hero.jpg` | 788,621 | `auth_signin_hero.jpg` | Sign In (Light & Dark) | Photographic hero header on the customer/worker Sign In screen. |
| `auth-register-hero.jpg` | 827,138 | `auth_register_hero.jpg` | Create Account (Light & Dark) | Photographic hero header on the client Create Account screen. |

## Asset Bundling Strategy

- Original files remain untouched in `stitch-images/`.
- `apps/customer_app` can reference them in `pubspec.yaml` (or copy/symlink optimized versions into `apps/customer_app/assets/images/` during Phase 2 UI implementation) excluding `project-thumbnail.jpg`.
- Never commit API keys or secrets alongside asset configuration.
