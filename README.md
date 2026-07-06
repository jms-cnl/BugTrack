# BugTrack

<p align="center">
  <strong>A modern cross-platform bug tracking application built with Flutter.</strong><br>
  Designed for efficiently managing software issues through a clean, responsive desktop interface.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white" alt="Flutter">
  <img src="https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white" alt="Dart">
  <img src="https://img.shields.io/badge/SQLite-Database-003B57?logo=sqlite&logoColor=white" alt="SQLite">
  <img src="https://img.shields.io/badge/Platform-Windows%20%7C%20Android-success" alt="Platform">
</p>

---

## 📖 Overview

BugTrack is a Flutter-based desktop application that streamlines bug reporting and issue management. It enables developers and QA teams to create, organize, monitor, and analyze software defects through a clean, responsive interface backed by a local SQLite database.

## ✨ Features

- 📊 Dashboard with real-time bug metrics
- 🐞 Create, edit, update, and delete bug reports
- 🔍 Search and filter bugs
- 📈 Reports and analytics
- 📝 Activity log tracking
- 📄 Export reports to CSV
- 💾 SQLite local database
- 🌙 Light & Dark Mode
- 🖥️ Responsive desktop interface

---

## 📸 Screenshots

### Dashboard

![Dashboard](assets/dashboard.png)

### Bug List

![Bug List](assets/bug-list.png)

### Reports

![Reports](assets/reports.png)

### Settings

![Settings](assets/settings.png)

---

## 🛠 Tech Stack

| Technology | Purpose |
|------------|---------|
| Flutter | Cross-platform UI |
| Dart | Programming Language |
| SQLite | Local Database |
| Provider | State Management |
| Material Design | UI Components |

---

## 📁 Project Structure

```text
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

---

## 🚀 Getting Started

### Prerequisites

- Flutter SDK 3.44+
- Dart SDK
- Visual Studio (Desktop Development with C++)
- Android Studio (optional)

### Installation

```bash
git clone https://github.com/jms-cnl/BugTrack.git
cd BugTrack
flutter pub get
flutter run
```

### Build

```bash
flutter build windows
```

or

```bash
flutter build apk
```

---

## 🗺️ Roadmap

- Authentication & User Roles
- Screenshot Attachments
- Advanced Charts & Analytics
- Notifications
- Cloud Synchronization

---

## 📄 License

This project is released for educational and portfolio purposes.

---

<p align="center">
Made with ❤️ using Flutter
</p>