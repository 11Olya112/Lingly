# Lingly

A real-time messenger for iOS, built with SwiftUI and Firebase.

## Features

- Sign up, log in and log out with email and password
- One-to-one text chats that update in real time
- Chat list with the last message and its time
- "Active now" row that shows which users are online
- Profile photo picked from the photo library
- Light and dark theme, saved between launches

The interface is in Ukrainian.

## Tech stack

- Swift, SwiftUI
- MVVM
- async/await and Combine
- Firebase Authentication
- Cloud Firestore with snapshot listeners
- PhotosUI
- Swift Package Manager

## Project structure

```text
Messenger/
├── App/          App entry point and Firebase setup
├── Core/         Features: authentication, inbox, chat, new message, active now, profile, theme
├── Model/        User and Message
├── Routing/      Navigation routes
├── Service/      Loading users from Firestore
├── Extensions/   Date formatting
└── Utils/        Firestore collection references
```

Most features keep their views, view models and services in separate folders.

## Getting started

Requirements: iOS 18.1 or later, and a version of Xcode that supports it.

1. Clone the repository:

   ```bash
   git clone https://github.com/11Olya112/Lingly.git
   ```

2. Create a Firebase project and add an iOS app to it. Use your own bundle identifier in both Firebase and Xcode.
3. Turn on Email/Password sign-in in Firebase Authentication and create a Cloud Firestore database. Set security rules that allow access only to signed-in users.
4. Replace `Messenger/GoogleService-Info.plist` with the file from your Firebase project.
5. Open `Messenger.xcodeproj`, wait for Xcode to load the packages, and run the app.
