# TaskFlow - Todo Management Application

A modern, feature-rich Flutter mobile application for managing tasks with offline support, real-time synchronization, and beautiful UI/UX.

## 🎯 Overview

TaskFlow is a production-ready todo management app built with Flutter, demonstrating professional mobile development practices including:

- **BLoC Architecture Pattern** - Clean, scalable state management
- **RESTful API Integration** - Seamless backend communication
- **Offline-First Approach** - Full offline functionality with sync
- **Optimistic Updates** - Immediate UI feedback
- **Centralized Configuration** - Colors, strings, and constants in one place
- **Comprehensive Error Handling** - Graceful failure recovery
- **Advanced Logging** - Debug-friendly log service

## ✨ Features

### Core Functionality
- ✅ **Task Management** - Create, read, update, and delete tasks
- ✅ **Task Filtering** - View all, pending, or completed tasks
- ✅ **Search Functionality** - Real-time task search with filtering
- ✅ **Pull-to-Refresh** - Manual sync with automatic retry logic
- ✅ **Task Completion** - Toggle task status with visual feedback

### Offline Support
- 🔄 **Local Caching** - Hive database for persistent storage
- 📱 **Offline Mode** - Full functionality without internet connection
- 🔁 **Auto-Sync** - Automatic synchronization when connection restored
- ⏳ **Pending Operations Queue** - Track changes while offline
- 🏷️ **Status Badges** - Visual indicators for local and pending items

### Authentication
- 🔐 **Mock Authentication** - Demo login with hardcoded credentials
- 💾 **Session Persistence** - Login state preserved across app restarts
- 👤 **User Management** - Per-user task filtering

### UI/UX
- 🎨 **Modern Design** - Material Design 3 with custom theme
- 🎭 **Smooth Animations** - Delightful transitions and interactions
- 📊 **Progress Tracking** - Visual statistics and progress indicators
- 🌐 **Responsive Layout** - Optimized for all screen sizes
- ⚡ **Loading States** - Shimmer loading animation for better UX

### Developer Features
- 🔍 **Structured Logging** - Tagged, level-based logging system
- 🧪 **Error Recovery** - Graceful error handling with user feedback
- ⚙️ **Retry Logic** - Exponential backoff for failed requests
- 📦 **Pagination Support** - API pagination implementation
- 🎯 **Type Safety** - Full null safety with Dart

## Quick Commands
- Install deps → `flutter pub get`
- Generate Hive adapters → `flutter packages pub run build_runner build`
- Run app → `flutter run`
- Run tests → `flutter test`

## Screenshots
![Screenshot 1](docs/img1.jpg)
![Screenshot 2](docs/img2.jpg)
![Screenshot 3](docs/img3.jpg)
![Screenshot 4](docs/img4.jpg)
![Screenshot 5](docs/img5.jpg)
![Screenshot 6](docs/img6.jpg)
![Screenshot 7](docs/img7.jpg)
![Screenshot 8](docs/img8.jpg)
![Screenshot 9](docs/img9.jpg)
![Screenshot 10](docs/img10.jpg)

## 🎥 Demo
[Watch Demo Video](docs/demo_video.gif)

## 📦 Download APK
[⬇️ Download APK](docs/app-release.apk)
```
