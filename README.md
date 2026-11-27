# swifty-companion
This project aims to make you familiar with :
* mobile programming language (Dart).
* Any IDE of your choice (Android Studio).
* Mobile Frameworks (Flutter).
* 42 API.

###
Run flutter run -d [platform] --dart-define-from-file=config/dev.json
- Android platform: android
- Web platform: web-server
- Linux platform: linux

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

Senza #, ricaricare /profile/marvin chiede quel path al server. Il server deve quindi rispondere con index.html a qualsiasi path che non sia un file:
- flutter run lo fa già;
- python -m http.server no: darebbe 404 del server;
- hosting: Firebase, Netlify, nginx, ecc. hanno tutti un'opzione per questo ("SPA fallback" o try_files ... /index.html).