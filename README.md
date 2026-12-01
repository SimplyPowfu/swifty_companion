*This project has been created as part of the 42 curriculum by ecarbona.*

# Swifty Companion

## Description

Swifty Companion is a cross-platform mobile application written in **Dart** with **Flutter** that uses the **42 API** to look up students of the 42 network and display their profile.

The goal of the project is to get familiar with mobile development: a mobile language and framework, an IDE (Android Studio), and authentication against a real-world REST API through OAuth2.

### Features

- Search a 42 user by login and open their profile.
- Profile page with avatar, personal information (email, location, campus, piscine), wallet and correction points, current level, **skills** (radar chart + detailed list) and **projects** (passed / failed / in progress, with final mark and number of attempts).
- Graceful error handling: user not found, network failure, expired session.
- Automatic token renewal when the access token expires, without the user noticing.
- Deep-linkable routes (`/search`, `/profile/<login>`, `/profile/me`), also on the web.
- Runs on Android, iOS, Web, Linux, Windows and macOS.

### Two operating modes: DEV and PROD

The application has two distinct ways of talking to the 42 API, selected at build time through the `APP_ENV` variable (see [Instructions](#instructions)).

| | **DEV** (`development`) | **PROD** (`production`) |
|---|---|---|
| OAuth2 flow | `client_credentials` | `authorization_code` + `refresh_token` |
| Who is authenticated | the **application** itself, using its `UID` and `SECRET` | the **42 student**, through the 42 intra login page |
| Login page | none: the app opens directly on the search page | shown at startup, "Accedi con 42" button |
| Token renewal | a new token is requested again with `UID` / `SECRET` | the stored `refresh_token` is exchanged for a new access token |
| "My profile" (`/profile/me`) | not available (no user behind the token) | available: empty search opens the logged-in user's profile |
| Logout | not available | revokes the token (`/oauth/revoke`) and clears the secure storage |

- **DEV** is meant for development and quick testing: the app authenticates *as itself* with the application's `UID` and `SECRET`, so no user interaction is needed and you can search any login right away.
- **PROD** is the real user experience: the student logs in with their own 42 account through the browser (OAuth2 authorization code flow). The 42 intra redirects back to the app with a `code`, which is exchanged for an access token and a refresh token. Tokens are kept in secure storage (`flutter_secure_storage`), so the session survives app restarts; when it can no longer be renewed, the user is sent back to the login page. `UID` and `SECRET` are still needed in PROD, but only to exchange the code and refresh the token, never as the identity of the requests.

## Instructions

### Requirements

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart SDK `^3.13.7`).
- An application registered on the 42 intra (*Settings → API → Register a new app*) to obtain a `UID` and a `SECRET`.
  For PROD, add these redirect URIs to the app:
  - `http://localhost:8080/callback` (Web, Linux, Windows)
  - `swiftycompanion://callback` (Android, iOS, macOS)

### 1. Credentials (`.env`)

Copy `.env.example` to `.env` at the project root and fill in the credentials of your 42 application:

```env
UID=<your 42 app UID>
UID_SECRET=<your 42 app SECRET>
```

`.env` is ignored by Git and must never be committed. Both modes need it.

### 2. Build configuration (`config/*.json`)

The mode is chosen with `--dart-define-from-file`, which reads one of the two files in `config/`:

- `config/dev.json`: `APP_ENV=development`, the app uses the `client_credentials` flow with `UID` and `SECRET`; no login.
- `config/prod.json`: `APP_ENV=production`, the app requires the 42 login; it also sets `REDIRECT_URI` (`http://localhost:8080/callback`), the local address the browser is sent back to after login on Web/Linux/Windows.

Both files also set `42API_URL` (`https://api.intra.42.fr`).

### 3. Install and run

```bash
flutter pub get

# DEV: no login, authenticated with UID/SECRET
flutter run -d <platform> --dart-define-from-file=config/dev.json

# PROD: login with your 42 account
flutter run -d <platform> --dart-define-from-file=config/prod.json
```

Common values for `<platform>`:

- Android: `android` (or the device id shown by `flutter devices`)
- Web: `web-server` (in PROD add `--web-port=8080` so it matches the redirect URI)
- Linux: `linux`

### Release build

```bash
flutter build apk --dart-define-from-file=config/prod.json
```

### Notes on the Web version

Routes don't use `#` (e.g. `/profile/marvin`), so on reload the browser asks the server for that path. The server must answer with `index.html` for any path that isn't a file:

- `flutter run` already does it;
- `python -m http.server` does not (it returns a 404);
- for hosting (Firebase, Netlify, nginx, …) enable the "SPA fallback" option (e.g. `try_files $uri /index.html`).

### Regenerating icons and splash screen

```bash
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

## Resources

### Documentation

- [42 API – OAuth2 guide](https://api.intra.42.fr/apidoc/guides/web_application_flow)
- [Flutter documentation](https://docs.flutter.dev/) and [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Dart language tour](https://dart.dev/language)
- [go_router](https://pub.dev/packages/go_router) – navigation and route guards
- [flutter_web_auth_2](https://pub.dev/packages/flutter_web_auth_2) – OAuth login through the system browser
- [flutter_secure_storage](https://pub.dev/packages/flutter_secure_storage) – secure token storage
- [flutter_dotenv](https://pub.dev/packages/flutter_dotenv) – loading the `.env` file
- [fl_chart](https://pub.dev/packages/fl_chart) – skills chart
- [Flutter – URL strategies on the web](https://docs.flutter.dev/ui/navigation/url-strategies)

### Use of AI

AI (Claude) was used as a learning and support tool throughout the development of the project, not to generate the project or its code:

- **Understanding and explanations**: understanding Flutter and Dart concepts, widget composition, state management, navigation, and cross-platform development.
- **API concepts**: understanding the 42 API, REST architecture, OAuth2 authentication flows, access and refresh tokens, and secure token storage.
- **Technical concepts**: understanding how Flutter packages and plugins work, including `go_router`, `flutter_secure_storage`, `flutter_web_auth_2`, and `fl_chart`.
- **Documentation**: assistance in understanding documentation and clarifying technical concepts related to the technologies used.

All implementation decisions and code were made, written, reviewed and understood by the author.
