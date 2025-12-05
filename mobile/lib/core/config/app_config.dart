class AppConfig {
  // Supabase Configuration
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://cgmegogqrnodygkqrunm.supabase.co',
  );
  
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImNnbWVnb2dxcm5vZHlna3FydW5tIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjQ4Njk5MDksImV4cCI6MjA4MDQ0NTkwOX0.9Dd3_-zu-50J_AfZkZn4kAedanOHxiNAM-r4uhxH8lw',
  );
  
  // Firebase Configuration
  // TODO: Replace with your Firebase project configuration
  static const String firebaseProjectId = String.fromEnvironment(
    'FIREBASE_PROJECT_ID',
    defaultValue: 'your-firebase-project-id',
  );
  
  // Google AI Studio Configuration
  static const String googleAiApiKey = String.fromEnvironment(
    'GOOGLE_AI_API_KEY',
    defaultValue: 'your-google-ai-api-key',
  );
  
  static const String googleAiModel = 'gemini-pro';
  
  // QR Code Configuration
  static const int qrCodeExpiryHours = 24;
  
  // App Configuration
  static const String appName = 'Digital Lab Inventory';
  static const String appVersion = '1.0.0';
  
  // API Configuration
  static const Duration apiTimeout = Duration(seconds: 30);
  static const int maxRetryAttempts = 3;
  
  // Offline Configuration
  static const Duration syncInterval = Duration(minutes: 5);
  static const int maxOfflineQueueSize = 100;
  
  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;
  
  // File Upload
  static const int maxFileSize = 10 * 1024 * 1024; // 10MB
  static const List<String> allowedImageTypes = ['image/jpeg', 'image/png', 'image/webp'];
  static const List<String> allowedDocumentTypes = ['application/pdf'];
  
  // Security
  static const int sessionTimeoutMinutes = 30;
  static const bool enableBiometricAuth = true;
  
  // Feature Flags
  static const bool enableNfc = true;
  static const bool enableBluetooth = true;
  static const bool enableGeoFencing = true;
  static const bool enableAiFeatures = true;
  
  // Environment
  static const String environment = String.fromEnvironment(
    'ENVIRONMENT',
    defaultValue: 'development',
  );
  
  static bool get isProduction => environment == 'production';
  static bool get isDevelopment => environment == 'development';
}

