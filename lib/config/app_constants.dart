/// Application-wide constants including colors, strings, and configuration values
class AppConstants {
  // Prevent instantiation
  AppConstants._();

  // ============ App Info ============
  static const String appName = 'TaskFlow';
  static const String appTagline = 'Sign in to manage your tasks';

  // ============ Animation Durations ============
  static const Duration animationDuration = Duration(milliseconds: 300);
  static const Duration shortAnimationDuration = Duration(milliseconds: 200);
  static const Duration longAnimationDuration = Duration(milliseconds: 900);
  static const Duration fabAnimationDuration = Duration(milliseconds: 400);

  // ============ Timeouts ============
  static const Duration requestTimeout = Duration(seconds: 15);
  static const Duration syncDelay = Duration(seconds: 3);
  static const Duration pullRefreshDelay = Duration(seconds: 1);

  // ============ API Configuration ============
  static const String baseUrl = 'https://jsonplaceholder.typicode.com';
  static const int maxRetries = 3;
  static const int pageSize = 20;
  static const int defaultPage = 1;

  // ============ Cache Keys ============
  static const String todoBoxName = 'todos';
  static const String pendingOpsKey = 'pending_operations';
  static const String lastSyncKey = 'last_sync_timestamp';
  static const String loggedInUserKey = 'logged_in_user';
  static const String loggedInUserIdKey = 'logged_in_user_id';

  // ============ Hive Configuration ============
  static const int todoAdapterTypeId = 0;

  // ============ UI - Padding & Spacing ============
  static const double paddingXSmall = 4.0;
  static const double paddingSmall = 8.0;
  static const double paddingMedium = 12.0;
  static const double paddingLarge = 16.0;
  static const double paddingXLarge = 20.0;
  static const double paddingXXLarge = 24.0;
  static const double paddingHuge = 32.0;

  // ============ UI - Border Radius ============
  static const double radiusSmall = 6.0;
  static const double radiusMedium = 12.0;
  static const double radiusLarge = 16.0;
  static const double radiusXLarge = 20.0;
  static const double radiusCircle = 24.0;

  // ============ UI - Font Sizes ============
  static const double fontSizeSmall = 10.0;
  static const double fontSizeMedium = 12.0;
  static const double fontSizeBody = 13.0;
  static const double fontSizeSubtitle = 14.0;
  static const double fontSizeTitle = 16.0;
  static const double fontSizeHeading = 18.0;
  static const double fontSizeAppBar = 20.0;
  static const double fontSizeLogo = 36.0;

  // ============ UI - Icon Sizes ============
  static const double iconSizeSmall = 12.0;
  static const double iconSizeMedium = 16.0;
  static const double iconSizeStandard = 18.0;
  static const double iconSizeLarge = 22.0;
  static const double iconSizeXLarge = 44.0;
  static const double iconSizeHuge = 64.0;

  // ============ UI - Button Heights ============
  static const double buttonHeightSmall = 40.0;
  static const double buttonHeightMedium = 48.0;
  static const double buttonHeightLarge = 54.0;

  // ============ UI - Widget Sizes ============
  static const double avatarRadius = 20.0;
  static const double checkboxSize = 28.0;
  static const double progressBarHeight = 8.0;
  static const double listTileHeight = 64.0;
  static const double logoSize = 80.0;
  static const double connectedBannerHeight = 36.0;

  // ============ UI - Elevation ============
  static const double elevationSmall = 2.0;
  static const double elevationMedium = 4.0;
  static const double elevationLarge = 8.0;

  // ============ UI - Blur Radius ============
  static const double blurRadiusSmall = 4.0;
  static const double blurRadiusMedium = 8.0;
  static const double blurRadiusLarge = 12.0;
  static const double blurRadiusXLarge = 20.0;

  // ============ Pagination ============
  static const int maxShimmerItems = 10;
  static const int todoListTakeCount = 20;
}