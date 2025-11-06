# Posts Reader App

A modern Flutter application that allows users to browse posts from JSONPlaceholder API with offline reading capabilities. Built using Clean Architecture principles with BLoC state management.

## Features

### Core Functionality
- ** Browse Posts**: View all posts from JSONPlaceholder API
- ** Save for Offline**: Bookmark posts for offline reading
- ** Offline Reading**: Access saved posts without internet connection
- ** Comments**: View comments for each post
- ** Multilingual**: Support for English and Spanish

### User Experience
- ** Modern UI**: Material Design 3 with beautiful animations
- ** Dark/Light Theme**: Automatic theme switching
- ** Pull-to-Refresh**: Refresh posts with pull gesture
- ** Badge Counters**: Visual indicators for saved posts count
- ** Bottom Navigation**: Easy navigation between sections

### Technical Features
- ** Clean Architecture**: Domain/Data/Presentation layers
- ** BLoC Pattern**: Reactive state management
- ** Local Storage**: Hive database for offline data
- ** Internationalization**: Built-in localization support
- ** Comprehensive Testing**: Unit, widget, and BLoC tests

##  Screenshots

```
┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐
│   Posts List    │  │   Post Detail   │  │  Saved Posts    │
│                 │  │                 │  │                 │
│ • Post 1        │  │ Post Title      │  │ • Saved Post 1  │
│ • Post 2        │  │ Post content... │  │ • Saved Post 2  │
│ • Post 3        │  │                 │  │ • Saved Post 3  │
│                 │  │ 💬 Comments     │  │                 │
└─────────────────┘  └─────────────────┘  └─────────────────┘
```

##  Architecture

This project follows **Clean Architecture** principles:

```
┌─────────────────────────────────────────────────────────┐
│                    Presentation Layer                   │
│  ┌──────────────┐ ┌──────────────┐ ┌──────────────────┐ │
│  │    Pages     │ │    BLoCs     │ │     Widgets      │ │
│  └──────────────┘ └──────────────┘ └──────────────────┘ │
└─────────────────────────────────────────────────────────┘
                              │
┌─────────────────────────────────────────────────────────┐
│                     Domain Layer                        │
│  ┌──────────────┐ ┌──────────────┐ ┌──────────────────┐ │
│  │   Entities   │ │  Use Cases   │ │  Repositories    │ │
│  │              │ │              │ │  (Interfaces)    │ │
│  └──────────────┘ └──────────────┘ └──────────────────┘ │
└─────────────────────────────────────────────────────────┘
                              │
┌─────────────────────────────────────────────────────────┐
│                      Data Layer                         │
│  ┌──────────────┐ ┌──────────────┐ ┌──────────────────┐ │
│  │    Models    │ │ Data Sources │ │  Repositories    │ │
│  │              │ │ (API & Local)│ │ (Implementation) │ │
│  └──────────────┘ └──────────────┘ └──────────────────┘ │
└─────────────────────────────────────────────────────────┘
```

##  Getting Started

### Prerequisites

- Flutter SDK (>=3.3.0)
- Dart SDK
- Android Studio / VS Code
- iOS Simulator / Android Emulator

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/Ekanth57/BrightHR_Test.git
   cd tech_task
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Generate localization files**
   ```bash
   flutter gen-l10n
   ```

4. **Run the app**
   ```bash
   flutter run
   ```

### Running Tests

```bash
# Run all tests
flutter test

# Run tests with coverage
flutter test --coverage

# Run specific test file
flutter test test/features/posts/presentation/pages/posts_list_page_test.dart
```

##  Dependencies

### Core Dependencies
- **flutter_bloc** (^9.1.1) - State management
- **dio** (^5.9.0) - HTTP client for API calls
- **hive_flutter** (^1.1.0) - Local database for offline storage
- **equatable** (^2.0.7) - Value equality comparison
- **fpdart** (^1.2.0) - Functional programming utilities

### UI Dependencies
- **badges** (^3.1.2) - Badge widgets for counters
- **cupertino_icons** (^1.0.2) - iOS-style icons

### Development Dependencies
- **mocktail** (^1.0.4) - Mocking framework for testing
- **bloc_test** (^10.0.0) - Testing utilities for BLoC
- **flutter_lints** (^6.0.0) - Dart linting rules

##  Project Structure

```
lib/
├── main.dart                          # App entry point
├── core/                              # Core utilities
│   ├── error/                         # Error handling
│   ├── localization/                  # i18n setup
│   ├── theme/                         # App theming
│   └── usecase/                       # Base use case classes
├── features/posts/                    # Posts feature
│   ├── data/                          # Data layer
│   │   ├── datasources/               # API & Local data sources
│   │   ├── models/                    # Data models
│   │   └── repositories/              # Repository implementations
│   ├── domain/                        # Domain layer
│   │   ├── entities/                  # Business entities
│   │   ├── repositories/              # Repository interfaces
│   │   └── usecases/                  # Business logic
│   └── presentation/                  # Presentation layer
│       ├── blocs/                     # State management
│       └── pages/                     # UI screens
├── generated/l10n/                    # Generated localization files
└── l10n/                              # Localization source files
```

##  Testing

The project includes comprehensive test coverage:

- **Unit Tests**: Domain layer (entities, use cases, repositories)
- **Widget Tests**: UI components and pages
- **BLoC Tests**: State management logic
- **Integration Tests**: End-to-end user flows

### Test Coverage Areas
-  Posts loading and display
-  Save/unsave functionality
-  Offline storage operations
-  Comments loading
-  Navigation flows
-  Error handling
-  Localization

##  Localization

The app supports multiple languages:

- **English** (Default)
- **Spanish**

To add new languages:
1. Create a new ARB file in `lib/l10n/`
2. Add translations for all keys
3. Run `flutter gen-l10n`

##  Offline Functionality - **NO INTERNET REQUIRED**

###  **Complete Offline Experience**
Once you save a post, it's **100% available offline**. No internet connection needed!

### How it works:
1. **Online**: Browse posts from JSONPlaceholder API
2. **Save**: Tap the bookmark icon → **Post saved to device storage**
3. **Offline**: Access "Saved Posts" tab → **Read without internet**
4. **Persistent**: Saved posts **remain forever** until manually removed

###  Technical Implementation:
- **Hive Database**: Local NoSQL database on your device
- **Complete Data Storage**: Full post content (title, body, metadata) saved locally
- **Zero Network Dependency**: Saved posts work in airplane mode
- **Device Storage**: Uses your device's internal storage (not cloud)
- **Instant Access**: No loading time for saved posts

###  **What's Saved Offline:**
-  Complete post title and content
-  Post metadata (author, ID, etc.)
-  Bookmark status across app restarts
-  Available in airplane mode
-  Works without mobile data or WiFi

##  Performance

- **Fast Loading**: Efficient data fetching with caching
- **Smooth Animations**: 60fps UI transitions
- **Memory Efficient**: Optimized for low-memory devices
- **Battery Friendly**: Minimal background processing

##  Configuration

### API Endpoints
The app uses JSONPlaceholder API:
- Posts: `https://jsonplaceholder.typicode.com/posts`
- Comments: `https://jsonplaceholder.typicode.com/posts/{id}/comments`

### Local Storage (Offline Data)
- **Database**: Hive NoSQL database for complete offline storage
- **Location**: Device's secure application documents directory
- **Data Stored**: Complete post content, metadata, and user preferences
- **Persistence**: Data survives app updates and device restarts
- **No Cloud Dependency**: Everything stored locally on your device
- **Encryption**: Optional encryption support available for sensitive data

##  Troubleshooting

### Common Issues

1. **Build Issues**
   ```bash
   flutter clean
   flutter pub get
   flutter pub run build_runner build
   ```

2. **Localization Not Working**
   ```bash
   flutter gen-l10n
   ```

3. **Tests Failing**
   ```bash
   flutter test --reporter=expanded
   ```

##  Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

##  License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Author

**Ekanth** - [GitHub Profile](https://github.com/Ekanth57)

##  Acknowledgments

- [JSONPlaceholder](https://jsonplaceholder.typicode.com/) for providing the API
- [Flutter Team](https://flutter.dev/) for the amazing framework
- [BLoC Library](https://bloclibrary.dev/) for state management patterns
