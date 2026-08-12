class AppSettings {
  const AppSettings({
    this.apiToken = '',
    this.hourlyRate = 0,
    this.currencyCode = 'CZK',
  });

  final String apiToken;
  final double hourlyRate;
  final String currencyCode;

  bool get isConfigured =>
      apiToken.trim().isNotEmpty && hourlyRate > 0;

  AppSettings copyWith({
    String? apiToken,
    double? hourlyRate,
    String? currencyCode,
  }) {
    return AppSettings(
      apiToken: apiToken ?? this.apiToken,
      hourlyRate: hourlyRate ?? this.hourlyRate,
      currencyCode: currencyCode ?? this.currencyCode,
    );
  }
}
