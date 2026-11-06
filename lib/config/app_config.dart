/// Centralized configuration for the UPN Inventario client application.
///
/// Follows Google Flutter's recommended `--dart-define` pattern:
/// - By default (without flags): points to local development `http://localhost:5000/api`.
/// - In CI/CD or production: pass `--dart-define=API_URL=https://tu-api.azurewebsites.net/api`.
class AppConfig {
  static const String baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://localhost:5000/api',
  );
}
