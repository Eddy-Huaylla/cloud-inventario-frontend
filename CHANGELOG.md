# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.1.5] - 2026-11-07

### Changed
- Modernize the authentication loading state in `Login` (`lib/views/login.dart`) with an `AnimatedSwitcher` button transition and a glassmorphic (`BackdropFilter`) loading overlay card aligned with `AppColors` and `AppTextStyles`.

## [0.1.4] - 2026-11-06

### Fixed
- Add `INTERNET` and `ACCESS_NETWORK_STATE` permissions to `AndroidManifest.xml` to allow network connectivity in release APK builds.
- Add `RECORD_AUDIO` permission to `AndroidManifest.xml` for speech-to-text functionality.
- Enable `usesCleartextTraffic` in Android application configuration.

## [0.1.3] - 2026-11-06

### Added
- Centralized `AppConfig` supporting compile-time backend URL overrides (`--dart-define=API_URL=...`).
- Automated GitHub Actions workflow to build and attach Android APK (`app-release.apk`) and Windows Desktop (`inventario-windows-x64.zip`) to GitHub Releases.
- Multi-platform build targets in `Makefile` (`make build`, `make build-apk`, `make build-windows`).
- Detailed build and configuration documentation in `README.md` and `docs/DEVELOPMENT.md`.

### Changed
- Refactored all HTTP services (`LoginService`, `ComboService`, `ProductoService`, `InventarioService`) to consume `AppConfig.baseUrl`.
- Moved `http` package to runtime `dependencies` in `pubspec.yaml`.

## [0.1.2] - 2026-11-06

### Fixed
- Authenticate Azure Storage static website upload directly via connection string instead of Service Principal login.

## [0.1.0] - 2026-11-06

### Added
- Initial release of the UPN Inventario client application built with Flutter 3.x and Dart 3.x.
- MVVM architecture pattern implemented with `ChangeNotifier` separating Views, ViewModels, Services, and Models.
- User authentication screen (`LoginView` / `LoginViewModel`) with credentials validation against the REST API.
- Inventory entry workflow (`IngresoView`) with manual input and Spanish voice recognition (`speech_to_text`).
- Inventory exit workflow (`SalidaView`) with available stock validation and voice input support.
- Inventory movement history screen (`MovimientosView`) with combinable product and user filters.
- Real-time product search view (`BuscarView`) supporting text filtering and voice commands.
- Product creation screen (`NuevoProductoView`) with dynamic loading of unit and area catalogs.
- REST API service integration clients for authentication, combos, products, and inventory endpoints.
- Consistent UI design system using Material Design 3 (`AppColors`, `AppTextStyles`, `AppTheme`).
- Dev Container environment with Flutter SDK, Android tooling, and Makefile task runner.
- Continuous deployment workflow targeting Azure Storage Account static website (`$web`).
