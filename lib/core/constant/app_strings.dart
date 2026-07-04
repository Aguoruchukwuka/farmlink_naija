// lib/core/constant/app_strings.dart

class AppStrings {
  AppStrings._();

  static const String english = 'en';
  static const String hausa   = 'ha';

  // ── APP META ──────────────────────────────────────────────────────────────
  static const String appName = 'FarmLink Naija';
  static const String tagline = 'Linking Farmers. Connecting Markets.';

  // ── AUTH ──────────────────────────────────────────────────────────────────
  static const String createAccount   = 'Create Account';
  static const String login           = 'Login';
  static const String logout          = 'Logout';
  static const String start           = 'Start';
  static const String onboardingButton = 'Fara / Get Started';
  static const String loginLink       = 'Shiga / Login';

  static const String fullName        = 'Full Name';
  static const String phoneNumber     = 'Phone Number';
  static const String state           = 'State';
  static const String password        = 'Password';
  static const String confirmPassword = 'Confirm Password';

  static const String otpVerification = 'OTP Verification';
  static const String enterOtp        = 'Enter OTP';
  static const String resendOtp       = 'Resend OTP';
  static const String verify          = 'Verify';

  static const String profileSetup    = 'Profile Setup';
  static const String farmer          = 'Farmer';
  static const String buyer           = 'Buyer';
  static const String continueText    = 'Continue';

  // ── DASHBOARD ─────────────────────────────────────────────────────────────
  static const String welcomeBack   = 'Welcome Back,';
  static const String totalListings = 'Total Listings';
  static const String totalViews    = 'Total Views';
  static const String totalSold     = 'Total Sold';
  static const String marketPrices  = 'Market Prices';
  static const String seeAll        = 'See All →';

  // ── LISTINGS ──────────────────────────────────────────────────────────────
  static const String createListing = 'Create Listing';
  static const String selectCrop    = 'Select Crop';
  static const String quantity      = 'Quantity (Kg)';
  static const String pricePerKg    = 'Price per Kg (₦)';
  static const String location      = 'Location';
  static const String description   = 'Description';
  static const String postListing   = 'Post Listing';
  static const String myListings    = 'My Listings';
  static const String active        = 'Active';
  static const String completed     = 'Completed';

  // ── BROWSE ────────────────────────────────────────────────────────────────
  static const String browseMarket = 'Browse Market';
  static const String searchHint   = 'Search crops...';
  static const String filter       = 'Filter';

  // ── GENERAL ───────────────────────────────────────────────────────────────
  static const String myInterests   = 'My Interests';
  static const String interested    = 'Interested';
  static const String messages      = 'Messages';
  static const String analytics     = 'Analytics';
  static const String revenue       = 'Revenue';
  static const String notifications = 'Notifications';
  static const String settings      = 'Settings';
  static const String premium       = 'Premium Plan';
  static const String language      = 'Language';
  static const String account       = 'Account Info';
  static const String save          = 'Save';
  static const String cancel        = 'Cancel';
  static const String goPremium     = 'Go Premium';
  static const String viewAll       = 'View All';

  // ── SYNC STATUS ───────────────────────────────────────────────────────────
  static const String syncing      = 'Syncing...';
  static const String synced       = 'Synced';
  static const String statusFailed  = 'Sync Failed';
  static const String statusOffline = 'Offline';
  // Aliases used by SyncStatusBadge
  static const String failed  = statusFailed;
  static const String offline = statusOffline;

  // ── BOTTOM NAV ────────────────────────────────────────────────────────────
  static const String homeNav          = 'Home';
  static const String listingsNav      = 'Listings';
  static const String pricesNav        = 'Prices';
  static const String notificationsNav = 'Alerts';
  static const String settingsNav      = 'Settings';

  // ── HAUSA TRANSLATIONS ────────────────────────────────────────────────────
  static const Map<String, String> _hausa = {
    appName:       'FarmLink Naija',
    tagline:       'Ga Manoma. Sayi da Siyarwa Cikin Sauki.',
    createAccount: 'Kirkiri Asusu',
    login:         'Shiga',
    logout:        'Fita',
    start:         'Fara',
    fullName:      'Sunan Cika',
    phoneNumber:   'Lambar Wayar',
    state:         'Jiha',
    password:      'Kalmar Sirri',
    confirmPassword: 'Tabbatar da Kalmar Sirri',
    otpVerification: 'Tantance Lambar',
    enterOtp:      'Shigar da OTP',
    resendOtp:     'Sake aikawa da OTP',
    verify:        'Tabbatar',
    profileSetup:  'Bayanan Kai',
    farmer:        'Manomi',
    buyer:         'Mai Saye',
    continueText:  'Ci Gaba',
    welcomeBack:   'Barka da dawowa,',
    totalListings: 'Jimlar Listina',
    totalViews:    'Duka Views',
    totalSold:     'Jimlar Sayarwa',
    marketPrices:  'Farashin Kasuwa',
    seeAll:        'Duba duka →',
    createListing: 'Kirkiri Bayarwa',
    selectCrop:    'Zaɓi Amfanin Gona',
    quantity:      'Yawa (Kg)',
    pricePerKg:    'Farashi a Kilo (₦)',
    location:      'Wuri',
    description:   'Bayani',
    postListing:   'Buga Bayarwa',
    myListings:    'Bayarwata',
    active:        'Aiki',
    completed:     'An Kammala',
    browseMarket:  'Bincike Kasuwa',
    searchHint:    'Nemi amfanin gona...',
    filter:        'Tacewa',
    myInterests:   'Shaawata',
    interested:    'Sha\'awa',
    messages:      'Sakonni',
    analytics:     'Kididdiga',
    revenue:       'Kudin Shiga',
    notifications: 'Sanarwa',
    settings:      'Saituna',
    premium:       'Shirin Premium',
    language:      'Harshe',
    account:       'Asusunka',
    syncing:       'Ana tura bayanai...',
    synced:        'An gama tura bayanai',
    statusFailed:  'An Kasa Haɗawa',
    statusOffline: 'Babu Intanet',
    save:          'Ajiye',
    cancel:        'Soke',
    goPremium:     'Sanya Premium',
    viewAll:       'Duba Duka',
    homeNav:       'Gida',
    listingsNav:   'Listina',
    pricesNav:     'Farashi',
  };

  static String get(String key, String lang) {
    if (lang == hausa) return _hausa[key] ?? key;
    return key;
  }
}
