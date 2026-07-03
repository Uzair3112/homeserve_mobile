class AppConstants {
  AppConstants._();

  /// Use `--dart-define=USE_FIREBASE=false` to fall back to mock data.
  /// Defaults to true (Firestore live data).
  static const bool kUseFirebase = bool.fromEnvironment('USE_FIREBASE', defaultValue: true);

  static const double spacingXs = 4;
  static const double spacingSm = 8;
  static const double spacingMd = 12;
  static const double spacingLg = 16;
  static const double spacingXl = 24;
  static const double spacingXxl = 32;
  static const double spacingXxxl = 48;

  static const double radiusSm = 8;
  static const double radiusMd = 12;
  static const double radiusLg = 16;
  static const double radiusPill = 999;

  static const String appName = 'HomeServe';
  static const String customerRole = 'customer';
  static const String providerRole = 'provider';
  static const List<int> serviceRadiusOptions = [5, 10, 20];

  static const List<String> serviceCategories = [
    'plumbing',
    'electrical',
    'car_cleaning',
    'carpentry',
    'painting',
    'gardening',
  ];

  static const Map<String, String> serviceCategoryLabels = {
    'plumbing': 'Plumbing',
    'electrical': 'Electrical Work',
    'car_cleaning': 'Car Cleaning',
    'carpentry': 'Carpentry',
    'painting': 'Painting & Decor',
    'gardening': 'Gardening',
  };
}
