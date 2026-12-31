class AppConfig {
  const AppConfig._();

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api-booth.prithalize.my.id',
  );

  static const String publicResultBaseUrl = String.fromEnvironment(
    'PUBLIC_RESULT_BASE_URL',
    defaultValue: 'https://prithalize.my.id',
  );

  static const bool demoLogAi = bool.fromEnvironment('DEMO_LOG_AI');

  static const bool demoPaket = bool.fromEnvironment('DEMO_PAKET');
}
