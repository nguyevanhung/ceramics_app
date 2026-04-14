# Ceramics Shop Management App

A Flutter mobile application for managing ceramics shop products, orders, and statistics with API integration.

## Project Structure

```
lib/
├── config/              # Configuration & Constants
│   ├── app_config.dart  # API and app configuration
│   └── constants.dart   # App-wide constants (strings, dimensions, formats)
├── models/              # Data Models
│   └── response_model.dart  # API response wrappers
├── services/            # API & Business Logic
│   └── dio_client.dart  # HTTP client with JWT support
├── views/               # UI Screens
├── widgets/             # Reusable Widgets
├── providers/           # State Management (Provider)
├── utils/               # Utility Functions
│   └── logger.dart      # App logger
└── main.dart            # Entry Point
```

## Features (Planned)

### Stage 1: Setup & Architecture ✅
- [x] Project structure with Clean Architecture
- [x] Dependencies configuration
- [x] API client setup (Dio)
- [x] App configuration & constants
- [x] JWT token management
- [x] Global error handling

### Stage 2: Data Layer & API Integration (In Progress)
- [ ] Data models (Product, Order, Customer, etc.)
- [ ] API services for each module
- [ ] JSON mapping

### Stage 3: Product Management Screen
- [ ] Product list UI
- [ ] Add/Edit/Delete product
- [ ] Product filtering & search

### Stage 4: Order & Report Screens
- [ ] Order creation screen
- [ ] Statistics & charts
- [ ] Revenue reports

### Stage 5: Polish & Error Handling
- [ ] Error handling & user feedback
- [ ] Caching mechanism
- [ ] Final testing & optimization

## API Configuration

**Base URL:** `http://interview.geneat.pro`

Edit `lib/config/app_config.dart` to change API settings:

```dart
static const String apiBaseUrl = 'http://interview.geneat.pro';
static const String apiVersion = 'v1';
```

## Dependencies

### Main Packages

| Package | Version | Purpose |
|---------|---------|---------|
| `dio` | ^5.4.0 | HTTP client with interceptors |
| `provider` | ^6.1.0 | State management |
| `fl_chart` | ^0.68.0 | Charts & graphs |
| `intl` | ^0.19.0 | Date & number formatting |
| `flutter_secure_storage` | ^9.2.0 | Secure JWT storage |
| `rxdart` | ^0.27.7 | Reactive programming |

### Development

```bash
flutter pub get
```

## Getting Started

### Prerequisites

- Flutter SDK >= 3.8.1
- Dart SDK >= 3.8.1

### Setup

1. Clone the repository
   ```bash
   git clone <repo-url>
   cd ceramics_app
   ```

2. Install dependencies
   ```bash
   flutter pub get
   ```

3. Run the app
   ```bash
   flutter run
   ```

## Architecture

This project follows **Clean Architecture** with the following layers:

- **Presentation Layer** (views, widgets)
- **Domain Layer** (models, business logic)
- **Data Layer** (services, API clients)

### State Management

**Provider** is used for state management to handle:
- Authentication state
- Product list state
- Order management state
- Loading/Error states

## API Integration

All API calls are handled through `DioClient` with:

- ✅ Automatic JWT token injection
- ✅ Global error handling
- ✅ Request/Response logging
- ✅ Timeout management
- ✅ Retry mechanisms

## Git Workflow

This project uses **Feature Branch Workflow**:

```
main (production-ready)
└── develop
    ├── feat/setup-project-structure ✅ (Stage 1)
    ├── feat/api-integration (Stage 2)
    ├── feat/screen-product-list (Stage 3)
    ├── feat/screen-order-and-report (Stage 4)
    └── feat/error-handling-and-caching (Stage 5)
```

## Screenshots

(To be added in later stages)

## Testing

```bash
# Run unit tests
flutter test

# Run with coverage
flutter test --coverage
```

## Contributing

1. Create a feature branch from `develop`
2. Make commits with clear messages
3. Submit PR to `develop`
4. After review, merge to `main`

## Version History

- **v1.0.0** - Initial setup with project structure

## License

Proprietary - Interview Project

## Author

Flutter Developer Candidate

---

**Last Updated:** April 14, 2026  
**Status:** Stage 1 Complete - Setup & Architecture ✅
