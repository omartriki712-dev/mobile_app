# mobile_app

A new Flutter project.

## Getting Started

Generate the app-safe endpoint configuration from the project-root `.env`
before running or building the app:

```sh
dart tool/generate_mobile_env.dart
flutter run
```

The generator copies only `BACKEND_AUTH_URL`, `BACKEND_HR_URL`, and
`BACKEND_QRCODE_SCANNER_URL` (including their referenced variables) into
`assets/.env.mobile`. Regenerate it whenever endpoint settings change.

Do not put private credentials, signing keys, or server secrets in the mobile
asset: anything packaged into a Flutter app can be extracted. Keep those values
in the server-side `.env` and make authenticated requests through the backend.
