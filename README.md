# BugTrack

BugTrack is a cross-platform bug and issue tracking application built
with Flutter. It provides a clean, modern interface for recording,
managing, and monitoring software defects throughout their lifecycle.

## Features

-   📊 Dashboard with bug statistics and recent activity
-   🐞 Bug management (Create, View, Edit, Delete)
-   📈 Reports and analytics
-   🌙 Light and Dark mode
-   💾 Local SQLite database
-   📄 CSV export
-   📝 Activity logging
-   🖥️ Responsive layout for Windows and desktop devices

## Tech Stack

-   Flutter
-   Dart
-   SQLite
-   Provider (State Management)

## Project Structure

``` text
lib/
├── database/
├── models/
├── providers/
├── screens/
├── services/
├── theme/
├── utils/
└── widgets/
```

## Getting Started

### Prerequisites

-   Flutter SDK 3.44 or later
-   Dart SDK
-   Visual Studio (Windows Desktop Development)
-   Android Studio (optional for Android)

### Installation

``` bash
git clone <repository-url>
cd BugTrack
flutter pub get
flutter run
```

## Build

``` bash
flutter build windows
```

or

``` bash
flutter build apk
```

## License

This project is intended for educational and portfolio purposes.
