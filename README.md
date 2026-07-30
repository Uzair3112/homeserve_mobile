# HomeServe Mobile

A full-featured Flutter marketplace connecting homeowners with local home service providers. Book plumbing, electrical, HVAC, and home maintenance services with real-time tracking.

## Features

### For Customers
- Browse service categories (plumbing, electrical, HVAC, cleaning, painting, carpentry, pest control, gardening)
- Discover nearby providers with map and list views
- View provider profiles, ratings, reviews, and pricing
- Book services with date/time selection and map-based address pin
- Track booking status through complete lifecycle
- Rate and review completed services
- File complaints on bookings

### For Service Providers
- 7-step registration wizard (location, profile, services, pricing, working hours, service radius, verification)
- Dashboard with earnings charts, booking stats, and review summaries
- Manage incoming booking requests (accept/reject/complete)
- Set weekly availability schedules with online/offline toggling
- Edit profile, services, and pricing

### Booking Lifecycle
`requested` → `confirmed` → `in_progress` → `awaiting_confirmation` → `completed`

Supports `rejected` and `cancelled` states with reason tracking.

## Tech Stack

| Layer | Technology |
|-------|-----------|
| **Framework** | Flutter (Dart 3.0+) |
| **State Management** | Riverpod |
| **Backend** | Firebase (Auth, Firestore, Storage) |
| **Maps** | Google Maps API + Geolocator |
| **Routing** | GoRouter with role-based auth guards |
| **Architecture** | Feature-first with data/domain/presentation layers |

## Getting Started

### Prerequisites
- Flutter SDK (stable channel, >=3.0.0)
- A Firebase project with Auth, Firestore, and Storage enabled
- Google Maps API key

### Setup

1. Clone the repo
2. Create a `.env` file in the project root:
   ```
   GOOGLE_MAPS_API_KEY=your_key_here
   ```
3. Place your Firebase config files:
   - `android/app/google-services.json`
   - `ios/Runner/GoogleService-Info.plist`
4. Run the app:
   ```sh
   flutter pub get
   flutter run
   ```

The app seeds demo provider data on first launch for testing.

## Project Structure

```
lib/
├── app/              # App entry point, router
├── core/             # Theme, constants, widgets, utils, extensions
├── features/         # Feature modules (auth, customer, provider, etc.)
├── services/         # Firebase auth, Firestore data, geo, notifications
└── main.dart         # App bootstrap
```

## Author

**Uzair Tariq**
