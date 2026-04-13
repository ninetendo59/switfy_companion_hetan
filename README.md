# Swifty Companion

> A mobile companion application for the 42 School intranet, built with Flutter

**Author:** hetan  
**Project:** Mobile Initiation - Swifty Companion  

---

## Table of Contents

- [About](#about)
- [Features](#features)
- [Prerequisites](#prerequisites)
- [Installation](#installation)
- [Configuration](#configuration)
- [Usage](#usage)
- [Project Structure](#project-structure)
- [Technologies](#technologies)
- [Resources](#resources)

---

## About

Swifty Companion is a Flutter mobile application that serves as a companion to the 42 School intranet. It provides 42 students with quick and intuitive access to their cursus information, project progress, skill development, and academic statistics directly from their mobile device.

The application integrates seamlessly with the official 42 API using secure OAuth2 authentication, displaying personalized data including:
- **Cursus Level** and progression
- **Wallet** and evaluation points
- **Active Projects** with detailed filtering (exams, piscine projects, ranked projects, etc.)
- **Skills Visualization** with radar chart analytics
- **User Profile** with location and contact information

This project is part of the 42 School's Mobile Initiation curriculum, demonstrating proficiency in cross-platform mobile development, REST API integration, secure OAuth2 authentication, and responsive UI design across iOS, Android, macOS, Windows, and Web platforms.

---

## Features

- **Secure OAuth2 Login**: Industry-standard authentication with the official 42 API
- **Personal Dashboard**: 
  - User profile with avatar, login, and contact information
  - Current cursus level and progression
  - Wallet balance and evaluation points
  - Location availability
- **Projects Management**:
  - Comprehensive project listing with real-time API data
  - Advanced filtering (Piscine exams, C Pool, Ranked exams, Finished/Active Cursus projects)
  - Search functionality by project name
  - Status tracking (in progress, finished, validated)
- **Skills Analytics**:
  - Interactive radar chart visualization
  - Skill levels and progression tracking
  - Responsive skill modal display
- **Token Management**:
  - Automatic token refresh with expiration monitoring
  - Secure token storage using `flutter_secure_storage`
  - Session timeout handling with auto-logout
- **Platform Support**: Seamless experience across iOS, Android, macOS, Windows, and Web
- **Dark Theme**: Modern Material Design 3 dark theme interface optimized for readability

---

## Prerequisites

Before you can run this project, ensure you have the following installed:

- **Flutter**: Version ^3.11.1
- **Dart**: Included with Flutter
- **Git**: For version control
- **macOS/iOS Development**:
  - Xcode 26.3 (for iOS development)
  - CocoaPods
- **Android Development**:
  - Android Studio
  - Android SDK 30+
  - Gradle

### 42 API Credentials

You'll need to register an OAuth2 application at the [42 API Portal](https://api.intra.42.fr/oauth/applications):
- **Client ID**: Your application's client ID
- **Client Secret**: Your application's client secret
- **Redirect URI**: Configure according to your platform requirements

### Environment Configuration

Create a `.env` file in the project root with the following variables:
```env
CLIENT_ID=your_client_id_here
CLIENT_SECRET=your_client_secret_here
REDIRECT_URI=hetanswift://callback
TOKEN_EXPIRATION_MINUTES=10
```

- **TOKEN_EXPIRATION_MINUTES**: Sets how long (in minutes) before a JWT token automatically expires and forces a re-login. Default is 1 minute (matching the 42 API token lifetime). Adjust this value as needed for your use case.

---

## Installation

### 1. Install Tools & Clone repository
- Flutter: https://docs.flutter.dev/install
- Android Studio (For Android)
- xcode, cocoapods is installed (only for mac)

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Configure Environment Variables

Create a `.env` file in the project root with your 42 API OAuth2 credentials:

```env
CLIENT_ID=your_client_id_here
CLIENT_SECRET=your_client_secret_here
REDIRECT_URI=hetanswift://callback
TOKEN_EXPIRATION_MINUTES=10
```

**How to obtain these credentials:**
1. Log in to your 42 intranet
2. Navigate to [API Applications](https://api.intra.42.fr/oauth/applications)
3. Create a new OAuth application
4. Register the appropriate redirect URIs for your target platforms:
   - **Mobile (iOS/Android/macOS)**: `my42app://callback`
   - **Web**: `http://localhost:8888/auth/callback` (development)
5. Copy your Client ID and Client Secret to the `.env` file

⚠️ **IMPORTANT**: Never commit the `.env` file to version control. Add it to `.gitignore`

### 4. Run the Application

```bash
# iOS (requires Xcode)
flutter run -d ios

# Android (requires Android Studio/Emulator)
flutter run -d android

# macOS
flutter run -d macos
```

---

## Configuration

### Environment Setup

The application uses `flutter_dotenv` to securely manage environment variables. The `.env` file is loaded when the app starts in [main.dart](lib/main.dart):

```dart
void main() async {
  await dotenv.load(fileName: ".env");
  runApp(MyApp());
}
```

### OAuth2 Redirect URIs

When registering your 42 OAuth application, configure these redirect URIs based on your target platforms:

| Platform | Redirect URI |
|----------|-------------|
| iOS/Android/macOS | `hetanswift://callback` |
| Web (Development) | `http://localhost:8888/auth/callback` |
| Windows (Development) | `http://localhost:8888/auth/callback` |

Only register the URIs for the platforms you're targeting to minimize security surface.

### Token Storage & Security

- **Access tokens** stored securely using [flutter_secure_storage](https://pub.dev/packages/flutter_secure_storage)
- **Refresh tokens** managed automatically with expiration monitoring
- Tokens are cleared on logout
- Session times out automatically if tokens expire

---

## Usage

### Authentication Flow

1. **Launch** the application
2. Tap **"Connect via 42"** on the login screen
3. A web browser window opens to authenticate with your 42 intranet account
4. **Authorize** the application to access your account data
5. You are automatically redirected back to the app
6. **Dashboard** loads with your personal 42 cursus information

### Dashboard Navigation

**Profile Section:**
- View your avatar, login, and display name
- Check your current cursus level
- Monitor wallet balance (₳) and evaluation points
- See your campus location

**Projects Tab:**
- Browse all your 42 projects
- Use filters to organize projects:
  - **C Piscine/Pool Exams**: Piscine exam projects
  - **Ranked Exams**: Ranked project exams
  - **Finished (Piscine)**: Completed C Piscine/Pool projects
  - **Finished (Cursus)**: Completed main cursus projects
  - **Active (Cursus)**: In-progress main cursus projects
- Search projects by name
- View project status and validation state

**Skills Modal:**
- Interactive radar chart showing all skill levels
- Visual skill progression across multiple axes
- Detailed list view of individual skill levels
- Tap to open/close the skills visualization

### Session Management
- Your session is secured with OAuth2 tokens
- Tokens are automatically refreshed before expiration
- You will be logged out if your token expires
- Tap the logout button (top-right) to manually sign out

---

## Project Structure

```
lib/
├── main.dart                 # Application entry point
└── src/
    ├── app.dart             # App configuration and theme
    ├── services/
    │   └── auth_service.dart    # OAuth2 authentication logic
    └── views/
        ├── splash_screen.dart   # Initial loading screen
        ├── login_screen.dart    # Authentication UI
        ├── dashboard_screen.dart # Main dashboard
        ├── projects_screen.dart # Projects listing
        └── skills_modal.dart    # Skills display modal
```

---

## Technologies

### Framework & Language
- **Flutter** (^3.11.1) - Cross-platform mobile framework
- **Dart** - Programming language

### Core Dependencies
- **flutter_dotenv** (^6.0.0) - Environment variable management
- **http** (^1.6.0) - HTTP client for API requests
- **flutter_web_auth_2** (^5.0.1) - OAuth2 authentication
- **flutter_secure_storage** (^10.0.0) - Secure credential storage
- **shared_preferences** (^2.5.4) - Local preferences storage
- **path_provider** (^2.1.5) - File system path management
- **fl_chart** (^1.2.0) - Data visualization and charts
- **cupertino_icons** (^1.0.8) - iOS-style icons

### Development
- **flutter_test** - Flutter testing framework
- **flutter_lints** - Dart code linting

---

## Resources

- [42 School Main Website](https://42.fr)
- [42 API Documentation](https://api.intra.42.fr)
- [42 API OAuth Applications](https://api.intra.42.fr/oauth/applications)
- [Flutter Documentation](https://flutter.dev/docs)
- [Dart Language Guide](https://dart.dev/guides)
- [Material Design 3](https://m3.material.io)
- [OAuth 2.0 Specification](https://tools.ietf.org/html/rfc6749)

---

## Troubleshooting

### Login Issues

**Problem**: "Token not found after login" error
- **Solution**: Try logging in again. The app retries token retrieval up to 3 times with delays to account for storage latency.

**Problem**: "401 Unauthorized" when exchanging authorization code
- **Solution**: Verify that your `CLIENT_ID` and `CLIENT_SECRET` in the `.env` file match exactly with your registered 42 OAuth application.

**Problem**: Redirect not working properly
- **Solution**: Ensure your redirect URI in the `.env` file (`my42app://callback`) matches exactly with the URIs registered in your 42 API application settings.

### Data Loading Issues

**Problem**: "Failed to load data (Error 401)"
- **Solution**: Your access token has expired. Log out and log back in to refresh your session.

**Problem**: Profile data showing as "Hidden" or "Unavailable"
- **Solution**: This may be due to privacy settings in your 42 profile. Check your 42 intranet privacy configuration.

### Platform-Specific Issues

**iOS**:
- Requires Xcode 14.0+ and CocoaPods
- May need to run `cd ios && pod install` if dependency issues occur

**Android**:
- Requires Android SDK 21+ and an emulator or physical device
- If building fails, try `flutter clean` and `flutter pub get` again

---

## Notes

- **Security**: Never commit the `.env` file or share your `CLIENT_SECRET`
- **Flutter Version**: This project requires Flutter 3.11.1+
- **Best Practices**: Always use `flutter_secure_storage` for sensitive tokens in production
- **API Privacy**: Respect 42 students' privacy settings; the API respects user privacy configurations
- **Rate Limiting**: Be mindful of 42 API rate limits when implementing caching strategies

---

## License

This project is part of the 42 School curriculum.

---

**Last Updated:** April 2026  
**Contact:** hetan@student.42kl.edu.my
