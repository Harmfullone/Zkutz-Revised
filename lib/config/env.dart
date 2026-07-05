class Environment {
  // Base URLs for different authentication requirements
  static const String baseUrl =
      'https://api.zkutz.com/api'; // For authenticated requests
  static const String baseUrlNoAuth =
      'https://api.zkutz.com'; // For non-authenticated requests

  // You can add different environments
  static const String development = 'development';
  static const String staging = 'staging';
  static const String production = 'production';

  static const String currentEnvironment = development;

  static bool get isDevelopment => currentEnvironment == development;
  static bool get isStaging => currentEnvironment == staging;
  static bool get isProduction => currentEnvironment == production;
}
