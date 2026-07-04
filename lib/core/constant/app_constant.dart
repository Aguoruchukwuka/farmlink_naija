/// core/constants/app_constants.dart

class AppConstants {
  AppConstants._(); // Private constructor to prevent instantiation

  // ====================== API CONFIG ======================
  static const String baseUrl = "https://api.farmlinknaija.com";
  static const String apiVersion = "/v1";

  static const Duration connectionTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);
  static const Duration sendTimeout = Duration(seconds: 10);

  // ====================== AUTH ======================
  static const int otpLength = 4;
  static const int otpResendCooldownSeconds = 60;
  static const int phoneNumberLength = 11; // Nigerian format: 080XXXXXXXX

  // ====================== SYNC & OFFLINE ======================
  static const int maxSyncRetries = 3;
  static const Duration syncRetryInterval = Duration(seconds: 8);
  static const Duration syncBackoffMultiplier = Duration(seconds: 2);

  static const int maxSyncQueueItems = 50;
  static const Duration syncInterval = Duration(minutes: 5);

  // ====================== LISTINGS ======================
  static const int listingExpiryDays = 30;
  static const int maxListingsPerFarmer = 20;
  static const double defaultQuantityStep = 5.0; // Kg steps

  // ====================== LOCATION & DISTANCE ======================
  static const double defaultSearchRadiusKm = 50.0;
  static const List<String> nigerianStates = [
    "Abia", "Adamawa", "Akwa Ibom", "Anambra", "Bauchi", "Bayelsa",
    "Benue", "Borno", "Cross River", "Delta", "Ebonyi", "Edo",
    "Ekiti", "Enugu", "Gombe", "Imo", "Jigawa", "Kaduna", "Kano",
    "Katsina", "Kebbi", "Kogi", "Kwara", "Lagos", "Nasarawa",
    "Niger", "Ogun", "Ondo", "Osun", "Oyo", "Plateau", "Rivers",
    "Sokoto", "Taraba", "Yobe", "Zamfara", "FCT"
  ];

  // ====================== CROP CONFIGURATION DATA ======================
  static const List<String> supportedCrops = [
    "tumatir", "albasa", "gyada", "masara", "dawa",
    "wake", "barkono", "doya", "rogo"
  ];

  static const Map<String, String> _cropNamesEnglish = {
    "tumatir": "Tomatoes",
    "albasa": "Onions",
    "gyada": "Groundnuts",
    "masara": "Maize",
    "dawa": "Sorghum",
    "wake": "Cowpeas",
    "barkono": "Pepper",
    "doya": "Yam",
    "rogo": "Cassava",
  };

  static const Map<String, String> _cropNamesHausa = {
    "tumatir": "Tumatir",
    "albasa": "Albasa",
    "gyada": "Gyada",
    "masara": "Masara",
    "dawa": "Dawa",
    "wake": "Wake",
    "barkono": "Barkono",
    "doya": "Doya",
    "rogo": "Rogo",
  };

  // Automated Emoji Map for Smart Asset Fallbacks (Blueprint spec)
  static const Map<String, String> cropEmojis = {
    "tumatir": "🍅",
    "albasa": "🧅",
    "gyada": "🥜",
    "masara": "🌽",
    "dawa": "🌾",
    "wake": "🫘",
    "barkono": "🌶️",
    "doya": "🍠",
    "rogo": "🥔",
  };

  // ====================== IMAGE ASSETS ======================
  static const String imagesPath = "assets/images/";
  static const String logoPath = "${imagesPath}logo.png";
  static const String splashBgPath = "${imagesPath}splash_bg.png";

  // ====================== APP BEHAVIOR ======================
  static const bool enableDebugMode = true;
  static const bool forceOfflineMode = false;

  // ====================== PAGINATION ======================
  static const int defaultPageSize = 20;
  static const int maxPageSize = 50;

  // ====================== HELPER METHODS ======================

  /// Dynamically builds the display text label depending on language needs
  static String getCropDisplayName(String cropCode, {bool hausa = false}) {
    final key = cropCode.toLowerCase();
    if (hausa) {
      return _cropNamesHausa[key] ?? cropCode;
    }
    // Returns dual context display if standard english lookup is triggered ("Tumatir / Tomatoes")
    final enName = _cropNamesEnglish[key] ?? cropCode;
    final haName = _cropNamesHausa[key] ?? cropCode;
    return (enName == haName) ? enName : "$haName / $enName";
  }

  /// Automated mapping of crop assets based on standard file structure
  static String getCropImagePath(String cropCode) {
    return "${imagesPath}crop_${cropCode.toLowerCase()}.png";
  }

  static String getFullImagePath(String filename) {
    return "$imagesPath$filename";
  }
}