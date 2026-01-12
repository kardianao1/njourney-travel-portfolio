# OnJourney Mobile

A Flutter mobile application built with GetX for state management, routing, and dependency injection. This project follows clean architecture principles and implements modern Flutter best practices.

## 🚀 Features

- **GetX State Management**: Reactive programming with minimal boilerplate
- **Clean Architecture**: Separation of concerns across data, domain, and presentation layers
- **Dependency Injection**: Automatic DI with GetX bindings
- **Routing**: Built-in navigation system
- **Material 3 Design**: Modern UI components
- **Error Handling**: Comprehensive error management
- **Loading States**: User feedback during async operations

## 📱 Demo

The app includes a counter example demonstrating:
- Reactive state management
- Async operations with loading states
- Error handling with snackbars
- Clean architecture implementation

## 🏗️ Architecture

```
lib/
├── main.dart                    # App entry point
├── routes/                      # Navigation configuration
├── bindings/                    # Dependency injection
├── core/                        # Shared utilities
│   ├── constants/
│   ├── theme/
│   ├── utils/
│   └── widgets/
└── features/                    # Feature modules
    └── home/
        ├── data/                # Data layer
        │   ├── models/
        │   └── repositories/
        ├── domain/              # Business logic
        │   ├── entities/
        │   ├── repositories/
        │   └── usecases/
        └── presentation/         # UI layer
            ├── controllers/
            ├── pages/
            └── widgets/
```

## 🛠️ Tech Stack

- **Flutter**: 3.x with Material 3
- **GetX**: State management, routing, and DI
- **Clean Architecture**: SOLID principles
- **Reactive Programming**: Observable state management

## 📦 Dependencies

- `get: ^4.6.6` - State management, routing, and dependency injection
- `cupertino_icons: ^1.0.8` - iOS-style icons

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (3.9.2 or higher)
- Dart SDK
- Android Studio / VS Code
- iOS Simulator / Android Emulator

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd onjourney-mobile-v3/onjourney_mobile
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

## 🧪 Testing

Run tests with:
```bash
# Unit tests
flutter test

# Integration tests
flutter test integration_test/
```

## 📚 Documentation

- [GetX Implementation Guide](../docs/getx-implementation.md) - Comprehensive GetX setup and usage
- [Flutter Documentation](https://docs.flutter.dev/)
- [GetX Documentation](https://github.com/jonataslaw/getx)

## 🎯 Key Concepts

### State Management
```dart
// Reactive state
final Rx<Counter> _counter = const Counter(value: 0).obs;

// Update UI
GetBuilder<HomeController>(
  builder: (controller) => Text('${controller.counter.value}'),
)
```

### Dependency Injection
```dart
// Automatic injection
Get.lazyPut<HomeController>(() => HomeController());

// Manual injection
Get.put(HomeController());
```

### Routing
```dart
// Define routes
GetPage(name: '/home', page: () => const HomePage());

// Navigate
Get.toNamed('/home');
```

## 🔧 Development

### Code Style
- Follow Flutter best practices
- Use proper naming conventions
- Keep functions under 15 lines
- Implement proper error handling

### Project Structure
- Feature-based organization
- Clean architecture layers
- Separation of concerns
- Testable components

## 📱 Platform Support

- ✅ Android
- ✅ iOS
- ✅ Web
- ✅ macOS
- ✅ Windows
- ✅ Linux

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Follow the coding guidelines
4. Add tests for new features
5. Submit a pull request


## 🆘 Support

For support and questions:
- Check the [documentation](../docs/)
- Review [Flutter documentation](https://docs.flutter.dev/)
- Read [GetX documentation](https://github.com/jonataslaw/getx)

---

**Happy Coding! 🎉**
