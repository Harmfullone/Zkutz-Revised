class Environment {
  // TODO: Replace with your actual API base URL
  // static const String baseUrl = 'http://api.zkutz.com';
  static const String baseUrl = 'https://api.zkutz.com';

  // You can add different environments
  static const String development = 'development';
  static const String staging = 'staging';
  static const String production = 'production';

  static const String currentEnvironment = development;

  static bool get isDevelopment => currentEnvironment == development;
  static bool get isStaging => currentEnvironment == staging;
  static bool get isProduction => currentEnvironment == production;
}
